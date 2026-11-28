import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';

import '../../../common/di_mock.dart';
import '../../../helper.dart';
import '../../../progress/domain/entities/routine_progress_mocks.dart';

void main() {
  final routineId = mockRoutineProgress.routine.id;
  late RoutineProgressBloc routineProgressBloc;

  setUpAll(initializeMockDependencies);

  setUp(() {
    routineProgressBloc = di<RoutineProgressBloc>();
    whenListen(
      routineProgressBloc,
      Stream.value(
        RoutineProgressLoadSuccess(
          progress: mockRoutineProgress,
          displayedMonth: DateTime(2026, 11),
        ),
      ),
      initialState: RoutineProgressLoadSuccess(
        progress: mockRoutineProgress,
        displayedMonth: DateTime(2026, 11),
      ),
    );
    when(routineProgressBloc.close).thenAnswer((_) async {});
  });

  tearDown(() {
    reset(routineProgressBloc);
  });

  Future<void> pumpWidget(WidgetTester tester) {
    return tester.pumpPageForTest(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => RoutineDetailPage(id: routineId),
        ),
      ],
    );
  }

  group('RoutineDetailPage', () {
    group('Init', () {
      testWidgets('adds RoutineProgressSubscribeRequested once', (
        tester,
      ) async {
        await pumpWidget(tester);

        verify(
          () => routineProgressBloc.add(
            RoutineProgressSubscribeRequested(routineId),
          ),
        ).called(1);
      });
    });

    group('Render', () {
      testWidgets('shows LoadingIndicator when state is initial', (
        tester,
      ) async {
        whenListen(
          routineProgressBloc,
          Stream.value(const RoutineProgressInitial()),
          initialState: const RoutineProgressInitial(),
        );

        await pumpWidget(tester);

        expect(find.byType(LoadingIndicator), findsOneWidget);
      });

      testWidgets('shows LoadingIndicator when state is loading', (
        tester,
      ) async {
        whenListen(
          routineProgressBloc,
          Stream.value(const RoutineProgressLoadData()),
          initialState: const RoutineProgressLoadData(),
        );

        await pumpWidget(tester);

        expect(find.byType(LoadingIndicator), findsOneWidget);
      });

      testWidgets('shows RoutineDetail when state is loaded', (tester) async {
        await pumpWidget(tester);

        final finder = find.byType(RoutineDetail);
        expect(finder, findsOneWidget);
        final widget = tester.widget<RoutineDetail>(finder);
        expect(widget.progress, mockRoutineProgress);
        expect(widget.displayedMonth, DateTime(2026, 11));
      });

      testWidgets('shows AppExceptionBox when state is failed', (tester) async {
        whenListen(
          routineProgressBloc,
          Stream.value(
            RoutineProgressLoadFailed(exception: AppException.test()),
          ),
          initialState: RoutineProgressLoadFailed(
            exception: AppException.test(),
          ),
        );

        await pumpWidget(tester);

        final finder = find.byType(AppExceptionBox);
        expect(finder, findsOneWidget);
        final widget = tester.widget<AppExceptionBox>(finder);
        expect(widget.title, 'Failed to load routine data');
        expect(widget.exception, AppException.test());
      });
    });

    group('Interactions', () {
      testWidgets('dispatches RoutineProgressMonthChanged on month tap', (
        tester,
      ) async {
        final multiMonthSchedule = RoutineSchedule(
          id: 's1',
          routineId: routineId,
          recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO'],
          status: .active,
          createdAt: DateTime(2026, 9),
        );
        final progress = RoutineProgress.calculate(
          routine: Routine(
            id: routineId,
            name: 'Routine',
            activeSchedule: multiMonthSchedule,
          ),
          schedules: [multiMonthSchedule],
          trackers: const [],
          now: DateTime(2026, 11, 25),
        );
        final loadedState = RoutineProgressLoadSuccess(
          progress: progress,
          displayedMonth: DateTime(2026, 10),
        );
        whenListen(
          routineProgressBloc,
          Stream.value(loadedState),
          initialState: loadedState,
        );

        await pumpWidget(tester);

        await tester.tap(find.byTooltip('Previous month'));
        verify(
          () => routineProgressBloc.add(
            RoutineProgressMonthChanged(DateTime(2026, 9)),
          ),
        ).called(1);

        await tester.tap(find.byTooltip('Next month'));
        verify(
          () => routineProgressBloc.add(
            RoutineProgressMonthChanged(DateTime(2026, 11)),
          ),
        ).called(1);
      });
    });
  });
}
