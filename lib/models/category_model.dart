import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

@JsonSerializable()
class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String description;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);

  // Get Color object from hex string
  Color get colorValue {
    final hexColor = color.replaceAll('#', '');
    return Color(int.parse('FF$hexColor', radix: 16));
  }

  // Get IconData from string name
  IconData get iconData {
    const iconMap = {
      'work': Icons.work,
      'school': Icons.school,
      'person': Icons.person,
      'fitness_center': Icons.fitness_center,
      'groups': Icons.groups,
      'coffee': Icons.coffee,
      'meeting_room': Icons.meeting_room,
      'computer': Icons.computer,
      'book': Icons.book,
      'restaurant': Icons.restaurant,
      'directions_run': Icons.directions_run,
      'self_improvement': Icons.self_improvement,
      'local_cafe': Icons.local_cafe,
      'bedtime': Icons.bedtime,
      'shopping_cart': Icons.shopping_cart,
      'flight': Icons.flight,
      'drive_eta': Icons.drive_eta,
    };
    return iconMap[icon] ?? Icons.event;
  }

  @override
  List<Object?> get props => [id, name, icon, color, description];

  CategoryModel copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    String? description,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      description: description ?? this.description,
    );
  }

  // Predefined categories
  static const List<CategoryModel> predefinedCategories = [
    CategoryModel(
      id: 'cat_work',
      name: 'Work',
      icon: 'work',
      color: '4A90D9',
      description: 'Professional and work-related tasks',
    ),
    CategoryModel(
      id: 'cat_study',
      name: 'Study',
      icon: 'school',
      color: '9B59B6',
      description: 'Learning and educational activities',
    ),
    CategoryModel(
      id: 'cat_personal',
      name: 'Personal',
      icon: 'person',
      color: 'E74C3C',
      description: 'Personal development and self-care',
    ),
    CategoryModel(
      id: 'cat_fitness',
      name: 'Fitness',
      icon: 'fitness_center',
      color: '27AE60',
      description: 'Exercise and physical activities',
    ),
    CategoryModel(
      id: 'cat_meeting',
      name: 'Meeting',
      icon: 'groups',
      color: 'F39C12',
      description: 'Meetings and appointments',
    ),
    CategoryModel(
      id: 'cat_break',
      name: 'Break',
      icon: 'coffee',
      color: '1ABC9C',
      description: 'Rest and break times',
    ),
  ];

  static CategoryModel? getById(String id) {
    try {
      return predefinedCategories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  static CategoryModel? getByName(String name) {
    try {
      return predefinedCategories.firstWhere(
        (c) => c.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}
