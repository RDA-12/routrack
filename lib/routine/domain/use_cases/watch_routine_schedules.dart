import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/app_result.dart';
import 'package:routrack/routine/domain/entities/entities.dart';
import 'package:routrack/routine/domain/repositories/repositories.dart';

/// Use case to watch all [RoutineSchedule]s for a single [Routine]
@LazySingleton(env: [Environment.prod])
class WatchRoutineSchedulesUseCase
    with Loggable
    implements StreamUseCase<String, List<RoutineSchedule>> {
  /// Creates new [WatchRoutineSchedulesUseCase]
  const new({required this._routineRepository});

  final RoutineRepository _routineRepository;

  @override
  Stream<AppResult<List<RoutineSchedule>>> call(String params) {
    logInfo(
      'delegating watching schedules for Routine to RoutineRepository',
    );
    return _routineRepository.watchSchedulesByRoutineId(params);
  }
}
