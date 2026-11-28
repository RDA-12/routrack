import 'package:material_ui/material_ui.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/progress/domain/domain.dart';

/// Displays a read-only Monday-first monthly calendar of routine completions
class MonthlyCompletionCalendar extends StatelessWidget {
  /// Creates new [MonthlyCompletionCalendar]
  const new({
    required this.progress,
    required this.displayedMonth,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPreviousMonth,
    required this.onNextMonth,
    super.key,
  });

  /// Routine progress used to compute each day's status
  final RoutineProgress progress;

  /// Month currently displayed (`DateTime(year, month)`)
  final DateTime displayedMonth;

  /// Whether navigating to the previous month is allowed
  final bool canGoPrevious;

  /// Whether navigating to the next month is allowed
  final bool canGoNext;

  /// Invoked when the previous month button is pressed
  final VoidCallback onPreviousMonth;

  /// Invoked when the next month button is pressed
  final VoidCallback onNextMonth;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(displayedMonth.year, displayedMonth.month);
    final daysInMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month + 1,
      0,
    ).day;
    final leadingEmpty = firstDay.weekday - 1;
    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final monthTitle =
        '${_monthNames[displayedMonth.month - 1]} ${displayedMonth.year}';

    return Card.outlined(
      margin: .zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 12,
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: canGoPrevious ? onPreviousMonth : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Text(
                  monthTitle,
                  style: context.text.titleMedium,
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: canGoNext ? onNextMonth : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Table(
              children: [
                TableRow(
                  children: _weekdayLabels.map((label) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Center(
                        child: Text(
                          label,
                          style: context.text.labelSmall?.copyWith(
                            color: context.color.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                for (var row = 0; row < rowCount; row++)
                  TableRow(
                    children: [
                      for (var col = 0; col < 7; col++)
                        _buildCell(row * 7 + col, leadingEmpty, daysInMonth),
                    ],
                  ),
              ],
            ),
            const _CalendarLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(int index, int leadingEmpty, int daysInMonth) {
    final day = index - leadingEmpty + 1;
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: 40);
    }
    final date = DateTime(displayedMonth.year, displayedMonth.month, day);
    final status = progress.statusForDate(date);
    return _CalendarDayCell(
      key: ValueKey('calendar-day-$day-${status.name}'),
      day: day,
      status: status,
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const new({
    required this.day,
    required this.status,
    super.key,
  });

  final int day;
  final CalendarDayStatus status;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final (BoxDecoration? decoration, Color textColor) = switch (status) {
      .completed => (
        BoxDecoration(
          shape: .circle,
          color: color.primary,
        ),
        color.onPrimary,
      ),
      .missed => (
        BoxDecoration(
          shape: .circle,
          color: color.errorContainer,
        ),
        color.onErrorContainer,
      ),
      .pending => (
        BoxDecoration(
          shape: .circle,
          border: .all(color: color.primary, width: 1.5),
        ),
        color.primary,
      ),
      .upcoming => (
        BoxDecoration(
          shape: .circle,
          border: .all(color: color.outlineVariant),
        ),
        color.onSurface,
      ),
      .notScheduled => (
        null,
        color.onSurfaceVariant,
      ),
    };

    return SizedBox(
      height: 40,
      child: Center(
        child: Container(
          width: 32,
          height: 32,
          decoration: decoration,
          alignment: .center,
          child: Text(
            '$day',
            style: context.text.bodySmall?.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: .center,
      children: [
        _LegendItem(
          label: 'Completed',
          decoration: BoxDecoration(shape: .circle, color: color.primary),
        ),
        _LegendItem(
          label: 'Missed',
          decoration: BoxDecoration(
            shape: .circle,
            color: color.errorContainer,
          ),
        ),
        _LegendItem(
          label: 'Today',
          decoration: BoxDecoration(
            shape: .circle,
            border: .all(color: color.primary, width: 1.5),
          ),
        ),
        _LegendItem(
          label: 'Upcoming',
          decoration: BoxDecoration(
            shape: .circle,
            border: .all(color: color.outlineVariant),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const new({
    required this.label,
    required this.decoration,
  });

  final String label;
  final BoxDecoration decoration;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      spacing: 4,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: decoration,
        ),
        Text(
          label,
          style: context.text.labelSmall?.copyWith(
            color: context.color.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
