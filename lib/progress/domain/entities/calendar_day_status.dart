/// Visual status of a single calendar day for a routine
enum CalendarDayStatus {
  /// Routine was completed on this day
  completed,

  /// Routine was scheduled in the past and not completed
  missed,

  /// Routine is scheduled today and not yet completed
  pending,

  /// Routine is scheduled on a future day
  upcoming,

  /// Routine was not scheduled on this day or before routine creation
  notScheduled,
}
