import 'package:drift/drift.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/routine/domain/domain.dart';

/// Mapper to map [CreateRoutineParams] to data specific object
extension CreateRoutineMapper on CreateRoutineDBParams {
  /// Returns database object of this for routine table
  RoutineTableCompanion toRoutineDatabase({
    required String id,
    required DateTime createdAt,
  }) => RoutineTableCompanion.insert(
    id: id,
    name: name,
    createdAt: createdAt,
    updatedAt: createdAt,
  );

  /// Returns database object of this for schedule table
  ScheduleTableCompanion toScheduleDatabase({
    required String id,
    required String routineId,
    required ScheduleStatus status,
    required DateTime createdAt,
  }) => ScheduleTableCompanion.insert(
    id: id,
    routineId: routineId,
    status: status,
    recurrence: recurrence,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}

/// Mapper to map [RoutineTableData] to [Routine]
extension RoutineMapper on RoutineTableData {
  /// Return [Routine] object of this
  Routine toDomain({required RoutineSchedule activeSchedule}) {
    return Routine(
      id: id,
      name: name,
      activeSchedule: activeSchedule,
    );
  }
}

/// Mapper to map [ScheduleTableData] to [RoutineSchedule]
extension ScheduleRoutineMapper on ScheduleTableData {
  /// Return [RoutineSchedule] of this
  RoutineSchedule toDomain() {
    return RoutineSchedule(
      id: id,
      routineId: routineId,
      recurrence: recurrence,
      status: status,
      createdAt: createdAt,
    );
  }
}

/// Mapper to map [UpdateRoutineDBParams] to data specific object
extension UpdateRoutineMapper on UpdateRoutineDBParams {
  /// Returns database companion for updating routine table
  RoutineTableCompanion toRoutineDatabase({required DateTime updatedAt}) =>
      RoutineTableCompanion(
        name: Value.absentIfNull(name),
        updatedAt: Value(updatedAt),
      );

  /// Returns database companion for inserting new schedule table row
  ScheduleTableCompanion toScheduleDatabase({
    required String id,
    required ScheduleStatus status,
    required DateTime createdAt,
  }) => ScheduleTableCompanion.insert(
    id: id,
    routineId: this.id,
    status: status,
    recurrence: recurrence!,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}
