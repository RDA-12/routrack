import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:routrack/progress/progress.dart';

import '../../../helper.dart';
import '../../domain/entities/routine_progress_mocks.dart';

void main() {
  Future<void> pumpWidget(
    WidgetTester tester, {
    required RoutineProgress progress,
    required DateTime displayedMonth,
    bool canGoPrevious = true,
    bool canGoNext = true,
    VoidCallback? onPreviousMonth,
    VoidCallback? onNextMonth,
  }) {
    return tester.pumpWidgetForTest((_) {
      return SingleChildScrollView(
        child: MonthlyCompletionCalendar(
          progress: progress,
          displayedMonth: displayedMonth,
          canGoPrevious: canGoPrevious,
          canGoNext: canGoNext,
          onPreviousMonth: onPreviousMonth ?? () {},
          onNextMonth: onNextMonth ?? () {},
        ),
      );
    });
  }

  group('MonthlyCompletionCalendar', () {
    group('Render', () {
      testWidgets(
        'renders Monday-first headers, month title, and day statuses',
        (tester) async {
          await pumpWidget(
            tester,
            progress: mockRoutineProgress,
            displayedMonth: DateTime(2026, 11),
          );

          expect(find.text('November 2026'), findsOneWidget);
          for (final label in [
            'Mon',
            'Tue',
            'Wed',
            'Thu',
            'Fri',
            'Sat',
            'Sun',
          ]) {
            expect(find.text(label), findsOneWidget);
          }

          expect(
            find.byKey(const ValueKey('calendar-day-20-completed')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('calendar-day-18-missed')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('calendar-day-25-pending')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('calendar-day-27-upcoming')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('calendar-day-19-notScheduled')),
            findsOneWidget,
          );
        },
      );

      testWidgets('disables navigation buttons according to flags', (
        tester,
      ) async {
        await pumpWidget(
          tester,
          progress: mockRoutineProgress,
          displayedMonth: DateTime(2026, 11),
          canGoPrevious: false,
          canGoNext: false,
        );

        final prevButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_left_rounded),
        );
        final nextButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_right_rounded),
        );

        expect(prevButton.onPressed, isNull);
        expect(nextButton.onPressed, isNull);
      });
    });

    group('Interactions', () {
      testWidgets('invokes callbacks when prev and next buttons tapped', (
        tester,
      ) async {
        var prevCalled = 0;
        var nextCalled = 0;
        await pumpWidget(
          tester,
          progress: mockRoutineProgress,
          displayedMonth: DateTime(2026, 11),
          onPreviousMonth: () => prevCalled++,
          onNextMonth: () => nextCalled++,
        );

        await tester.tap(find.byTooltip('Previous month'));
        await tester.tap(find.byTooltip('Next month'));

        expect(prevCalled, 1);
        expect(nextCalled, 1);
      });
    });
  });
}
