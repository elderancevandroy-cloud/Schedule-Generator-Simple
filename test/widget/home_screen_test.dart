import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:schedule_generator_app/main.dart';
import 'package:schedule_generator_app/models/models.dart';
import 'package:schedule_generator_app/providers/providers.dart';
import 'package:schedule_generator_app/services/services.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    late ScheduleService scheduleService;
    late AiService aiService;
    late ScheduleProvider scheduleProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      scheduleService = await ScheduleService.initialize();
      aiService = MockAiService();
      scheduleProvider = ScheduleProvider(
        scheduleService: scheduleService,
        aiService: aiService,
      );
    });

    testWidgets('should display app title', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: scheduleProvider,
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Schedule Generator AI'), findsOneWidget);
    });

    testWidgets('should display empty state when no schedules', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: scheduleProvider,
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No Schedules Yet'), findsOneWidget);
      expect(find.text('Generate your first AI-powered schedule'), findsOneWidget);
    });

    testWidgets('should display statistics cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: scheduleProvider,
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Schedules'), findsOneWidget);
      expect(find.text('Completion'), findsOneWidget);
      expect(find.text('AI Generated'), findsOneWidget);
    });

    testWidgets('should have generate floating action button', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: scheduleProvider,
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Generate'), findsOneWidget);
    });
  });
}
