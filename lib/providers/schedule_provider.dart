import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/logger.dart';

/// Provider for managing schedule state
class ScheduleProvider extends ChangeNotifier {
  final ScheduleService _scheduleService;
  final AiService _aiService;
  static final AppLogger _logger = AppLogger('ScheduleProvider');

  ScheduleProvider({
    required ScheduleService scheduleService,
    required AiService aiService,
  })  : _scheduleService = scheduleService,
        _aiService = aiService;

  // State variables
  List<ScheduleModel> _schedules = [];
  ScheduleModel? _activeSchedule;
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  // Getters
  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);
  List<ScheduleModel> get activeSchedules => 
      _schedules.where((s) => s.isActive).toList();
  List<ScheduleModel> get aiGeneratedSchedules => 
      _schedules.where((s) => s.aiGenerated).toList();
  ScheduleModel? get activeSchedule => _activeSchedule;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // Filtered lists
  List<ScheduleModel> getSchedulesByCategory(String category) =>
      _schedules.where((s) => s.category == category).toList();

  List<ScheduleModel> searchSchedules(String query) {
    final lowerQuery = query.toLowerCase();
    return _schedules.where((s) =>
        s.title.toLowerCase().contains(lowerQuery) ||
        s.description.toLowerCase().contains(lowerQuery)).toList();
  }

  // ==================== Load Operations ====================

  /// Load all schedules from storage
  Future<void> loadSchedules() async {
    _setLoading(true);
    _clearMessages();
    
    try {
      _schedules = _scheduleService.getAllSchedules();
      _activeSchedule = _scheduleService.getActiveSchedule();
      _logger.info('Loaded ${_schedules.length} schedules');
    } catch (e) {
      _setError('Failed to load schedules: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load mock data for testing
  Future<void> loadMockData() async {
    _setLoading(true);
    _clearMessages();
    
    try {
      await _scheduleService.loadMockData();
      await loadSchedules();
      _setSuccess('Mock data loaded successfully');
    } catch (e) {
      _setError('Failed to load mock data: $e');
    } finally {
      _setLoading(false);
    }
  }

  // ==================== CRUD Operations ====================

  /// Save a schedule
  Future<bool> saveSchedule(ScheduleModel schedule) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final result = await _scheduleService.saveSchedule(schedule);
      if (result) {
        await loadSchedules();
        _setSuccess('Schedule saved successfully');
        return true;
      } else {
        _setError('Failed to save schedule');
        return false;
      }
    } catch (e) {
      _setError('Error saving schedule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a schedule
  Future<bool> deleteSchedule(String id) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final result = await _scheduleService.deleteSchedule(id);
      if (result) {
        await loadSchedules();
        _setSuccess('Schedule deleted successfully');
        return true;
      } else {
        _setError('Failed to delete schedule');
        return false;
      }
    } catch (e) {
      _setError('Error deleting schedule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Set active schedule
  Future<bool> setActiveSchedule(String id) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final result = await _scheduleService.setActiveSchedule(id);
      if (result) {
        await loadSchedules();
        _setSuccess('Active schedule updated');
        return true;
      } else {
        _setError('Failed to set active schedule');
        return false;
      }
    } catch (e) {
      _setError('Error setting active schedule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Clear active schedule
  Future<bool> clearActiveSchedule() async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final result = await _scheduleService.clearActiveSchedule();
      if (result) {
        _activeSchedule = null;
        await loadSchedules();
        _setSuccess('Active schedule cleared');
        return true;
      } else {
        _setError('Failed to clear active schedule');
        return false;
      }
    } catch (e) {
      _setError('Error clearing active schedule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ==================== AI Generation ====================

  /// Generate schedule using AI
  Future<ScheduleModel?> generateSchedule({
    required String prompt,
    required String category,
    String? startTime,
    String? duration,
  }) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final schedule = await _aiService.generateSchedule(
        prompt: prompt,
        category: category,
        startTime: startTime,
        duration: duration,
      );
      
      await saveSchedule(schedule);
      _setSuccess('Schedule generated successfully');
      return schedule;
    } catch (e) {
      _setError('Failed to generate schedule: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Get AI suggestions for a schedule
  Future<List<String>> getSuggestions(ScheduleModel schedule) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final suggestions = await _aiService.getSuggestions(schedule);
      _setSuccess('Suggestions received');
      return suggestions;
    } catch (e) {
      _setError('Failed to get suggestions: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /// Optimize a schedule using AI
  Future<ScheduleModel?> optimizeSchedule(ScheduleModel schedule) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final optimized = await _aiService.optimizeSchedule(schedule);
      await saveSchedule(optimized);
      _setSuccess('Schedule optimized successfully');
      return optimized;
    } catch (e) {
      _setError('Failed to optimize schedule: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ==================== Task Operations ====================

  /// Mark task as complete/incomplete
  Future<bool> toggleTaskComplete(String scheduleId, String taskId, bool completed) async {
    final schedule = _scheduleService.getScheduleById(scheduleId);
    if (schedule == null) return false;

    final updated = schedule.markTaskComplete(taskId, completed: completed);
    return saveSchedule(updated);
  }

  /// Add task to schedule
  Future<bool> addTask(String scheduleId, TaskModel task) async {
    final schedule = _scheduleService.getScheduleById(scheduleId);
    if (schedule == null) return false;

    final updated = schedule.addTask(task);
    return saveSchedule(updated);
  }

  /// Remove task from schedule
  Future<bool> removeTask(String scheduleId, String taskId) async {
    final schedule = _scheduleService.getScheduleById(scheduleId);
    if (schedule == null) return false;

    final updated = schedule.removeTask(taskId);
    return saveSchedule(updated);
  }

  /// Update task
  Future<bool> updateTask(String scheduleId, TaskModel task) async {
    final schedule = _scheduleService.getScheduleById(scheduleId);
    if (schedule == null) return false;

    final updated = schedule.updateTask(task);
    return saveSchedule(updated);
  }

  // ==================== Statistics ====================

  /// Get schedule statistics
  Map<String, dynamic> getStatistics() {
    return _scheduleService.getStatistics();
  }

  // ==================== Import/Export ====================

  /// Export schedules to JSON
  String exportToJson() {
    return _scheduleService.exportToJson();
  }

  /// Import schedules from JSON
  Future<bool> importFromJson(String jsonString) async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final result = await _scheduleService.importFromJson(jsonString);
      if (result) {
        await loadSchedules();
        _setSuccess('Schedules imported successfully');
        return true;
      } else {
        _setError('Failed to import schedules');
        return false;
      }
    } catch (e) {
      _setError('Error importing schedules: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ==================== Helper Methods ====================

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    _logger.error(message);
    notifyListeners();
  }

  void _setSuccess(String message) {
    _successMessage = message;
    _logger.success(message);
    notifyListeners();
  }

  void _clearMessages() {
    _error = null;
    _successMessage = null;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSuccessMessage() {
    _successMessage = null;
    notifyListeners();
  }

  /// Clear all data (for debugging)
  Future<void> clearAll() async {
    _setLoading(true);
    await _scheduleService.clearAll();
    await loadSchedules();
    _setSuccess('All data cleared');
    _setLoading(false);
  }
}
