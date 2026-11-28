import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/tracker/domain/entities/entities.dart';
import 'package:routrack/tracker/domain/repositories/repositories.dart';

/// Use case to untrack a routine's tracker from today
@LazySingleton(env: [Environment.prod])
class UntrackRoutineUseCase
    with Loggable
    implements FutureUseCase<String, Tracker> {
  /// Creates new [UntrackRoutineUseCase]
  const new({
    required this._trackerRepository,
    required this._clock,
  });

  final TrackerRepository _trackerRepository;
  final AppClock _clock;

  /// Starts deleting the tracker with ID [params] if it was logged today
  @override
  Future<AppResult<Tracker>> call(String params) async {
    logInfo('delegating get tracker by id to TrackerRepository');
    final trackerResult = await _trackerRepository.getById(params);
    switch (trackerResult) {
      case AppResultFailed<Tracker>(:final exception):
        logInfo('failed to get tracker');
        return AppResult.failed(exception);
      case AppResultSuccess<Tracker>(:final data):
        if (!data.isSameDayAs(_clock.getCurrentDateTime())) {
          logInfo('tracker is not from today');
          return AppResult.failed(
            InvalidRequestException(
              message: 'Tracker ${data.id} is not from today',
            ),
          );
        }
    }
    logInfo('delegating delete Tracker to TrackerRepository');
    return await _trackerRepository.delete(params);
  }
}
