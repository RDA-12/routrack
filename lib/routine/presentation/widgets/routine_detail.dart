import 'package:material_ui/material_ui.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/progress/progress.dart';

/// Shows progress, streaks, consistency, and completion history of a routine
class RoutineDetail extends StatelessWidget {
  /// Creates new [RoutineDetail]
  const new({
    required this.progress,
    required this.displayedMonth,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPreviousMonth,
    required this.onNextMonth,
    super.key,
  });

  /// Calculated progress data to display
  final RoutineProgress progress;

  /// Month currently displayed in the calendar (`DateTime(year, month)`)
  final DateTime displayedMonth;

  /// Whether navigating to the previous month is allowed
  final bool canGoPrevious;

  /// Whether navigating to the next month is allowed
  final bool canGoNext;

  /// Invoked when the previous month button is pressed
  final VoidCallback onPreviousMonth;

  /// Invoked when the next month button is pressed
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: .start,
        spacing: 16,
        children: [
          Text(
            progress.routine.name,
            style: context.text.headlineSmall,
          ),
          RoutineStatsGrid(progress: progress),
          MonthlyCompletionCalendar(
            progress: progress,
            displayedMonth: displayedMonth,
            canGoPrevious: canGoPrevious,
            canGoNext: canGoNext,
            onPreviousMonth: onPreviousMonth,
            onNextMonth: onNextMonth,
          ),
        ],
      ),
    );
  }
}
