import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ai_prompt_model.g.dart';

@JsonSerializable()
class AiPromptModel extends Equatable {
  final String id;
  final String title;
  final String template;
  final String category;
  final List<String> parameters;

  const AiPromptModel({
    required this.id,
    required this.title,
    required this.template,
    required this.category,
    required this.parameters,
  });

  factory AiPromptModel.fromJson(Map<String, dynamic> json) =>
      _$AiPromptModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiPromptModelToJson(this);

  @override
  List<Object?> get props => [id, title, template, category, parameters];

  // Generate prompt with actual values
  String generatePrompt(Map<String, String> values) {
    String result = template;
    values.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }

  // Check if all required parameters are provided
  bool validateParameters(Map<String, String> values) {
    for (final param in parameters) {
      if (!values.containsKey(param) || values[param]!.isEmpty) {
        return false;
      }
    }
    return true;
  }

  // Get missing parameters
  List<String> getMissingParameters(Map<String, String> values) {
    return parameters
        .where((param) => !values.containsKey(param) || values[param]!.isEmpty)
        .toList();
  }

  AiPromptModel copyWith({
    String? id,
    String? title,
    String? template,
    String? category,
    List<String>? parameters,
  }) {
    return AiPromptModel(
      id: id ?? this.id,
      title: title ?? this.title,
      template: template ?? this.template,
      category: category ?? this.category,
      parameters: parameters ?? this.parameters,
    );
  }

  // Predefined prompts
  static const List<AiPromptModel> predefinedPrompts = [
    AiPromptModel(
      id: 'prompt_productive_work',
      title: 'Productive Work Day',
      template: 'Create a productive {duration} work schedule starting at {startTime} with {breakCount} breaks',
      category: 'work',
      parameters: ['duration', 'startTime', 'breakCount'],
    ),
    AiPromptModel(
      id: 'prompt_study_session',
      title: 'Study Session',
      template: 'Generate a focused {duration} study schedule for {subject} with regular breaks',
      category: 'study',
      parameters: ['duration', 'subject'],
    ),
    AiPromptModel(
      id: 'prompt_fitness_routine',
      title: 'Fitness Routine',
      template: 'Create a {duration} fitness schedule including warm-up, main workout, and cool-down',
      category: 'fitness',
      parameters: ['duration'],
    ),
    AiPromptModel(
      id: 'prompt_self_care',
      title: 'Self-Care Day',
      template: 'Design a balanced {duration} self-care schedule with wellness activities',
      category: 'personal',
      parameters: ['duration'],
    ),
    AiPromptModel(
      id: 'prompt_meeting_heavy',
      title: 'Meeting-Heavy Day',
      template: 'Optimize a schedule with {meetingCount} meetings spread across {duration}',
      category: 'work',
      parameters: ['meetingCount', 'duration'],
    ),
    AiPromptModel(
      id: 'prompt_custom',
      title: 'Custom Schedule',
      template: '{customDescription}',
      category: 'custom',
      parameters: ['customDescription'],
    ),
  ];

  static AiPromptModel? getById(String id) {
    try {
      return predefinedPrompts.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<AiPromptModel> getByCategory(String category) {
    return predefinedPrompts
        .where((p) => p.category.toLowerCase() == category.toLowerCase())
        .toList();
  }
}
