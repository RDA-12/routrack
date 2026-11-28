import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../common/di_mock.dart';
import '../../domain/entities/routine_progress_mocks.dart';

void main() {
  final routineId = mockRoutineProgress.routine.id;
  late WatchRoutineProgressUseCase watchRoutineProgressUseCase;

  setUpAll(initializeMockDependencies);

  setUp(() {
    watchRoutineProgressUseCase = di<WatchRoutineProgressUseCase>();
    when(() => watchRoutineProgressUseCase(routineId)).thenAnswer(
      (_) => Stream.value(AppResult.success(mockRoutineProgress)),
    );
  });

  tearDown(() {
    reset(watchRoutineProgressUseCase);
  });

  RoutineProgressBloc buildBloc() {
    return RoutineProgressBloc(
      watchRoutineProgressUseCase: watchRoutineProgressUseCase,
    );
  }

  group('RoutineProgressBloc', () {
    test('has correct initial state', () {
      final bloc = buildBloc();

      expect(bloc.state, const RoutineProgressInitial());
    });

    group('RoutineProgressSubscribeRequested', () {
      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'calls WatchRoutineProgressUseCase once',
        build: buildBloc,
        act: (bloc) => bloc.add(RoutineProgressSubscribeRequested(routineId)),
        verify: (_) {
          verify(() => watchRoutineProgressUseCase(routineId)).called(1);
        },
      );

      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'emits [LoadData, LoadSuccess] with reference month when success',
        build: buildBloc,
        act: (bloc) => bloc.add(RoutineProgressSubscribeRequested(routineId)),
        expect: () => <RoutineProgressState>[
          const RoutineProgressLoadData(),
          RoutineProgressLoadSuccess(
            progress: mockRoutineProgress,
            displayedMonth: DateTime(2026, 11),
          ),
        ],
      );

      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'emits [LoadData, LoadFailed] when failed',
        setUp: () {
          when(() => watchRoutineProgressUseCase(routineId)).thenAnswer(
            (_) => Stream.value(AppResult.failed(AppException.test())),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(RoutineProgressSubscribeRequested(routineId)),
        expect: () => <RoutineProgressState>[
          const RoutineProgressLoadData(),
          RoutineProgressLoadFailed(exception: AppException.test()),
        ],
      );

      final multiMonthSchedule = RoutineSchedule(
        id: 's1',
        routineId: routineId,
        recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,WE,FR'],
        status: .active,
        createdAt: DateTime(2026, 9),
      );
      final multiMonthRoutine = Routine(
        id: routineId,
        name: 'Routine',
        activeSchedule: multiMonthSchedule,
      );
      final initialProgress = RoutineProgress.calculate(
        routine: multiMonthRoutine,
        schedules: [multiMonthSchedule],
        trackers: const [],
        now: DateTime(2026, 11, 25),
      );
      final updatedProgress = RoutineProgress.calculate(
        routine: multiMonthRoutine,
        schedules: [multiMonthSchedule],
        trackers: [
          Tracker(
            id: 't-new',
            routineId: routineId,
            date: DateTime(2026, 11, 25),
          ),
        ],
        now: DateTime(2026, 11, 25),
      );

      late StreamController<AppResult<RoutineProgress>> controller;

      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'preserves displayedMonth across subsequent stream emissions',
        setUp: () {
          controller = StreamController<AppResult<RoutineProgress>>();
          when(() => watchRoutineProgressUseCase(routineId))
              .thenAnswer((_) => controller.stream);
        },
        tearDown: () => controller.close(),
        build: buildBloc,
        act: (bloc) async {
          bloc.add(RoutineProgressSubscribeRequested(routineId));
          await Future<void>.delayed(Duration.zero);
          controller.add(AppResult.success(initialProgress));
          await Future<void>.delayed(Duration.zero);
          bloc.add(RoutineProgressMonthChanged(DateTime(2026, 10)));
          await Future<void>.delayed(Duration.zero);
          controller.add(AppResult.success(updatedProgress));
        },
        expect: () => <RoutineProgressState>[
          const RoutineProgressLoadData(),
          RoutineProgressLoadSuccess(
            progress: initialProgress,
            displayedMonth: DateTime(2026, 11),
          ),
          RoutineProgressLoadSuccess(
            progress: initialProgress,
            displayedMonth: DateTime(2026, 10),
          ),
          RoutineProgressLoadSuccess(
            progress: updatedProgress,
            displayedMonth: DateTime(2026, 10),
          ),
        ],
      );
    });

    group('RoutineProgressMonthChanged', () {
      final schedule = RoutineSchedule(
        id: 's1',
        routineId: routineId,
        recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO'],
        status: .active,
        createdAt: DateTime(2026, 9),
      );
      final multiMonthProgress = RoutineProgress.calculate(
        routine: Routine(
          id: routineId,
          name: 'Routine',
          activeSchedule: schedule,
        ),
        schedules: [schedule],
        trackers: const [],
        now: DateTime(2026, 11, 25),
      );

      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'updates displayedMonth when target is within [minMonth, maxMonth]',
        seed: () => RoutineProgressLoadSuccess(
          progress: multiMonthProgress,
          displayedMonth: DateTime(2026, 11),
        ),
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineProgressMonthChanged(DateTime(2026, 10, 15)),
        ),
        expect: () => <RoutineProgressState>[
          RoutineProgressLoadSuccess(
            progress: multiMonthProgress,
            displayedMonth: DateTime(2026, 10),
          ),
        ],
      );

      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'ignores target month before minMonth or after maxMonth',
        seed: () => RoutineProgressLoadSuccess(
          progress: multiMonthProgress,
          displayedMonth: DateTime(2026, 10),
        ),
        build: buildBloc,
        act: (bloc) {
          bloc
            ..add(RoutineProgressMonthChanged(DateTime(2026, 8)))
            ..add(RoutineProgressMonthChanged(DateTime(2026, 12)));
        },
        expect: () => <RoutineProgressState>[],
      );

      blocTest<RoutineProgressBloc, RoutineProgressState>(
        'does nothing when state is not RoutineProgressLoadSuccess',
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineProgressMonthChanged(DateTime(2026, 10)),
        ),
        expect: () => <RoutineProgressState>[],
      );
    });
  });
}
