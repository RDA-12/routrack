import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../common/di_mock.dart';
import '../../../routine/domain/entities/routine_mocks.dart';
import '../../domain/entities/tracker_mock.dart';

void main() {
  final params = TrackRoutineParams(
    routineId: mockRoutine.id,
    date: DateTime.timestamp(),
  );
  late TrackRoutineUseCase trackRoutineUseCase;
  late UntrackRoutineUseCase untrackRoutineUseCase;

  setUpAll(() {
    registerFallbackValue(params);
    initializeMockDependencies();
  });

  setUp(() {
    trackRoutineUseCase = di<TrackRoutineUseCase>();
    when(() => trackRoutineUseCase(any()))
        .thenAnswer((_) async => AppResult.success(mockTracker));

    untrackRoutineUseCase = di<UntrackRoutineUseCase>();
    when(() => untrackRoutineUseCase(any()))
        .thenAnswer((_) async => AppResult.success(mockTracker));
  });

  tearDown(() {
    reset(trackRoutineUseCase);
    reset(untrackRoutineUseCase);
  });

  RoutineTrackerBloc buildBloc() {
    return RoutineTrackerBloc(
      trackRoutineUseCase: trackRoutineUseCase,
      untrackRoutineUseCase: untrackRoutineUseCase,
    );
  }

  group('RoutineTrackerBloc', () {
    test('has correct initial state', () {
      final bloc = buildBloc();

      expect(bloc.state, const RoutineTrackerState());
    });

    group('RoutineTrackerTrackRequested', () {
      blocTest<RoutineTrackerBloc, RoutineTrackerState>(
        'calls TrackRoutineUseCase once with correct params',
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineTrackerTrackRequested(routine: mockRoutine, date: params.date),
        ),
        verify: (_) {
          verify(() => trackRoutineUseCase(params)).called(1);
        },
      );

      blocTest<RoutineTrackerBloc, RoutineTrackerState>(
        'emits [added loadingIds, removed loadingIds with created notice ] '
        'when RoutineTrackerTrackRequested is added and success',
        seed: () => const RoutineTrackerState(loadingIds: {'uid'}),
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineTrackerTrackRequested(routine: mockRoutine, date: params.date),
        ),
        expect: () => <RoutineTrackerState>[
          RoutineTrackerState(
            loadingIds: {'uid', mockRoutine.id},
          ),
          RoutineTrackerState(
            loadingIds: const {'uid'},
            notice: CreatedNoticeUI(
              data: TrackableRoutine(
                routine: mockRoutine,
                lastTracked: mockTracker,
              ),
            ),
          ),
        ],
      );

      blocTest<RoutineTrackerBloc, RoutineTrackerState>(
        'emits [added loadingIds, removed loadingIds with failed notice ] '
        'when RoutineTrackerTrackRequested is added and failed',
        setUp: () {
          when(() => trackRoutineUseCase(params))
              .thenAnswer((_) async => AppResult.failed(AppException.test()));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineTrackerTrackRequested(routine: mockRoutine, date: params.date),
        ),
        expect: () => <RoutineTrackerState>[
          RoutineTrackerState(
            loadingIds: {mockRoutine.id},
          ),
          RoutineTrackerState(
            notice: FailedNoticeUI(
              data: TrackableRoutine(
                routine: mockRoutine,
                lastTracked: null,
              ),
              operation: .create,
              exception: AppException.test(),
            ),
          ),
        ],
      );
    });

    group('RoutineTrackerUntrackRequested', () {
      blocTest<RoutineTrackerBloc, RoutineTrackerState>(
        'calls UntrackRoutineUseCase once with correct tracker id',
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineTrackerUntrackRequested(
            routine: mockRoutine,
            tracker: mockTracker,
          ),
        ),
        verify: (_) {
          verify(() => untrackRoutineUseCase(mockTracker.id)).called(1);
        },
      );

      blocTest<RoutineTrackerBloc, RoutineTrackerState>(
        'emits [added loadingIds, removed loadingIds with deleted notice] '
        'when RoutineTrackerUntrackRequested is added and success',
        seed: () => const RoutineTrackerState(loadingIds: {'uid'}),
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineTrackerUntrackRequested(
            routine: mockRoutine,
            tracker: mockTracker,
          ),
        ),
        expect: () => <RoutineTrackerState>[
          RoutineTrackerState(
            loadingIds: {'uid', mockRoutine.id},
          ),
          RoutineTrackerState(
            loadingIds: const {'uid'},
            notice: DeletedNoticeUI(
              data: TrackableRoutine(
                routine: mockRoutine,
                lastTracked: mockTracker,
              ),
            ),
          ),
        ],
      );

      blocTest<RoutineTrackerBloc, RoutineTrackerState>(
        'emits [added loadingIds, removed loadingIds with failed notice] '
        'when RoutineTrackerUntrackRequested is added and failed',
        setUp: () {
          when(() => untrackRoutineUseCase(mockTracker.id))
              .thenAnswer((_) async => AppResult.failed(AppException.test()));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(
          RoutineTrackerUntrackRequested(
            routine: mockRoutine,
            tracker: mockTracker,
          ),
        ),
        expect: () => <RoutineTrackerState>[
          RoutineTrackerState(
            loadingIds: {mockRoutine.id},
          ),
          RoutineTrackerState(
            notice: FailedNoticeUI(
              data: TrackableRoutine(
                routine: mockRoutine,
                lastTracked: mockTracker,
              ),
              operation: .delete,
              exception: AppException.test(),
            ),
          ),
        ],
      );
    });
  });
}
