import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import '../utils/logger.dart';

/// Service for AI-powered schedule generation
/// 
/// This service can be configured to use different AI providers:
/// - OpenAI (GPT-3.5/GPT-4)
/// - Google Gemini
/// - Anthropic Claude
/// - Or mock data for testing
abstract class AiService {
  /// Generate a schedule based on user prompt
  Future<ScheduleModel> generateSchedule({
    required String prompt,
    required String category,
    String? startTime,
    String? duration,
  });

  /// Get AI suggestions for schedule improvements
  Future<List<String>> getSuggestions(ScheduleModel schedule);

  /// Optimize existing schedule
  Future<ScheduleModel> optimizeSchedule(ScheduleModel schedule);
}

/// Mock AI Service for testing and development
/// Uses predefined templates and randomization to simulate AI responses
class MockAiService implements AiService {
  static final AppLogger _logger = AppLogger('MockAiService');
  final Random _random = Random();

  @override
  Future<ScheduleModel> generateSchedule({
    required String prompt,
    required String category,
    String? startTime,
    String? duration,
  }) async {
    _logger.info('Generating schedule for prompt: $prompt');
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Parse start time
    final startHour = startTime != null 
        ? int.tryParse(startTime.split(':')[0]) ?? 9 
        : 9;
    
    // Parse duration (default 8 hours)
    final totalHours = duration != null 
        ? int.tryParse(duration.replaceAll(RegExp(r'[^0-9]'), '')) ?? 8 
        : 8;

    // Generate tasks based on category
    final tasks = _generateTasksForCategory(
      category: category,
      startHour: startHour,
      totalHours: totalHours,
    );

    return ScheduleModel(
      title: _generateTitle(category),
      description: 'AI-generated schedule: $prompt',
      category: category,
      aiGenerated: true,
      aiPrompt: prompt,
      tasks: tasks,
    );
  }

  @override
  Future<List<String>> getSuggestions(ScheduleModel schedule) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      'Consider adding a 15-minute buffer between meetings',
      'Your most productive hours seem to be in the morning - schedule important tasks then',
      'Try to keep breaks consistent for better rhythm',
      'Consider batching similar tasks together',
    ];
  }

  @override
  Future<ScheduleModel> optimizeSchedule(ScheduleModel schedule) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Reorder tasks by priority
    final optimizedTasks = List<TaskModel>.from(schedule.tasks)
      ..sort((a, b) {
        final priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
        return priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!);
      });

    return schedule.copyWith(
      title: '${schedule.title} (Optimized)',
      tasks: optimizedTasks,
      updatedAt: DateTime.now(),
    );
  }

  List<TaskModel> _generateTasksForCategory({
    required String category,
    required int startHour,
    required int totalHours,
  }) {
    switch (category.toLowerCase()) {
      case 'work':
        return _generateWorkTasks(startHour, totalHours);
      case 'study':
        return _generateStudyTasks(startHour, totalHours);
      case 'fitness':
        return _generateFitnessTasks(startHour, totalHours);
      case 'personal':
        return _generatePersonalTasks(startHour, totalHours);
      default:
        return _generateGenericTasks(startHour, totalHours);
    }
  }

  List<TaskModel> _generateWorkTasks(int startHour, int totalHours) {
    final tasks = <TaskModel>[];
    var currentHour = startHour;
    final endHour = startHour + totalHours;

    // Morning routine
    if (currentHour < endHour) {
      tasks.add(TaskModel(
        title: 'Email & Planning',
        description: 'Check emails and plan the day',
        startTime: _formatTime(currentHour, 0),
        endTime: _formatTime(currentHour, 30),
        priority: 'medium',
        category: 'planning',
      ));
      currentHour++;
    }

    // Deep work blocks
    while (currentHour < endHour - 1) {
      tasks.add(TaskModel(
        title: 'Focus Work Block ${tasks.length}',
        description: 'Deep work session - no distractions',
        startTime: _formatTime(currentHour, 0),
        endTime: _formatTime(currentHour + 2, 0),
        priority: 'high',
        category: 'work',
      ));
      currentHour += 2;

      // Add break if there's time
      if (currentHour < endHour - 1) {
        tasks.add(TaskModel(
          title: 'Break',
          description: 'Rest and recharge',
          startTime: _formatTime(currentHour, 0),
          endTime: _formatTime(currentHour, 15),
          priority: 'low',
          category: 'break',
        ));
        currentHour++;
      }
    }

    // Wrap up
    if (currentHour < endHour) {
      tasks.add(TaskModel(
        title: 'Wrap Up & Review',
        description: 'Complete daily tasks and review progress',
        startTime: _formatTime(currentHour, 0),
        endTime: _formatTime(endHour, 0),
        priority: 'medium',
        category: 'planning',
      ));
    }

    return tasks;
  }

  List<TaskModel> _generateStudyTasks(int startHour, int totalHours) {
    final tasks = <TaskModel>[];
    var currentHour = startHour;
    final endHour = startHour + totalHours;

    // Study blocks with Pomodoro-like structure
    while (currentHour < endHour) {
      // Study session
      final studyDuration = min(90, (endHour - currentHour) * 60);
      if (studyDuration <= 0) break;

      tasks.add(TaskModel(
        title: 'Study Session ${tasks.length ~/ 2 + 1}',
        description: 'Focused learning and practice',
        startTime: _formatTime(currentHour, 0),
        endTime: _formatTime(currentHour, studyDuration ~/ 2),
        priority: 'high',
        category: 'study',
      ));
      currentHour += studyDuration ~/ 120;

      // Break
      if (currentHour < endHour) {
        tasks.add(TaskModel(
          title: 'Break',
          description: 'Rest your mind',
          startTime: _formatTime(currentHour, 0),
          endTime: _formatTime(currentHour, 10),
          priority: 'low',
          category: 'break',
        ));
        currentHour += 1;
      }
    }

    return tasks;
  }

  List<TaskModel> _generateFitnessTasks(int startHour, int totalHours) {
    return [
      TaskModel(
        title: 'Warm-up',
        description: 'Light cardio and stretching',
        startTime: _formatTime(startHour, 0),
        endTime: _formatTime(startHour, 15),
        priority: 'medium',
        category: 'fitness',
      ),
      TaskModel(
        title: 'Main Workout',
        description: 'Strength training or cardio',
        startTime: _formatTime(startHour, 15),
        endTime: _formatTime(startHour + 1, 0),
        priority: 'high',
        category: 'fitness',
      ),
      TaskModel(
        title: 'Cool Down',
        description: 'Stretching and recovery',
        startTime: _formatTime(startHour + 1, 0),
        endTime: _formatTime(startHour + 1, 15),
        priority: 'medium',
        category: 'fitness',
      ),
    ];
  }

  List<TaskModel> _generatePersonalTasks(int startHour, int totalHours) {
    return [
      TaskModel(
        title: 'Morning Routine',
        description: 'Personal care and breakfast',
        startTime: _formatTime(startHour, 0),
        endTime: _formatTime(startHour + 1, 0),
        priority: 'medium',
        category: 'personal',
      ),
      TaskModel(
        title: 'Self-Care Activity',
        description: 'Meditation, reading, or hobby',
        startTime: _formatTime(startHour + 1, 0),
        endTime: _formatTime(startHour + 2, 0),
        priority: 'medium',
        category: 'wellness',
      ),
      TaskModel(
        title: 'Social Time',
        description: 'Connect with friends or family',
        startTime: _formatTime(startHour + 2, 0),
        endTime: _formatTime(startHour + 3, 0),
        priority: 'low',
        category: 'social',
      ),
      TaskModel(
        title: 'Evening Wind Down',
        description: 'Relax and prepare for rest',
        startTime: _formatTime(startHour + 3, 0),
        endTime: _formatTime(startHour + 4, 0),
        priority: 'low',
        category: 'wellness',
      ),
    ];
  }

  List<TaskModel> _generateGenericTasks(int startHour, int totalHours) {
    final tasks = <TaskModel>[];
    var currentHour = startHour;
    final endHour = startHour + totalHours;

    while (currentHour < endHour) {
      tasks.add(TaskModel(
        title: 'Task ${tasks.length + 1}',
        description: 'Scheduled activity',
        startTime: _formatTime(currentHour, 0),
        endTime: _formatTime(currentHour + 1, 0),
        priority: ['high', 'medium', 'low'][_random.nextInt(3)],
        category: 'general',
      ));
      currentHour++;
    }

    return tasks;
  }

  String _formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _generateTitle(String category) {
    final titles = {
      'work': ['Productive Work Day', 'Focus Work Session', 'Deep Work Schedule'],
      'study': ['Study Session', 'Learning Schedule', 'Exam Prep Plan'],
      'fitness': ['Workout Routine', 'Fitness Schedule', 'Training Plan'],
      'personal': ['Self-Care Day', 'Personal Time', 'Wellness Schedule'],
    };
    
    final categoryTitles = titles[category.toLowerCase()] ?? ['Custom Schedule'];
    return categoryTitles[_random.nextInt(categoryTitles.length)];
  }
}

/// OpenAI Service for production use
class OpenAiService implements AiService {
  final String apiKey;
  final String model;
  static final AppLogger _logger = AppLogger('OpenAiService');

  OpenAiService({
    required this.apiKey,
    this.model = 'gpt-3.5-turbo',
  });

  @override
  Future<ScheduleModel> generateSchedule({
    required String prompt,
    required String category,
    String? startTime,
    String? duration,
  }) async {
    _logger.info('Calling OpenAI API for schedule generation');

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a schedule generation assistant. Create structured daily schedules with specific time slots. Return the response as a JSON object with title, description, and tasks array. Each task should have title, description, startTime (HH:mm), endTime (HH:mm), priority (high/medium/low), and category.',
            },
            {
              'role': 'user',
              'content': 'Generate a schedule: $prompt. Start time: ${startTime ?? "09:00"}, Duration: ${duration ?? "8 hours"}, Category: $category',
            },
          ],
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        final scheduleData = jsonDecode(content);
        
        return ScheduleModel(
          title: scheduleData['title'] ?? 'Generated Schedule',
          description: scheduleData['description'] ?? '',
          category: category,
          aiGenerated: true,
          aiPrompt: prompt,
          tasks: (scheduleData['tasks'] as List)
              .map((t) => TaskModel.fromJson(t))
              .toList(),
        );
      } else {
        throw Exception('OpenAI API error: ${response.statusCode}');
      }
    } catch (e) {
      _logger.error('Error calling OpenAI API: $e');
      rethrow;
    }
  }

  @override
  Future<List<String>> getSuggestions(ScheduleModel schedule) async {
    // Implementation for getting AI suggestions
    throw UnimplementedError();
  }

  @override
  Future<ScheduleModel> optimizeSchedule(ScheduleModel schedule) async {
    // Implementation for optimizing schedule
    throw UnimplementedError();
  }
}

/// Factory for creating AI service instances
class AiServiceFactory {
  static AiService create({
    required bool useMock,
    String? apiKey,
    String model = 'gpt-3.5-turbo',
  }) {
    if (useMock || apiKey == null || apiKey.isEmpty) {
      return MockAiService();
    }
    return OpenAiService(apiKey: apiKey, model: model);
  }
}
