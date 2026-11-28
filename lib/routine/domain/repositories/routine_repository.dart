import 'package:equatable/equatable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/routine/domain/entities/entities.dart';

/// Params for DB to create Routine
final class CreateRoutineDBParams extends Equatable {
  /// Creates new [CreateRoutineDBParams]
  const new({required this.name, required this.recurrence});

  /// Name of the new routine
  final String name;

  /// List of RRULE for the new routine schedule
  final List<String> recurrence;

  @override
  List<Object?> get props => [name, recurrence];
}

/// Params for DB to update [Routine]
final class UpdateRoutineDBParams extends Equatable {
  /// Creates new [UpdateRoutineDBParams]
  const new({
    required this.id,
    this.name,
    this.recurrence,
  });

  /// ID of the routine to update
  final String id;

  /// Updated name of the routine, or null if unchanged
  final String? name;

  /// Updated list of RRULE for the routine schedule, or null if unchanged
  final List<String>? recurrence;

  @override
  List<Object?> get props => [id, name, recurrence];
}

/// Repository to manage [Routine] data
abstract interface class RoutineRepository extends Repository<Routine>
    with
        SaveMixin<CreateRoutineDBParams, Routine>,
        WatchMixin<Routine>,
        GetByIdMixin<Routine>,
        WatchByIdMixin<Routine>,
        UpdateMixin<UpdateRoutineDBParams, Routine> {
  /// Emits all [RoutineSchedule]s (active and inactive) for [routineId]
  /// ordered by creation time ascending.
  Stream<AppResult<List<RoutineSchedule>>> watchSchedulesByRoutineId(
    String routineId,
  );
}
