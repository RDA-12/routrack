import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/routine/routine.dart';

import '../../../common/di_mock.dart';
import '../../domain/entities/routine_mocks.dart';

void main() {
  final params = CreateRoutineParams(
    name: mockRoutine.name,
    days: const {.mon, .thu},
  );
  final updateParams = UpdateRoutineParams(
    id: mockRoutine.id,
    name: 'updated-name',
    days: const {.wed, .fri},
  );
  final updatedRoutine = Routine(
    id: mockRoutine.id,
    name: updateParams.name,
    activeSchedule: RoutineSchedule(
      id: 'new-schedule-id',
      routineId: mockRoutine.id,
      recurrence: const ['RRULE:FREQ=DAILY;BYDAY=WE,FR'],
      status: .active,
      createdAt: mockScheduleCreatedAt,
    ),
  );
  late CreateRoutineUseCase createRoutineUseCase;
  late UpdateRoutineUseCase updateRoutineUseCase;

  setUpAll(() {
    initializeMockDependencies();
    registerFallbackValue(params);
    registerFallbackValue(updateParams);
  });

  setUp(() {
    createRoutineUseCase = di<CreateRoutineUseCase>();
    updateRoutineUseCase = di<UpdateRoutineUseCase>();
    when(() => createRoutineUseCase(any()))
        .thenAnswer((_) async => AppResult.success(mockRoutine));
    when(() => updateRoutineUseCase(any()))
        .thenAnswer((_) async => AppResult.success(updatedRoutine));
  });

  tearDown(() {
    reset(createRoutineUseCase);
    reset(updateRoutineUseCase);
  });

  RoutineMutationBloc buildBloc() {
    return RoutineMutationBloc(
      createRoutineUseCase: createRoutineUseCase,
      updateRoutineUseCase: updateRoutineUseCase,
    );
  }

  group('RoutineMutationBloc', () {
    test('has correct initial state', () {
      final bloc = buildBloc();

      expect(bloc.state, const RoutineMutationState());
    });

    group('RoutineMutationCreationRequested', () {
      blocTest<RoutineMutationBloc, RoutineMutationState>(
        'calls CreateRoutineUseCase once with correct params',
        build: buildBloc,
        act: (bloc) =>
            bloc.add(RoutineMutationCreationRequested(params: params)),
        verify: (_) {
          verify(() => createRoutineUseCase(params)).called(1);
        },
      );

      blocTest<RoutineMutationBloc, RoutineMutationState>(
        'emits [isCreating: true, isCreating: false, created notice] '
        'when RoutineMutationCreationRequested is added and success',
        build: buildBloc,
        act: (bloc) =>
            bloc.add(RoutineMutationCreationRequested(params: params)),
        expect: () => <RoutineMutationState>[
          const RoutineMutationState(isCreating: true),
          RoutineMutationState(notice: CreatedNoticeUI(data: mockRoutine)),
        ],
      );

      blocTest<RoutineMutationBloc, RoutineMutationState>(
        'emits [isCreating: true, isCreating: false, failed notice] '
        'when RoutineMutationCreationRequested is added and failed',
        setUp: () {
          when(() => createRoutineUseCase(params))
              .thenAnswer((_) async => AppResult.failed(AppException.test()));
        },
        build: buildBloc,
        act: (bloc) =>
            bloc.add(RoutineMutationCreationRequested(params: params)),
        expect: () => <RoutineMutationState>[
          const RoutineMutationState(isCreating: true),
          RoutineMutationState(
            notice: FailedNoticeUI(
              data: Routine(
                id: 'failed',
                name: params.name,
                activeSchedule: RoutineSchedule(
                  id: 'id',
                  routineId: 'routineId',
                  recurrence: const [],
                  status: .active,
                  createdAt: DateTime.utc(0),
                ),
              ),
              operation: .create,
              exception: AppException.test(),
            ),
          ),
        ],
      );
    });

    group('RoutineMutationUpdateRequested', () {
      blocTest<RoutineMutationBloc, RoutineMutationState>(
        'calls UpdateRoutineUseCase once with correct params',
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineMutationUpdateRequested(
            routine: mockRoutine,
            params: updateParams,
          ),
        ),
        verify: (_) {
          verify(() => updateRoutineUseCase(updateParams)).called(1);
        },
      );

      blocTest<RoutineMutationBloc, RoutineMutationState>(
        'emits [isUpdating: true, isUpdating: false, updated notice] '
        'when RoutineMutationUpdateRequested is added and success',
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineMutationUpdateRequested(
            routine: mockRoutine,
            params: updateParams,
          ),
        ),
        expect: () => <RoutineMutationState>[
          const RoutineMutationState(isUpdating: true),
          RoutineMutationState(
            notice: UpdatedNoticeUI(
              before: mockRoutine,
              after: updatedRoutine,
            ),
          ),
        ],
      );

      blocTest<RoutineMutationBloc, RoutineMutationState>(
        'emits [isUpdating: true, isUpdating: false, failed notice] '
        'when RoutineMutationUpdateRequested is added and failed',
        setUp: () {
          when(() => updateRoutineUseCase(updateParams))
              .thenAnswer((_) async => AppResult.failed(AppException.test()));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineMutationUpdateRequested(
            routine: mockRoutine,
            params: updateParams,
          ),
        ),
        expect: () => <RoutineMutationState>[
          const RoutineMutationState(isUpdating: true),
          RoutineMutationState(
            notice: FailedNoticeUI(
              data: mockRoutine,
              operation: .update,
              exception: AppException.test(),
            ),
          ),
        ],
      );
    });
  });
}
