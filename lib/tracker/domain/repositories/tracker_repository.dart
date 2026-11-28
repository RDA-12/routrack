import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/tracker/domain/entities/entities.dart';
import 'package:routrack/tracker/domain/use_cases/use_cases.dart';

/// Repository to manage [Tracker] data
abstract interface class TrackerRepository extends Repository<Tracker>
    with
        SaveMixin<TrackRoutineParams, Tracker>,
        GetByIdMixin<Tracker>,
        DeleteMixin<Tracker> {
  /// Emits list of latest [Tracker] from each routine
  Stream<AppResult<List<Tracker>>> watchLatestPerRoutine();

  /// Emits all [Tracker]s for [routineId] ordered by date ascending.
  Stream<AppResult<List<Tracker>>> watchByRoutineId(String routineId);
}
