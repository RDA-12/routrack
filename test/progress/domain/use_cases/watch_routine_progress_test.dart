import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/routine.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../common/di_mock.dart';
import '../entities/routine_progress_mocks.dart';

void main() {
  final routine = mockRoutineProgress.routine;
  final schedules = mockRoutineProgress.schedules;
  final trackers = mockRoutineProgress.trackers;
  final now = mockProgressReferenceDate;

  late WatchRoutineByIdUseCase watchRoutineByIdUseCase;
  late WatchRoutineSchedulesUseCase watchRoutineSchedulesUseCase;
  late WatchRoutineTrackersUseCase watchRoutineTrackersUseCase;
  late AppClock clock;
  late WatchRoutineProgressUseCase useCase;

  setUpAll(initializeMockDependencies);

  setUp(() {
    watchRoutineByIdUseCase = di<WatchRoutineByIdUseCase>();
    watchRoutineSchedulesUseCase = di<WatchRoutineSchedulesUseCase>();
    watchRoutineTrackersUseCase = di<WatchRoutineTrackersUseCase>();
    clock = di<AppClock>();

    when(() => clock.getCurrentDateTime()).thenReturn(now);
    when(() => watchRoutineByIdUseCase(routine.id)).thenAnswer(
      (_) => Stream.value(AppResult.success(routine)),
    );
    when(() => watchRoutineSchedulesUseCase(routine.id)).thenAnswer(
      (_) => Stream.value(AppResult.success(schedules)),
    );
    when(() => watchRoutineTrackersUseCase(routine.id)).thenAnswer(
      (_) => Stream.value(AppResult.success(trackers)),
    );

    useCase = WatchRoutineProgressUseCase(
      watchRoutineByIdUseCase: watchRoutineByIdUseCase,
      watchRoutineSchedulesUseCase: watchRoutineSchedulesUseCase,
      watchRoutineTrackersUseCase: watchRoutineTrackersUseCase,
      clock: clock,
    );
  });

  tearDown(() {
    reset(watchRoutineByIdUseCase);
    reset(watchRoutineSchedulesUseCase);
    reset(watchRoutineTrackersUseCase);
    reset(clock);
  });

  group('WatchRoutineProgressUseCase', () {
    test('calls all three dependency use cases once', () async {
      await useCase(routine.id).first;

      verify(() => watchRoutineByIdUseCase(routine.id)).called(1);
      verify(() => watchRoutineSchedulesUseCase(routine.id)).called(1);
      verify(() => watchRoutineTrackersUseCase(routine.id)).called(1);
    });

    test('combines streams into RoutineProgress using AppClock', () {
      final stream = useCase(routine.id);

      expect(
        stream,
        emitsInOrder([
          AppResult.success(mockRoutineProgress),
        ]),
      );
    });

    test('propagates failure when WatchRoutineByIdUseCase fails', () {
      final notFound = NotFoundException(entity: .routine, id: routine.id);
      when(() => watchRoutineByIdUseCase(routine.id)).thenAnswer(
        (_) => Stream.value(AppResult.failed(notFound)),
      );

      final stream = useCase(routine.id);

      expect(
        stream,
        emitsInOrder([
          AppResult<RoutineProgress>.failed(notFound),
        ]),
      );
    });

    test('propagates failure when WatchRoutineSchedulesUseCase fails', () {
      when(() => watchRoutineSchedulesUseCase(routine.id)).thenAnswer(
        (_) => Stream.value(AppResult.failed(AppException.test())),
      );

      final stream = useCase(routine.id);

      expect(
        stream,
        emitsInOrder([
          AppResult<RoutineProgress>.failed(AppException.test()),
        ]),
      );
    });

    test('propagates failure when WatchRoutineTrackersUseCase fails', () {
      when(() => watchRoutineTrackersUseCase(routine.id)).thenAnswer(
        (_) => Stream.value(AppResult.failed(AppException.test())),
      );

      final stream = useCase(routine.id);

      expect(
        stream,
        emitsInOrder([
          AppResult<RoutineProgress>.failed(AppException.test()),
        ]),
      );
    });
  });
}
