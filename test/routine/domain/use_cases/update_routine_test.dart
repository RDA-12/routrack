import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/routine/routine.dart';

import '../../../common/di_mock.dart';
import '../../../helper.dart';
import '../entities/routine_mocks.dart';

void main() {
  final params = UpdateRoutineParams(
    id: mockRoutine.id,
    name: 'updated-name',
    days: const {.wed, .fri},
  );
  final dbParams = UpdateRoutineDBParams(
    id: mockRoutine.id,
    name: params.name,
    recurrence: const ['RRULE:FREQ=DAILY;BYDAY=WE,FR'],
  );
  final updatedRoutine = Routine(
    id: mockRoutine.id,
    name: params.name,
    activeSchedule: RoutineSchedule(
      id: 'new-schedule-id',
      routineId: mockRoutine.id,
      recurrence: const ['RRULE:FREQ=DAILY;BYDAY=WE,FR'],
      status: .active,
      createdAt: mockScheduleCreatedAt,
    ),
  );

  late RoutineRepository mockRoutineRepository;
  late GetRoutineByIdUseCase mockGetRoutineByIdUseCase;
  late UpdateRoutineUseCase updateRoutineUseCase;

  setUpAll(() {
    registerFallbackValue(params);
    registerFallbackValue(dbParams);
    initializeMockDependencies();
  });

  setUp(() {
    mockRoutineRepository = di<RoutineRepository>();
    mockGetRoutineByIdUseCase = di<GetRoutineByIdUseCase>();

    when(() => mockGetRoutineByIdUseCase(any()))
        .thenAnswer((_) async => AppResult.success(mockRoutine));
    when(() => mockRoutineRepository.update(any()))
        .thenAnswer((_) async => AppResult.success(updatedRoutine));

    updateRoutineUseCase = UpdateRoutineUseCase(
      routineRepository: mockRoutineRepository,
      getRoutineByIdUseCase: mockGetRoutineByIdUseCase,
    );
  });

  tearDown(() {
    reset(mockRoutineRepository);
    reset(mockGetRoutineByIdUseCase);
  });

  group('UpdateRoutineUseCase', () {
    test('calls GetRoutineByIdUseCase once with correct id', () async {
      await updateRoutineUseCase(params);

      verify(() => mockGetRoutineByIdUseCase(params.id)).called(1);
    });

    test('returns failed and does not call RoutineRepository '
        'when GetRoutineByIdUseCase failed', () async {
      when(() => mockGetRoutineByIdUseCase(params.id))
          .thenAnswer((_) async => AppResult.failed(AppException.test()));

      final result = await updateRoutineUseCase(params);

      result.expectFailedWith(AppException.test());
      verifyZeroInteractions(mockRoutineRepository);
    });

    test('returns existing routine and does not call RoutineRepository '
        'when neither name nor days changed', () async {
      final unchangedParams = UpdateRoutineParams(
        id: mockRoutine.id,
        name: mockRoutine.name,
        days: const {.tue, .mon},
      );

      final result = await updateRoutineUseCase(unchangedParams);

      expect(result, AppResult.success(mockRoutine));
      verifyZeroInteractions(mockRoutineRepository);
    });

    test('calls RoutineRepository.update with name only '
        'when only name changed', () async {
      final nameOnlyParams = UpdateRoutineParams(
        id: mockRoutine.id,
        name: 'updated-name',
        days: mockRoutine.weekDays,
      );
      final expectedDbParams = UpdateRoutineDBParams(
        id: mockRoutine.id,
        name: 'updated-name',
      );

      await updateRoutineUseCase(nameOnlyParams);

      verify(() => mockRoutineRepository.update(expectedDbParams)).called(1);
    });

    test('calls RoutineRepository.update with recurrence only '
        'when only days changed', () async {
      final daysOnlyParams = UpdateRoutineParams(
        id: mockRoutine.id,
        name: mockRoutine.name,
        days: const {.wed, .fri},
      );
      final expectedDbParams = UpdateRoutineDBParams(
        id: mockRoutine.id,
        recurrence: const ['RRULE:FREQ=DAILY;BYDAY=WE,FR'],
      );

      await updateRoutineUseCase(daysOnlyParams);

      verify(() => mockRoutineRepository.update(expectedDbParams)).called(1);
    });

    test('calls RoutineRepository.update with both name and recurrence '
        'when both changed', () async {
      await updateRoutineUseCase(params);

      verify(() => mockRoutineRepository.update(dbParams)).called(1);
    });

    test('returns success with updated routine '
        'when RoutineRepository.update success', () async {
      final result = await updateRoutineUseCase(params);

      expect(result, AppResult.success(updatedRoutine));
    });

    test('returns failed with correct exception '
        'when RoutineRepository.update failed', () async {
      when(() => mockRoutineRepository.update(dbParams))
          .thenAnswer((_) async => AppResult.failed(AppException.test()));

      final result = await updateRoutineUseCase(params);

      result.expectFailedWith(AppException.test());
    });
  });
}
