import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../common/di_mock.dart';
import '../../../helper.dart';
import '../../../routine/domain/entities/routine_mocks.dart';

void main() {
  final today = DateTime.utc(2026, 11, 10, 12);
  final todayTracker = Tracker(
    id: 'tracker-id',
    routineId: mockRoutine.id,
    date: DateTime.utc(2026, 11, 10, 8),
  );
  late TrackerRepository trackerRepository;
  late AppClock clock;
  late UntrackRoutineUseCase untrackRoutineUseCase;

  setUpAll(initializeMockDependencies);

  setUp(() {
    trackerRepository = di<TrackerRepository>();
    when(() => trackerRepository.getById(any()))
        .thenAnswer((_) async => AppResult.success(todayTracker));
    when(() => trackerRepository.delete(any()))
        .thenAnswer((_) async => AppResult.success(todayTracker));

    clock = di<AppClock>();
    when(clock.getCurrentDateTime).thenReturn(today);

    untrackRoutineUseCase = UntrackRoutineUseCase(
      trackerRepository: trackerRepository,
      clock: clock,
    );
  });

  tearDown(() {
    reset(trackerRepository);
    reset(clock);
  });

  group('UntrackRoutineUseCase', () {
    test('calls TrackerRepository.getById once', () async {
      await untrackRoutineUseCase(todayTracker.id);

      verify(() => trackerRepository.getById(todayTracker.id)).called(1);
    });

    test('calls TrackerRepository.delete once when tracker is today', () async {
      await untrackRoutineUseCase(todayTracker.id);

      verify(() => trackerRepository.delete(todayTracker.id)).called(1);
    });

    test('returns success with deleted Tracker when all ops success', () async {
      final result = await untrackRoutineUseCase(todayTracker.id);

      expect(result, AppResult.success(todayTracker));
    });

    test('returns failed with correct exception '
        'when TrackerRepository.getById failed', () async {
      when(() => trackerRepository.getById(any()))
          .thenAnswer((_) async => AppResult.failed(AppException.test()));

      final result = await untrackRoutineUseCase(todayTracker.id);

      result.expectFailedWith(AppException.test());
      verifyNever(() => trackerRepository.delete(any()));
    });

    test('returns failed with InvalidRequestException '
        'when tracker date is not today', () async {
      final yesterdayTracker = Tracker(
        id: 'tracker-id',
        routineId: mockRoutine.id,
        date: today.subtract(const Duration(days: 1)),
      );
      when(() => trackerRepository.getById(any()))
          .thenAnswer((_) async => AppResult.success(yesterdayTracker));

      final result = await untrackRoutineUseCase(yesterdayTracker.id);

      result.expectFailedWithType<InvalidRequestException>();
      verifyNever(() => trackerRepository.delete(any()));
    });

    test('returns failed with correct exception '
        'when TrackerRepository.delete failed', () async {
      when(() => trackerRepository.delete(any()))
          .thenAnswer((_) async => AppResult.failed(AppException.test()));

      final result = await untrackRoutineUseCase(todayTracker.id);

      result.expectFailedWith(AppException.test());
    });
  });
}
