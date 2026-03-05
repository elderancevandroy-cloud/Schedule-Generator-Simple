import 'package:flutter/material.dart';

/// App-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Schedule Generator AI';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'AI-Powered Schedule Planning';

  // API Configuration
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com';
  static const int apiTimeoutSeconds = 30;

  // Storage Keys
  static const String prefsKeyPrefix = 'schedule_generator_';
  static const String keyFirstLaunch = '${prefsKeyPrefix}first_launch';
  static const String keyDarkMode = '${prefsKeyPrefix}dark_mode';
  static const String keyNotifications = '${prefsKeyPrefix}notifications';
  static const String keyAiProvider = '${prefsKeyPrefix}ai_provider';
  static const String keyApiKey = '${prefsKeyPrefix}api_key';

  // Schedule Defaults
  static const String defaultStartTime = '09:00';
  static const String defaultDuration = '8 hours';
  static const int defaultBreakDuration = 15;
  static const int defaultWorkBlockDuration = 90;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultRadius = 12.0;
  static const double cardElevation = 4.0;
  static const double iconSize = 24.0;
  static const double largeIconSize = 48.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Limits
  static const int maxSchedules = 100;
  static const int maxTasksPerSchedule = 50;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 500;

  // Categories
  static const List<String> categories = [
    'work',
    'study',
    'personal',
    'fitness',
    'meeting',
    'break',
  ];

  // Priorities
  static const Map<String, Color> priorityColors = {
    'high': Colors.red,
    'medium': Colors.orange,
    'low': Colors.green,
  };

  static const Map<String, int> priorityValues = {
    'high': 3,
    'medium': 2,
    'low': 1,
  };

  // Time slots for picker
  static const List<String> timeSlots = [
    '05:00', '05:30', '06:00', '06:30', '07:00', '07:30',
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '12:00', '12:30', '13:00', '13:30',
    '14:00', '14:30', '15:00', '15:30', '16:00', '16:30',
    '17:00', '17:30', '18:00', '18:30', '19:00', '19:30',
    '20:00', '20:30', '21:00', '21:30', '22:00', '22:30',
  ];

  // Duration options
  static const List<String> durationOptions = [
    '2 hours',
    '4 hours',
    '6 hours',
    '8 hours',
    '10 hours',
    '12 hours',
  ];

  // Break count options
  static const List<String> breakCountOptions = [
    '1',
    '2',
    '3',
    '4',
    '5',
  ];

  // Onboarding pages
  static const List<Map<String, String>> onboardingPages = [
    {
      'title': 'Welcome to Schedule Generator AI',
      'description': 'Let AI create the perfect schedule for your day',
      'image': 'onboarding_1',
    },
    {
      'title': 'Smart Schedule Generation',
      'description': 'Simply describe what you need, and our AI will create an optimized schedule',
      'image': 'onboarding_2',
    },
    {
      'title': 'Track Your Progress',
      'description': 'Mark tasks as complete and see your productivity grow',
      'image': 'onboarding_3',
    },
  ];
}

/// App theme colors
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF4A90D9);
  static const Color primaryDark = Color(0xFF357ABD);
  static const Color primaryLight = Color(0xFF7AB8E8);

  // Secondary colors
  static const Color secondary = Color(0xFF9B59B6);
  static const Color accent = Color(0xFF1ABC9C);

  // Background colors
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Text colors
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textHint = Color(0xFFBDC3C7);

  // Status colors
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // Category colors
  static const Map<String, Color> categoryColors = {
    'work': Color(0xFF4A90D9),
    'study': Color(0xFF9B59B6),
    'personal': Color(0xFFE74C3C),
    'fitness': Color(0xFF27AE60),
    'meeting': Color(0xFFF39C12),
    'break': Color(0xFF1ABC9C),
  };

  // Gradient presets
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// App text styles
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Roboto';

  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle subtitle1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle subtitle2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textHint,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}
