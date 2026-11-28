import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';

import '../../../helper.dart';
import '../../../progress/domain/entities/routine_progress_mocks.dart';

void main() {
  Future<void> pumpWidget(
    WidgetTester tester, {
    RoutineProgress? progress,
    DateTime? displayedMonth,
    bool canGoPrevious = true,
    bool canGoNext = true,
    VoidCallback? onPreviousMonth,
    VoidCallback? onNextMonth,
  }) {
    return tester.pumpWidgetForTest((_) {
      return RoutineDetail(
        progress: progress ?? mockRoutineProgress,
        displayedMonth: displayedMonth ?? DateTime(2026, 11),
        canGoPrevious: canGoPrevious,
        canGoNext: canGoNext,
        onPreviousMonth: onPreviousMonth ?? () {},
        onNextMonth: onNextMonth ?? () {},
      );
    });
  }

  group('RoutineDetail', () {
    group('Render', () {
      testWidgets(
        'shows routine name, RoutineStatsGrid, and MonthlyCompletionCalendar',
        (tester) async {
          final month = DateTime(2026, 11);
          await pumpWidget(
            tester,
            displayedMonth: month,
            canGoPrevious: false,
          );

          expect(find.text(mockRoutineProgress.routine.name), findsOneWidget);

          final statsFinder = find.byType(RoutineStatsGrid);
          expect(statsFinder, findsOneWidget);
          final statsWidget = tester.widget<RoutineStatsGrid>(statsFinder);
          expect(statsWidget.progress, mockRoutineProgress);

          final calendarFinder = find.byType(MonthlyCompletionCalendar);
          expect(calendarFinder, findsOneWidget);
          final calendarWidget = tester.widget<MonthlyCompletionCalendar>(
            calendarFinder,
          );
          expect(calendarWidget.progress, mockRoutineProgress);
          expect(calendarWidget.displayedMonth, month);
          expect(calendarWidget.canGoPrevious, isFalse);
          expect(calendarWidget.canGoNext, isTrue);
        },
      );
    });

    group('Interactions', () {
      testWidgets(
        'calls onPreviousMonth and onNextMonth when navigation buttons tapped',
        (tester) async {
          var prevCalled = 0;
          var nextCalled = 0;
          await pumpWidget(
            tester,
            onPreviousMonth: () => prevCalled++,
            onNextMonth: () => nextCalled++,
          );

          await tester.tap(find.byTooltip('Previous month'));
          await tester.tap(find.byTooltip('Next month'));

          expect(prevCalled, 1);
          expect(nextCalled, 1);
        },
      );
    });
  });
}
