import 'package:flutter_test/flutter_test.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';
import 'package:routrack/tracker/tracker.dart';

import 'routine_progress_mocks.dart';

void main() {
  Routine buildRoutine({
    required RoutineSchedule activeSchedule,
    String id = 'routine-1',
    String name = 'Morning Run',
  }) {
    return Routine(
      id: id,
      name: name,
      activeSchedule: activeSchedule,
    );
  }

  RoutineSchedule buildSchedule({
    required String id,
    required List<String> recurrence,
    required DateTime createdAt,
    ScheduleStatus status = .active,
    String routineId = 'routine-1',
  }) {
    return RoutineSchedule(
      id: id,
      routineId: routineId,
      recurrence: recurrence,
      status: status,
      createdAt: createdAt,
    );
  }

  Tracker buildTracker({
    required String id,
    required DateTime date,
    String routineId = 'routine-1',
  }) {
    return Tracker(
      id: id,
      routineId: routineId,
      date: date,
    );
  }

  group('RoutineProgress', () {
    test('equals on all calculated fields', () {
      final schedule = buildSchedule(
        id: 's1',
        recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE'],
        createdAt: DateTime(2026, 11, 2),
      );
      final routine = buildRoutine(activeSchedule: schedule);
      final tracker = buildTracker(id: 't1', date: DateTime(2026, 11, 2));
      final now = DateTime(2026, 11, 4);

      final a = RoutineProgress.calculate(
        routine: routine,
        schedules: [schedule],
        trackers: [tracker],
        now: now,
      );
      final b = RoutineProgress.calculate(
        routine: routine,
        schedules: [schedule],
        trackers: [tracker],
        now: now,
      );
      final c = RoutineProgress.calculate(
        routine: routine,
        schedules: [schedule],
        trackers: const [],
        now: now,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    group('currentStreak', () {
      test('returns 0 for newly created routine with no completions', () {
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: const [],
          now: DateTime(2026, 11, 2),
        );

        expect(progress.currentStreak, 0);
      });

      test('keeps streak alive when today is scheduled and pending', () {
        // Mon Nov 2, Wed Nov 4, Fri Nov 6 (today = Fri Nov 6, pending)
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2, 9)),
            buildTracker(id: 't2', date: DateTime(2026, 11, 4, 9)),
          ],
          now: DateTime(2026, 11, 6, 10),
        );

        expect(progress.currentStreak, 2);
      });

      test('increments streak when today is scheduled and completed', () {
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2)),
            buildTracker(id: 't2', date: DateTime(2026, 11, 4)),
            buildTracker(id: 't3', date: DateTime(2026, 11, 6)),
          ],
          now: DateTime(2026, 11, 6),
        );

        expect(progress.currentStreak, 3);
      });

      test('skips unscheduled rest days without breaking streak', () {
        // Today is Sat Nov 7 (rest day); Mon Nov 2, Wed Nov 4, Fri Nov 6 done
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2)),
            buildTracker(id: 't2', date: DateTime(2026, 11, 4)),
            buildTracker(id: 't3', date: DateTime(2026, 11, 6)),
          ],
          now: DateTime(2026, 11, 7),
        );

        expect(progress.currentStreak, 3);
      });

      test('resets current streak to 0 when previous scheduled day missed', () {
        // Mon Nov 2 done, Wed Nov 4 missed, today is Thu Nov 5
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2)),
          ],
          now: DateTime(2026, 11, 5),
        );

        expect(progress.currentStreak, 0);
      });
    });

    group('bestStreak', () {
      test('retains past peak after streak breaks', () {
        // Week 1: Mon Nov 2, Wed Nov 4, Fri Nov 6 (3 streak)
        // Week 2: Mon Nov 9 missed, Wed Nov 11 done, Fri Nov 13 pending
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2)),
            buildTracker(id: 't2', date: DateTime(2026, 11, 4)),
            buildTracker(id: 't3', date: DateTime(2026, 11, 6)),
            buildTracker(id: 't4', date: DateTime(2026, 11, 11)),
          ],
          now: DateTime(2026, 11, 13),
        );

        expect(progress.bestStreak, 3);
        expect(progress.currentStreak, 1);
      });
    });

    group('historical schedule changes', () {
      test('uses old schedule before changingDate and new schedule from '
          'changingDate forward', () {
        // Old (Nov 2 - Nov 8): Mon, Wed (Nov 2, Nov 4)
        // New (from Tue Nov 10 forward): Mon, Tue, Wed
        //   (Tue Nov 10, Wed Nov 11, Mon Nov 16)
        // Mon Nov 9 is BEFORE Nov 10, so old schedule applies -> Mon Nov 9
        // is scheduled!
        final oldSchedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE'],
          createdAt: DateTime(2026, 11, 2, 8),
          status: .inactive,
        );
        final newSchedule = buildSchedule(
          id: 's2',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,TU,WE'],
          createdAt: DateTime(2026, 11, 10, 14),
        );
        // Complete Mon Nov 2, Wed Nov 4, Mon Nov 9, Tue Nov 10, Wed Nov 11
        // Today is Thu Nov 12.
        // Notice: Tue Nov 3 was NOT scheduled under oldSchedule -> not missed!
        // Tue Nov 10 IS scheduled under newSchedule (changingDate) -> counted!
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: newSchedule),
          schedules: [newSchedule, oldSchedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2)),
            buildTracker(id: 't2', date: DateTime(2026, 11, 4)),
            buildTracker(id: 't3', date: DateTime(2026, 11, 9)),
            buildTracker(id: 't4', date: DateTime(2026, 11, 10)),
            buildTracker(id: 't5', date: DateTime(2026, 11, 11)),
          ],
          now: DateTime(2026, 11, 12),
        );

        expect(progress.currentStreak, 5);
        expect(progress.bestStreak, 5);
        expect(progress.completedScheduledDays, 5);
        expect(progress.totalScheduledDays, 5);
        expect(progress.completionRate, 1.0);
        expect(
          progress.statusForDate(DateTime(2026, 11, 3)),
          CalendarDayStatus.notScheduled,
        );
        expect(
          progress.statusForDate(DateTime(2026, 11, 10)),
          CalendarDayStatus.completed,
        );
      });

      test('picks latest schedule when updated multiple times on same day', () {
        final s1 = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO'],
          createdAt: DateTime(2026, 11, 2, 9),
          status: .inactive,
        );
        final s2 = buildSchedule(
          id: 's2',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=TU'],
          createdAt: DateTime(2026, 11, 2, 15),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: s2),
          schedules: [s1, s2],
          trackers: const [],
          now: DateTime(2026, 11, 3),
        );

        // On Nov 2, s2 (Tue) wins over s1 (Mon) -> Nov 2 is not scheduled.
        // Nov 3 (Tue) is today and pending.
        expect(
          progress.statusForDate(DateTime(2026, 11, 2)),
          CalendarDayStatus.notScheduled,
        );
        expect(
          progress.statusForDate(DateTime(2026, 11, 3)),
          CalendarDayStatus.pending,
        );
      });
    });

    group('completionRate, totalCompletions, lastCompletionDate', () {
      test('excludes pending today from completion rate denominator', () {
        // Mon Nov 2 done, Wed Nov 4 missed, Fri Nov 6 pending -> 1 / 2 = 0.5
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
          createdAt: DateTime(2026, 11, 2),
        );
        final lastDate = DateTime(2026, 11, 2, 18, 30);
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: lastDate),
          ],
          now: DateTime(2026, 11, 6),
        );

        expect(progress.completedScheduledDays, 1);
        expect(progress.totalScheduledDays, 2);
        expect(progress.completionRate, 0.5);
        expect(progress.totalCompletions, 1);
        expect(progress.lastCompletionDate, lastDate);
      });

      test('includes today in denominator when completed today', () {
        // Mon Nov 2 done, Wed Nov 4 pending -> wait, Wed Nov 4 done -> 2 / 2
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE'],
          createdAt: DateTime(2026, 11, 2),
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: [
            buildTracker(id: 't1', date: DateTime(2026, 11, 2)),
            buildTracker(id: 't2', date: DateTime(2026, 11, 4)),
          ],
          now: DateTime(2026, 11, 4),
        );

        expect(progress.completedScheduledDays, 2);
        expect(progress.totalScheduledDays, 2);
        expect(progress.completionRate, 1.0);
      });

      test('returns 0.0 rate and null lastCompletionDate when 0 scheduled', () {
        final schedule = buildSchedule(
          id: 's1',
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO'],
          createdAt: DateTime(2026, 11, 3), // Tuesday
        );
        final progress = RoutineProgress.calculate(
          routine: buildRoutine(activeSchedule: schedule),
          schedules: [schedule],
          trackers: const [],
          now: DateTime(2026, 11, 3),
        );

        expect(progress.totalScheduledDays, 0);
        expect(progress.completionRate, 0.0);
        expect(progress.totalCompletions, 0);
        expect(progress.lastCompletionDate, isNull);
      });
    });

    group('statusForDate', () {
      test('returns completed, missed, pending, upcoming, notScheduled', () {
        // mockProgressReferenceDate is Wed Nov 25, 2026
        // Schedule is Mon, Wed, Fri starting Nov 1, 2026
        // Tracked: Fri Nov 20, Mon Nov 23
        // Nov 18 (Wed) -> missed
        // Nov 19 (Thu) -> notScheduled
        // Oct 30 (Fri, before startDate) -> notScheduled
        // Nov 20 (Fri) -> completed
        // Nov 25 (Wed, today) -> pending
        // Nov 27 (Fri, future) -> upcoming
        expect(
          mockRoutineProgress.statusForDate(DateTime(2026, 10, 30)),
          CalendarDayStatus.notScheduled,
        );
        expect(
          mockRoutineProgress.statusForDate(DateTime(2026, 11, 18)),
          CalendarDayStatus.missed,
        );
        expect(
          mockRoutineProgress.statusForDate(DateTime(2026, 11, 19)),
          CalendarDayStatus.notScheduled,
        );
        expect(
          mockRoutineProgress.statusForDate(DateTime(2026, 11, 20)),
          CalendarDayStatus.completed,
        );
        expect(
          mockRoutineProgress.statusForDate(DateTime(2026, 11, 25)),
          CalendarDayStatus.pending,
        );
        expect(
          mockRoutineProgress.statusForDate(DateTime(2026, 11, 27)),
          CalendarDayStatus.upcoming,
        );
      });
    });
  });
}
