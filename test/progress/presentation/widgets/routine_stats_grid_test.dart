import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../helper.dart';

void main() {
  Future<void> pumpWidget(
    WidgetTester tester, {
    required RoutineProgress progress,
  }) {
    return tester.pumpWidgetForTest((_) {
      return SingleChildScrollView(
        child: RoutineStatsGrid(progress: progress),
      );
    });
  }

  group('RoutineStatsGrid', () {
    testWidgets('renders all 5 metrics when populated', (tester) async {
      final schedule = RoutineSchedule(
        id: 's1',
        routineId: 'r1',
        recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
        status: .active,
        createdAt: DateTime(2026, 11, 2),
      );
      final progress = RoutineProgress.calculate(
        routine: Routine(id: 'r1', name: 'Run', activeSchedule: schedule),
        schedules: [schedule],
        trackers: [
          Tracker(id: 't1', routineId: 'r1', date: DateTime(2026, 11, 2)),
          Tracker(id: 't2', routineId: 'r1', date: DateTime(2026, 11, 4)),
        ],
        now: DateTime(2026, 11, 6),
      );

      await pumpWidget(tester, progress: progress);

      expect(find.text('Current streak'), findsOneWidget);
      expect(find.text('Best streak'), findsOneWidget);
      expect(find.text('Completion rate'), findsOneWidget);
      expect(find.text('Total completions'), findsOneWidget);
      expect(find.text('Last completed'), findsOneWidget);

      expect(find.text('2'), findsNWidgets(3));
      expect(find.text('days'), findsNWidgets(2));
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('2 / 2 scheduled'), findsOneWidget);
      expect(find.text('times'), findsOneWidget);
      expect(find.text('Nov 4, 2026'), findsOneWidget);
    });

    testWidgets('renders Never and dash when empty', (tester) async {
      final schedule = RoutineSchedule(
        id: 's1',
        routineId: 'r1',
        recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO'],
        status: .active,
        createdAt: DateTime(2026, 11, 3),
      );
      final progress = RoutineProgress.calculate(
        routine: Routine(id: 'r1', name: 'Run', activeSchedule: schedule),
        schedules: [schedule],
        trackers: const [],
        now: DateTime(2026, 11, 3),
      );

      await pumpWidget(tester, progress: progress);

      expect(find.text('—'), findsOneWidget);
      expect(find.text('0 / 0 scheduled'), findsOneWidget);
      expect(find.text('Never'), findsOneWidget);
    });
  });
}
