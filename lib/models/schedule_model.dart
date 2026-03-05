import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';
import 'task_model.dart';

part 'schedule_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ScheduleModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final bool aiGenerated;
  final String? aiPrompt;
  final List<TaskModel> tasks;

  ScheduleModel({
    String? id,
    required this.title,
    required this.description,
    required this.category,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isActive = true,
    this.aiGenerated = false,
    this.aiPrompt,
    required this.tasks,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory ScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleModelToJson(this);

  ScheduleModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    bool? aiGenerated,
    String? aiPrompt,
    List<TaskModel>? tasks,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      aiGenerated: aiGenerated ?? this.aiGenerated,
      aiPrompt: aiPrompt ?? this.aiPrompt,
      tasks: tasks ?? this.tasks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        createdAt,
        updatedAt,
        isActive,
        aiGenerated,
        aiPrompt,
        tasks,
      ];

  // Helper methods
  int get totalTasks => tasks.length;

  int get completedTasks => tasks.where((t) => t.isCompleted).length;

  int get pendingTasks => tasks.where((t) => !t.isCompleted).length;

  double get completionPercentage {
    if (tasks.isEmpty) return 0.0;
    return (completedTasks / totalTasks) * 100;
  }

  int get totalDurationMinutes =>
      tasks.fold(0, (sum, task) => sum + task.durationInMinutes);

  String get formattedTotalDuration {
    final minutes = totalDurationMinutes;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '${hours}h';
      }
      return '${hours}h ${remainingMinutes}m';
    }
    return '${minutes}m';
  }

  String get startTime {
    if (tasks.isEmpty) return '--:--';
    return tasks.first.startTime;
  }

  String get endTime {
    if (tasks.isEmpty) return '--:--';
    return tasks.last.endTime;
  }

  bool get isCompleted => pendingTasks == 0 && totalTasks > 0;

  List<TaskModel> get highPriorityTasks =>
      tasks.where((t) => t.isHighPriority).toList();

  List<TaskModel> get tasksByTime => List.from(tasks)
    ..sort((a, b) => a.startTime.compareTo(b.startTime));

  Map<String, List<TaskModel>> get tasksByCategory {
    final map = <String, List<TaskModel>>{};
    for (final task in tasks) {
      map.putIfAbsent(task.category, () => []).add(task);
    }
    return map;
  }

  ScheduleModel toggleActive() => copyWith(isActive: !isActive);

  ScheduleModel addTask(TaskModel task) =>
      copyWith(tasks: [...tasks, task], updatedAt: DateTime.now());

  ScheduleModel removeTask(String taskId) => copyWith(
        tasks: tasks.where((t) => t.id != taskId).toList(),
        updatedAt: DateTime.now(),
      );

  ScheduleModel updateTask(TaskModel updatedTask) => copyWith(
        tasks: tasks.map((t) => t.id == updatedTask.id ? updatedTask : t).toList(),
        updatedAt: DateTime.now(),
      );

  ScheduleModel markTaskComplete(String taskId, {required bool completed}) {
    final updatedTasks = tasks.map((t) {
      if (t.id == taskId) {
        t.isCompleted = completed;
      }
      return t;
    }).toList();
    return copyWith(tasks: updatedTasks, updatedAt: DateTime.now());
  }
}
