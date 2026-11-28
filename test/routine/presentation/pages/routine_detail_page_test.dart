import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/app_exception.dart';
import 'package:routrack/routine/routine.dart';

import '../../../common/di_mock.dart';
import '../../../helper.dart';
import '../../domain/entities/routine_mocks.dart';

void main() {
  const saveParams = CreateRoutineParams(
    name: 'updated-name',
    days: {.mon, .fri},
  );
  final updatedRoutine = Routine(
    id: mockRoutine.id,
    name: saveParams.name,
    activeSchedule: mockRoutine.activeSchedule,
  );
  late SingleRoutineBloc singleRoutineBloc;
  late RoutineMutationBloc routineMutationBloc;

  setUpAll(() {
    registerFallbackValue(
      RoutineMutationUpdateRequested(
        routine: mockRoutine,
        params: UpdateRoutineParams(
          id: mockRoutine.id,
          name: saveParams.name,
          days: saveParams.days,
        ),
      ),
    );
    initializeMockDependencies();
  });

  setUp(() {
    singleRoutineBloc = di<SingleRoutineBloc>();
    routineMutationBloc = di<RoutineMutationBloc>();
    whenListen(
      singleRoutineBloc,
      Stream.value(SingleRoutineLoadSuccess(routine: mockRoutine)),
      initialState: SingleRoutineLoadSuccess(routine: mockRoutine),
    );
    when(singleRoutineBloc.close).thenAnswer((_) async {});
    whenListen(
      routineMutationBloc,
      Stream.value(const RoutineMutationState()),
      initialState: const RoutineMutationState(),
    );
    when(routineMutationBloc.close).thenAnswer((_) async {});
  });

  tearDown(() {
    reset(singleRoutineBloc);
    reset(routineMutationBloc);
  });

  Future<void> pumpWidget(WidgetTester tester) {
    return tester.pumpPageForTest(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => RoutineDetailPage(
            id: mockRoutine.id,
          ),
        ),
      ],
    );
  }

  group('RoutineDetailPage', () {
    group('Init', () {
      testWidgets(
        'add SingleRoutineSubscribeByIdRequested event once',
        (tester) async {
          await pumpWidget(tester);

          verify(
            () => singleRoutineBloc.add(
              SingleRoutineSubscribeByIdRequested(mockRoutine.id),
            ),
          ).called(1);
        },
      );
    });

    group('Render', () {
      testWidgets('provides RoutineMutationBloc', (tester) async {
        await pumpWidget(tester);

        final finder = find.byType(BlocProvider<RoutineMutationBloc>);

        expect(finder, findsOneWidget);
      });

      testWidgets('use LoadingOverlay', (tester) async {
        await pumpWidget(tester);

        final finder = find.byType(LoadingOverlay);

        expect(finder, findsOneWidget);
      });

      testWidgets(
        'shows LoadingIndicator when state is initial',
        (tester) async {
          whenListen(
            singleRoutineBloc,
            Stream.value(const SingleRoutineInitial()),
            initialState: const SingleRoutineInitial(),
          );
          await pumpWidget(tester);

          final finder = find.byType(LoadingIndicator);

          expect(finder, findsOneWidget);
        },
      );

      testWidgets(
        'shows LoadingIndicator when state is loading',
        (tester) async {
          whenListen(
            singleRoutineBloc,
            Stream.value(const SingleRoutineLoadData()),
            initialState: const SingleRoutineLoadData(),
          );
          await pumpWidget(tester);

          final finder = find.byType(LoadingIndicator);

          expect(finder, findsOneWidget);
        },
      );

      testWidgets(
        'shows RoutineForm when state is loaded',
        (tester) async {
          await pumpWidget(tester);

          final finder = find.byType(RoutineForm);
          final widget = tester.widget<RoutineForm>(finder);

          expect(finder, findsOneWidget);
          expect(widget.initialRoutine, mockRoutine);
        },
      );

      testWidgets(
        'shows AppExceptionBox when state is failed',
        (tester) async {
          whenListen(
            singleRoutineBloc,
            Stream.value(
              SingleRoutineLoadFailed(exception: AppException.test()),
            ),
            initialState: SingleRoutineLoadFailed(
              exception: AppException.test(),
            ),
          );
          await pumpWidget(tester);

          final finder = find.byType(AppExceptionBox);
          final widget = tester.widget<AppExceptionBox>(finder);

          expect(finder, findsOneWidget);
          expect(widget.title, 'Failed to load routine data');
          expect(widget.exception, AppException.test());
        },
      );

      testWidgets(
        'shows LoadingIndicator when isUpdating state is true',
        (tester) async {
          final controller = StreamController<RoutineMutationState>.broadcast();
          when(() => routineMutationBloc.stream)
              .thenAnswer((_) => controller.stream);

          await pumpWidget(tester);
          final finder = find.descendant(
            of: find.byType(LoadingOverlay),
            matching: find.byType(LoadingIndicator),
          );
          expect(finder, findsNothing);

          controller.add(const RoutineMutationState(isUpdating: true));
          await tester.pump();

          expect(finder, findsOneWidget);
        },
      );

      testWidgets(
        'shows correct result on LoadingOverlay when updated notice emitted',
        (tester) async {
          final controller = StreamController<RoutineMutationState>.broadcast();
          when(() => routineMutationBloc.stream)
              .thenAnswer((_) => controller.stream);

          await pumpWidget(tester);
          controller.add(const RoutineMutationState(isUpdating: true));
          await tester.pump();
          controller.add(
            RoutineMutationState(
              notice: UpdatedNoticeUI(
                before: mockRoutine,
                after: updatedRoutine,
              ),
            ),
          );
          await tester.pump();

          final loadingOverlayResultFinder = find.descendant(
            of: find.byType(LoadingOverlay),
            matching: find.byType(LoadingOverlayResultWidget),
          );
          expect(loadingOverlayResultFinder, findsOneWidget);
          final widget = tester.widget<LoadingOverlayResultWidget>(
            loadingOverlayResultFinder,
          );
          expect(
            widget.result,
            LoadingOverlayResult(
              title: 'Routine updated',
              content:
                  'Your "${updatedRoutine.name}" routine has been updated.',
            ),
          );
        },
      );

      testWidgets(
        'shows correct result on LoadingOverlay '
        'when failed notice emitted after update failed',
        (tester) async {
          final controller = StreamController<RoutineMutationState>.broadcast();
          when(() => routineMutationBloc.stream)
              .thenAnswer((_) => controller.stream);

          await pumpWidget(tester);
          controller.add(const RoutineMutationState(isUpdating: true));
          await tester.pump();
          controller.add(
            RoutineMutationState(
              notice: FailedNoticeUI(
                data: mockRoutine,
                operation: .update,
                exception: AppException.test(),
              ),
            ),
          );
          await tester.pump();

          final loadingOverlayResultFinder = find.descendant(
            of: find.byType(LoadingOverlay),
            matching: find.byType(LoadingOverlayResultWidget),
          );
          expect(loadingOverlayResultFinder, findsOneWidget);
          final widget = tester.widget<LoadingOverlayResultWidget>(
            loadingOverlayResultFinder,
          );
          expect(
            widget.result,
            const LoadingOverlayResult(
              title: 'Update routine failed',
              content:
                  'There is unexpected failure happened. '
                  'We will take a look into that shortly. '
                  'Please, try again later',
            ),
          );
        },
      );
    });

    group('Side Effects', () {
      testWidgets(
        'add RoutineMutationUpdateRequested event with correct params '
        'when onRoutineSaved called',
        (tester) async {
          await pumpWidget(tester);

          final finder = find.byType(RoutineDetail);
          expect(finder, findsOneWidget);
          final widget = tester.widget<RoutineDetail>(finder);
          widget.onRoutineSaved!(saveParams);

          verify(
            () => routineMutationBloc.add(
              RoutineMutationUpdateRequested(
                routine: mockRoutine,
                params: UpdateRoutineParams(
                  id: mockRoutine.id,
                  name: saveParams.name,
                  days: saveParams.days,
                ),
              ),
            ),
          ).called(1);
        },
      );
    });
  });
}
