import 'package:equatable/equatable.dart';
import 'package:routrack/progress/domain/entities/calendar_day_status.dart';
import 'package:routrack/routine/domain/domain.dart';
import 'package:routrack/tracker/tracker.dart';

/// Aggregated progress, streaks, consistency, and calendar history
/// for a single [Routine].
final class RoutineProgress extends Equatable {
  /// Creates new [RoutineProgress]
  new({
    required this.routine,
    required this.schedules,
    required this.trackers,
    required this.referenceDate,
    required this.startDate,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalCompletions,
    required this.completedScheduledDays,
    required this.totalScheduledDays,
    required this.lastCompletionDate,
  });

  /// Calculates [RoutineProgress] from [routine], its [schedules] history,
  /// [trackers], and current timestamp [now].
  factory calculate({
    required Routine routine,
    required List<RoutineSchedule> schedules,
    required List<Tracker> trackers,
    required DateTime now,
  }) {
    final sortedSchedules = List<RoutineSchedule>.of(schedules)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (sortedSchedules.isEmpty) {
      sortedSchedules.add(routine.activeSchedule);
    }

    final today = _toLocalDate(now);
    final startDate = _toLocalDate(sortedSchedules.first.createdAt);
    final completedDays = {
      for (final tracker in trackers) _toLocalDate(tracker.date),
    };

    DateTime? lastCompletionDate;
    for (final tracker in trackers) {
      if (lastCompletionDate == null ||
          tracker.date.compareTo(lastCompletionDate) > 0) {
        lastCompletionDate = tracker.date;
      }
    }

    var bestStreak = 0;
    var runningStreak = 0;
    var completedScheduledDays = 0;
    var totalScheduledDays = 0;

    for (
      var day = startDate;
      !day.isAfter(today);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      final schedule = _scheduleForDay(day, sortedSchedules);
      final isScheduled = schedule != null && schedule.includes(day);
      if (!isScheduled) continue;

      final isCompleted = completedDays.contains(day);
      final isToday = day == today;

      if (isCompleted) {
        runningStreak++;
        if (runningStreak > bestStreak) {
          bestStreak = runningStreak;
        }
        completedScheduledDays++;
        totalScheduledDays++;
      } else if (isToday) {
        // Pending today: do not break streak or count in denominator yet.
        continue;
      } else {
        runningStreak = 0;
        totalScheduledDays++;
      }
    }

    var currentStreak = 0;
    for (
      var day = today;
      !day.isBefore(startDate);
      day = DateTime(day.year, day.month, day.day - 1)
    ) {
      final schedule = _scheduleForDay(day, sortedSchedules);
      final isScheduled = schedule != null && schedule.includes(day);
      if (!isScheduled) continue;

      final isCompleted = completedDays.contains(day);
      if (isCompleted) {
        currentStreak++;
      } else if (day == today) {
        // Pending today keeps the existing streak alive.
        continue;
      } else {
        break;
      }
    }

    return RoutineProgress(
      routine: routine,
      schedules: List.unmodifiable(sortedSchedules),
      trackers: List.unmodifiable(trackers),
      referenceDate: today,
      startDate: startDate,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalCompletions: completedDays.length,
      completedScheduledDays: completedScheduledDays,
      totalScheduledDays: totalScheduledDays,
      lastCompletionDate: lastCompletionDate,
    );
  }

  /// Target routine
  final Routine routine;

  /// All schedules (active and inactive) sorted by creation time ascending
  final List<RoutineSchedule> schedules;

  /// All trackers recorded for [routine]
  final List<Tracker> trackers;

  /// Local calendar date used as "today" for calculations
  final DateTime referenceDate;

  /// Earliest local calendar date when the routine started
  final DateTime startDate;

  /// Current consecutive scheduled days completed (pending today allowed)
  final int currentStreak;

  /// Highest historical consecutive scheduled days completed
  final int bestStreak;

  /// Total number of unique days the routine was completed
  final int totalCompletions;

  /// Number of scheduled days completed up to [referenceDate]
  final int completedScheduledDays;

  /// Total scheduled days evaluated up to [referenceDate]
  /// (excluding today if pending)
  final int totalScheduledDays;

  /// Timestamp of the most recent completion, or null if never completed
  final DateTime? lastCompletionDate;

  late final Set<DateTime> _completedDays = {
    for (final tracker in trackers) _toLocalDate(tracker.date),
  };

  /// All-time completion rate in `[0.0, 1.0]`
  double get completionRate =>
      totalScheduledDays == 0 ? 0 : completedScheduledDays / totalScheduledDays;

  /// Returns the [CalendarDayStatus] for [date]
  CalendarDayStatus statusForDate(DateTime date) {
    final day = _toLocalDate(date);
    if (_completedDays.contains(day)) {
      return .completed;
    }
    if (day.isBefore(startDate)) {
      return .notScheduled;
    }
    final schedule = _scheduleForDay(day, schedules);
    if (schedule == null || !schedule.includes(day)) {
      return .notScheduled;
    }
    if (day.isBefore(referenceDate)) {
      return .missed;
    }
    if (day == referenceDate) {
      return .pending;
    }
    return .upcoming;
  }

  static DateTime _toLocalDate(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static RoutineSchedule? _scheduleForDay(
    DateTime day,
    List<RoutineSchedule> sortedSchedules,
  ) {
    RoutineSchedule? activeOnDay;
    for (final schedule in sortedSchedules) {
      final effectiveDate = _toLocalDate(schedule.createdAt);
      if (!effectiveDate.isAfter(day)) {
        activeOnDay = schedule;
      }
    }
    return activeOnDay;
  }

  @override
  List<Object?> get props => [
    routine,
    schedules,
    trackers,
    referenceDate,
    startDate,
    currentStreak,
    bestStreak,
    totalCompletions,
    completedScheduledDays,
    totalScheduledDays,
    lastCompletionDate,
  ];
}
