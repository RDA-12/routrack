import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../routine/domain/entities/routine_mocks.dart';

final mockProgressReferenceDate = DateTime(2026, 11, 25);

final mockRoutineProgress = RoutineProgress.calculate(
  routine: Routine(
    id: mockRoutine.id,
    name: mockRoutine.name,
    activeSchedule: RoutineSchedule(
      id: 'schedule-id',
      routineId: mockRoutine.id,
      recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
      status: .active,
      createdAt: DateTime(2026, 11),
    ),
  ),
  schedules: [
    RoutineSchedule(
      id: 'schedule-id',
      routineId: mockRoutine.id,
      recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
      status: .active,
      createdAt: DateTime(2026, 11),
    ),
  ],
  trackers: [
    Tracker(
      id: 'tracker-1',
      routineId: mockRoutine.id,
      date: DateTime(2026, 11, 20),
    ),
    Tracker(
      id: 'tracker-2',
      routineId: mockRoutine.id,
      date: DateTime(2026, 11, 23),
    ),
  ],
  now: mockProgressReferenceDate,
);
