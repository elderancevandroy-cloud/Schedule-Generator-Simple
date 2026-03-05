import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:schedule_generator_app/models/models.dart';
import 'package:schedule_generator_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('ScheduleService Tests', () {
    late ScheduleService scheduleService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      scheduleService = await ScheduleService.initialize();
    });

    test('should save and retrieve schedule', () async {
      final schedule = ScheduleModel(
        title: 'Test Schedule',
        description: 'Test Description',
        category: 'work',
        tasks: [],
      );

      final result = await scheduleService.saveSchedule(schedule);
      expect(result, true);

      final retrieved = scheduleService.getScheduleById(schedule.id);
      expect(retrieved, isNotNull);
      expect(retrieved!.title, 'Test Schedule');
    });

    test('should delete schedule', () async {
      final schedule = ScheduleModel(
        title: 'Test Schedule',
        description: 'Test Description',
        category: 'work',
        tasks: [],
      );

      await scheduleService.saveSchedule(schedule);
      final result = await scheduleService.deleteSchedule(schedule.id);
      expect(result, true);

      final retrieved = scheduleService.getScheduleById(schedule.id);
      expect(retrieved, isNull);
    });

    test('should get schedules by category', () async {
      final workSchedule = ScheduleModel(
        title: 'Work Schedule',
        description: 'Work Description',
        category: 'work',
        tasks: [],
      );

      final studySchedule = ScheduleModel(
        title: 'Study Schedule',
        description: 'Study Description',
        category: 'study',
        tasks: [],
      );

      await scheduleService.saveSchedule(workSchedule);
      await scheduleService.saveSchedule(studySchedule);

      final workSchedules = scheduleService.getSchedulesByCategory('work');
      expect(workSchedules.length, 1);
      expect(workSchedules.first.category, 'work');
    });

    test('should calculate statistics correctly', () async {
      final schedule = ScheduleModel(
        title: 'Test Schedule',
        description: 'Test Description',
        category: 'work',
        aiGenerated: true,
        tasks: [
          TaskModel(
            title: 'Task 1',
            description: 'Description 1',
            startTime: '09:00',
            endTime: '10:00',
            priority: 'high',
            category: 'work',
          ),
        ],
      );

      await scheduleService.saveSchedule(schedule);

      final stats = scheduleService.getStatistics();
      expect(stats['totalSchedules'], 1);
      expect(stats['aiGeneratedCount'], 1);
      expect(stats['totalTasks'], 1);
    });
  });
}
