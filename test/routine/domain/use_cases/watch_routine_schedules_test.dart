import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/routine/routine.dart';

import '../../../common/di_mock.dart';
import '../entities/routine_mocks.dart';

void main() {
  const id = 'routine-id';
  late RoutineRepository routineRepository;
  late WatchRoutineSchedulesUseCase watchRoutineSchedulesUseCase;

  setUpAll(initializeMockDependencies);

  setUp(() {
    routineRepository = di<RoutineRepository>();
    when(
      () => routineRepository.watchSchedulesByRoutineId(id),
    ).thenAnswer((_) => Stream.value(AppResult.success([mockSchedule])));

    watchRoutineSchedulesUseCase = WatchRoutineSchedulesUseCase(
      routineRepository: routineRepository,
    );
  });

  tearDown(() {
    reset(routineRepository);
  });

  group('WatchRoutineSchedulesUseCase', () {
    test('calls RoutineRepository.watchSchedulesByRoutineId once', () async {
      final stream = watchRoutineSchedulesUseCase(id);
      await stream.first;

      verify(() => routineRepository.watchSchedulesByRoutineId(id)).called(1);
    });

    test('emits stream of success '
        'when RoutineRepository.watchSchedulesByRoutineId emits success', () {
      final stream = watchRoutineSchedulesUseCase(id);

      expect(
        stream,
        emitsInOrder([
          AppResult.success([mockSchedule]),
        ]),
      );
    });

    test('emits stream of failed '
        'when RoutineRepository.watchSchedulesByRoutineId emits failed', () {
      when(
        () => routineRepository.watchSchedulesByRoutineId(id),
      ).thenAnswer((_) => Stream.value(AppResult.failed(AppException.test())));
      final stream = watchRoutineSchedulesUseCase(id);

      expect(
        stream,
        emitsInOrder([
          AppResult<List<RoutineSchedule>>.failed(AppException.test()),
        ]),
      );
    });
  });
}
