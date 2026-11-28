import 'package:material_ui/material_ui.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/progress/domain/domain.dart';

/// Displays numeric progress metrics for a single routine
class RoutineStatsGrid extends StatelessWidget {
  /// Creates new [RoutineStatsGrid]
  const new({required this.progress, super.key});

  /// Progress metrics to display
  final RoutineProgress progress;

  static const _monthAbbreviations = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = _monthAbbreviations[local.month - 1];
    return '$month ${local.day}, ${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final currentUnit = progress.currentStreak == 1 ? 'day' : 'days';
    final bestUnit = progress.bestStreak == 1 ? 'day' : 'days';
    final totalUnit = progress.totalCompletions == 1 ? 'time' : 'times';
    final rateValue = progress.totalScheduledDays == 0
        ? '—'
        : '${(progress.completionRate * 100).round()}%';
    final rateSubtitle =
        '${progress.completedScheduledDays} / '
        '${progress.totalScheduledDays} scheduled';
    final lastDate = progress.lastCompletionDate;
    final lastCompletedValue = lastDate == null
        ? 'Never'
        : _formatDate(lastDate);

    return Column(
      spacing: 8,
      crossAxisAlignment: .stretch,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _StatCard(
                label: 'Current streak',
                value: '${progress.currentStreak}',
                subtitle: currentUnit,
              ),
            ),
            Expanded(
              child: _StatCard(
                label: 'Best streak',
                value: '${progress.bestStreak}',
                subtitle: bestUnit,
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _StatCard(
                label: 'Completion rate',
                value: rateValue,
                subtitle: rateSubtitle,
              ),
            ),
            Expanded(
              child: _StatCard(
                label: 'Total completions',
                value: '${progress.totalCompletions}',
                subtitle: totalUnit,
              ),
            ),
          ],
        ),
        _StatCard(
          label: 'Last completed',
          value: lastCompletedValue,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      margin: .zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 4,
          crossAxisAlignment: .start,
          children: [
            Text(
              label,
              style: context.text.labelMedium?.copyWith(
                color: context.color.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: context.text.headlineSmall,
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: context.text.bodySmall?.copyWith(
                  color: context.color.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
