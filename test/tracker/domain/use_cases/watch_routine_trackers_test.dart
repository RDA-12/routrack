import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/tracker/tracker.dart';

import '../../../common/di_mock.dart';
import '../entities/tracker_mock.dart';

void main() {
  const id = 'routine-id';
  late TrackerRepository trackerRepository;
  late WatchRoutineTrackersUseCase watchRoutineTrackersUseCase;

  setUpAll(initializeMockDependencies);

  setUp(() {
    trackerRepository = di<TrackerRepository>();
    when(
      () => trackerRepository.watchByRoutineId(id),
    ).thenAnswer((_) => Stream.value(AppResult.success([mockTracker])));

    watchRoutineTrackersUseCase = WatchRoutineTrackersUseCase(
      trackerRepository: trackerRepository,
    );
  });

  tearDown(() {
    reset(trackerRepository);
  });

  group('WatchRoutineTrackersUseCase', () {
    test('calls TrackerRepository.watchByRoutineId once', () async {
      final stream = watchRoutineTrackersUseCase(id);
      await stream.first;

      verify(() => trackerRepository.watchByRoutineId(id)).called(1);
    });

    test('emits stream of success '
        'when TrackerRepository.watchByRoutineId emits success', () {
      final stream = watchRoutineTrackersUseCase(id);

      expect(
        stream,
        emitsInOrder([
          AppResult.success([mockTracker]),
        ]),
      );
    });

    test('emits stream of failed '
        'when TrackerRepository.watchByRoutineId emits failed', () {
      when(
        () => trackerRepository.watchByRoutineId(id),
      ).thenAnswer((_) => Stream.value(AppResult.failed(AppException.test())));
      final stream = watchRoutineTrackersUseCase(id);

      expect(
        stream,
        emitsInOrder([
          AppResult<List<Tracker>>.failed(AppException.test()),
        ]),
      );
    });
  });
}
