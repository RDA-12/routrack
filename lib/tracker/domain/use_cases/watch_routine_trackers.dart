import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/app_result.dart';
import 'package:routrack/tracker/domain/entities/entities.dart';
import 'package:routrack/tracker/domain/repositories/repositories.dart';

/// Use case to watch all [Tracker]s for a single routine
@LazySingleton(env: [Environment.prod])
class WatchRoutineTrackersUseCase
    with Loggable
    implements StreamUseCase<String, List<Tracker>> {
  /// Creates new [WatchRoutineTrackersUseCase]
  const new({required this._trackerRepository});

  final TrackerRepository _trackerRepository;

  @override
  Stream<AppResult<List<Tracker>>> call(String params) {
    logInfo('delegating watching trackers for routine to TrackerRepository');
    return _trackerRepository.watchByRoutineId(params);
  }
}
