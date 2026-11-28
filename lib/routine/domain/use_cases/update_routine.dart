import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/routine/domain/entities/entities.dart';
import 'package:routrack/routine/domain/repositories/repositories.dart';
import 'package:routrack/routine/domain/use_cases/get_routine_by_id.dart';

/// Params for [UpdateRoutineUseCase]
final class UpdateRoutineParams extends Equatable {
  /// Creates new [UpdateRoutineParams]
  const new({
    required this.id,
    required this.name,
    required this.days,
  });

  /// ID of the routine to update
  final String id;

  /// Updated name for the routine
  final String name;

  /// Updated set of days the routine occurs
  final Set<WeekDay> days;

  @override
  List<Object?> get props => [id, name, days];
}

extension _RRULEExt on UpdateRoutineParams {
  String get rrule {
    return 'RRULE:FREQ=DAILY;BYDAY=${days.map((it) => it.rrule).join(',')}';
  }
}

/// Use case to update an existing [Routine]
@LazySingleton(env: [Environment.prod])
class UpdateRoutineUseCase
    with Loggable
    implements FutureUseCase<UpdateRoutineParams, Routine> {
  /// Creates new [UpdateRoutineUseCase]
  const new({
    required this._routineRepository,
    required this._getRoutineByIdUseCase,
  });

  final RoutineRepository _routineRepository;
  final GetRoutineByIdUseCase _getRoutineByIdUseCase;

  /// Starts updating [Routine] based on [params]
  @override
  Future<AppResult<Routine>> call(UpdateRoutineParams params) async {
    logInfo('delegating to get routine to GetRoutineByIdUseCase');
    final routineResult = await _getRoutineByIdUseCase(params.id);
    switch (routineResult) {
      case AppResultFailed<Routine>(:final exception):
        logInfo('failed to get routine');
        return AppResult.failed(exception);
      case AppResultSuccess<Routine>(data: final existing):
        final nameChanged = existing.name != params.name;
        final daysChanged = !const SetEquality<WeekDay>().equals(
          existing.weekDays,
          params.days,
        );
        if (!nameChanged && !daysChanged) {
          logInfo('routine data unchanged, returning existing routine');
          return AppResult.success(existing);
        }
        logInfo('delegate routine update to RoutineRepository');
        return await _routineRepository.update(
          UpdateRoutineDBParams(
            id: params.id,
            name: nameChanged ? params.name : null,
            recurrence: daysChanged ? [params.rrule] : null,
          ),
        );
    }
  }
}
