import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../utils/logger.dart';

/// Service for managing schedule data persistence
class ScheduleService {
  static final AppLogger _logger = AppLogger('ScheduleService');
  static const String _schedulesKey = 'schedules';
  static const String _activeScheduleKey = 'active_schedule_id';
  
  final SharedPreferences _prefs;

  ScheduleService(this._prefs);

  /// Factory constructor to initialize with SharedPreferences
  static Future<ScheduleService> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    return ScheduleService(prefs);
  }

  // ==================== CRUD Operations ====================

  /// Get all saved schedules
  List<ScheduleModel> getAllSchedules() {
    try {
      final jsonString = _prefs.getString(_schedulesKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => ScheduleModel.fromJson(json)).toList();
    } catch (e) {
      _logger.error('Error getting schedules: $e');
      return [];
    }
  }

  /// Get a single schedule by ID
  ScheduleModel? getScheduleById(String id) {
    try {
      final schedules = getAllSchedules();
      return schedules.firstWhere((s) => s.id == id);
    } catch (e) {
      _logger.warning('Schedule not found: $id');
      return null;
    }
  }

  /// Save a new schedule
  Future<bool> saveSchedule(ScheduleModel schedule) async {
    try {
      final schedules = getAllSchedules();
      
      // Check if schedule already exists
      final existingIndex = schedules.indexWhere((s) => s.id == schedule.id);
      
      if (existingIndex >= 0) {
        // Update existing
        schedules[existingIndex] = schedule;
      } else {
        // Add new
        schedules.add(schedule);
      }

      return await _saveSchedulesList(schedules);
    } catch (e) {
      _logger.error('Error saving schedule: $e');
      return false;
    }
  }

  /// Update an existing schedule
  Future<bool> updateSchedule(ScheduleModel schedule) async {
    return saveSchedule(schedule.copyWith(updatedAt: DateTime.now()));
  }

  /// Delete a schedule
  Future<bool> deleteSchedule(String id) async {
    try {
      final schedules = getAllSchedules();
      final filtered = schedules.where((s) => s.id != id).toList();
      
      // If deleting active schedule, clear active
      final activeId = getActiveScheduleId();
      if (activeId == id) {
        await clearActiveSchedule();
      }

      return await _saveSchedulesList(filtered);
    } catch (e) {
      _logger.error('Error deleting schedule: $e');
      return false;
    }
  }

  /// Delete multiple schedules
  Future<bool> deleteMultipleSchedules(List<String> ids) async {
    try {
      final schedules = getAllSchedules();
      final filtered = schedules.where((s) => !ids.contains(s.id)).toList();
      return await _saveSchedulesList(filtered);
    } catch (e) {
      _logger.error('Error deleting multiple schedules: $e');
      return false;
    }
  }

  // ==================== Active Schedule ====================

  /// Get the currently active schedule ID
  String? getActiveScheduleId() {
    return _prefs.getString(_activeScheduleKey);
  }

  /// Get the currently active schedule
  ScheduleModel? getActiveSchedule() {
    final id = getActiveScheduleId();
    if (id == null) return null;
    return getScheduleById(id);
  }

  /// Set active schedule
  Future<bool> setActiveSchedule(String id) async {
    try {
      final schedule = getScheduleById(id);
      if (schedule == null) {
        _logger.warning('Cannot set active schedule - not found: $id');
        return false;
      }

      // Deactivate all schedules first
      await _deactivateAllSchedules();

      // Activate selected
      final updated = schedule.copyWith(isActive: true);
      await saveSchedule(updated);

      return await _prefs.setString(_activeScheduleKey, id);
    } catch (e) {
      _logger.error('Error setting active schedule: $e');
      return false;
    }
  }

  /// Clear active schedule
  Future<bool> clearActiveSchedule() async {
    final id = getActiveScheduleId();
    if (id != null) {
      final schedule = getScheduleById(id);
      if (schedule != null) {
        await saveSchedule(schedule.copyWith(isActive: false));
      }
    }
    return await _prefs.remove(_activeScheduleKey);
  }

  // ==================== Query Methods ====================

  /// Get schedules by category
  List<ScheduleModel> getSchedulesByCategory(String category) {
    final schedules = getAllSchedules();
    return schedules
        .where((s) => s.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  /// Get AI-generated schedules
  List<ScheduleModel> getAiGeneratedSchedules() {
    final schedules = getAllSchedules();
    return schedules.where((s) => s.aiGenerated).toList();
  }

  /// Get schedules created within date range
  List<ScheduleModel> getSchedulesByDateRange(DateTime start, DateTime end) {
    final schedules = getAllSchedules();
    return schedules.where((s) {
      return s.createdAt.isAfter(start) && s.createdAt.isBefore(end);
    }).toList();
  }

  /// Search schedules by title or description
  List<ScheduleModel> searchSchedules(String query) {
    final lowerQuery = query.toLowerCase();
    final schedules = getAllSchedules();
    return schedules.where((s) {
      return s.title.toLowerCase().contains(lowerQuery) ||
          s.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get completed schedules
  List<ScheduleModel> getCompletedSchedules() {
    final schedules = getAllSchedules();
    return schedules.where((s) => s.isCompleted).toList();
  }

  /// Get schedules with pending tasks
  List<ScheduleModel> getSchedulesWithPendingTasks() {
    final schedules = getAllSchedules();
    return schedules.where((s) => s.pendingTasks > 0).toList();
  }

  // ==================== Statistics ====================

  /// Get schedule statistics
  Map<String, dynamic> getStatistics() {
    final schedules = getAllSchedules();
    
    if (schedules.isEmpty) {
      return {
        'totalSchedules': 0,
        'totalTasks': 0,
        'completedTasks': 0,
        'completionRate': 0.0,
        'aiGeneratedCount': 0,
        'categoryDistribution': {},
      };
    }

    final totalTasks = schedules.fold<int>(0, (sum, s) => sum + s.totalTasks);
    final completedTasks = schedules.fold<int>(
        0, (sum, s) => sum + s.completedTasks);
    final aiGeneratedCount = schedules.where((s) => s.aiGenerated).length;

    // Category distribution
    final categoryDistribution = <String, int>{};
    for (final schedule in schedules) {
      categoryDistribution[schedule.category] =
          (categoryDistribution[schedule.category] ?? 0) + 1;
    }

    return {
      'totalSchedules': schedules.length,
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
      'completionRate': totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0.0,
      'aiGeneratedCount': aiGeneratedCount,
      'categoryDistribution': categoryDistribution,
    };
  }

  // ==================== Import/Export ====================

  /// Export all schedules to JSON string
  String exportToJson() {
    final schedules = getAllSchedules();
    final List<dynamic> jsonList = schedules.map((s) => s.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert({
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0',
      'schedules': jsonList,
    });
  }

  /// Import schedules from JSON string
  Future<bool> importFromJson(String jsonString) async {
    try {
      final data = jsonDecode(jsonString);
      final List<dynamic> jsonList = data['schedules'];
      
      final schedules = jsonList.map((json) => ScheduleModel.fromJson(json)).toList();
      
      for (final schedule in schedules) {
        await saveSchedule(schedule);
      }
      
      _logger.info('Imported ${schedules.length} schedules');
      return true;
    } catch (e) {
      _logger.error('Error importing schedules: $e');
      return false;
    }
  }

  // ==================== Private Helpers ====================

  Future<bool> _saveSchedulesList(List<ScheduleModel> schedules) async {
    final jsonList = schedules.map((s) => s.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    return await _prefs.setString(_schedulesKey, jsonString);
  }

  Future<void> _deactivateAllSchedules() async {
    final schedules = getAllSchedules();
    for (final schedule in schedules) {
      if (schedule.isActive) {
        await saveSchedule(schedule.copyWith(isActive: false));
      }
    }
  }

  // ==================== Debug ====================

  /// Clear all schedule data (for debugging)
  Future<bool> clearAll() async {
    final result1 = await _prefs.remove(_schedulesKey);
    final result2 = await _prefs.remove(_activeScheduleKey);
    _logger.info('Cleared all schedule data');
    return result1 && result2;
  }

  /// Load mock data for testing
  Future<void> loadMockData() async {
    final mockSchedules = _getMockSchedules();
    for (final schedule in mockSchedules) {
      await saveSchedule(schedule);
    }
    _logger.info('Loaded ${mockSchedules.length} mock schedules');
  }

  List<ScheduleModel> _getMockSchedules() {
    return [
      ScheduleModel(
        id: 'sch_mock_001',
        title: 'Productive Work Day',
        description: 'Optimized schedule for maximum productivity',
        category: 'work',
        aiGenerated: true,
        aiPrompt: 'Create a productive 8-hour work schedule',
        tasks: [
          TaskModel(
            id: 'task_001',
            title: 'Morning Planning',
            description: 'Review emails and plan the day',
            startTime: '09:00',
            endTime: '09:30',
            priority: 'medium',
            category: 'planning',
          ),
          TaskModel(
            id: 'task_002',
            title: 'Deep Work Session',
            description: 'Focus on important tasks',
            startTime: '09:30',
            endTime: '12:00',
            priority: 'high',
            category: 'work',
          ),
          TaskModel(
            id: 'task_003',
            title: 'Lunch Break',
            description: 'Take a proper break',
            startTime: '12:00',
            endTime: '13:00',
            priority: 'low',
            category: 'break',
          ),
          TaskModel(
            id: 'task_004',
            title: 'Afternoon Tasks',
            description: 'Continue with project work',
            startTime: '13:00',
            endTime: '17:00',
            priority: 'high',
            category: 'work',
          ),
        ],
      ),
      ScheduleModel(
        id: 'sch_mock_002',
        title: 'Study Session',
        description: 'Focused learning schedule',
        category: 'study',
        aiGenerated: true,
        aiPrompt: 'Create a 4-hour study schedule',
        tasks: [
          TaskModel(
            id: 'task_005',
            title: 'Review Notes',
            description: 'Go through lecture notes',
            startTime: '14:00',
            endTime: '15:30',
            priority: 'high',
            category: 'study',
          ),
          TaskModel(
            id: 'task_006',
            title: 'Practice Problems',
            description: 'Solve exercise questions',
            startTime: '15:30',
            endTime: '16:30',
            priority: 'high',
            category: 'study',
          ),
          TaskModel(
            id: 'task_007',
            title: 'Break',
            description: 'Rest and recharge',
            startTime: '16:30',
            endTime: '16:45',
            priority: 'low',
            category: 'break',
          ),
          TaskModel(
            id: 'task_008',
            title: 'Summary Writing',
            description: 'Write key takeaways',
            startTime: '16:45',
            endTime: '18:00',
            priority: 'medium',
            category: 'study',
          ),
        ],
      ),
    ];
  }
}
