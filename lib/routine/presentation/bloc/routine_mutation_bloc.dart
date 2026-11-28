import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/app_result.dart';
import 'package:routrack/routine/domain/domain.dart';

part 'routine_mutation_event.dart';
part 'routine_mutation_state.dart';

/// Bloc to mutate Routine data
@Injectable(env: [Environment.prod])
class RoutineMutationBloc
    extends Bloc<RoutineMutationEvent, RoutineMutationState>
    with Loggable {
  /// Creates new [RoutineMutationBloc]
  new({
    required this._createRoutineUseCase,
    required this._updateRoutineUseCase,
  }) : super(const RoutineMutationState()) {
    on<RoutineMutationCreationRequested>(_onRoutineMutationCreationRequested);
    on<RoutineMutationUpdateRequested>(
      _onRoutineMutationUpdateRequested,
      transformer: sequential(),
    );
  }

  final CreateRoutineUseCase _createRoutineUseCase;
  final UpdateRoutineUseCase _updateRoutineUseCase;

  Future<void> _onRoutineMutationCreationRequested(
    RoutineMutationCreationRequested event,
    Emitter<RoutineMutationState> emit,
  ) async {
    logInfo(
      'RoutineMutationCreationRequested event received. Emits loading state',
    );
    emit(const RoutineMutationState(isCreating: true));

    logInfo('delegating routine creation to CreateRoutineUseCase');
    final result = await _createRoutineUseCase(event.params);
    switch (result) {
      case AppResultSuccess<Routine>(:final data):
        logInfo('routine created. Emits Created notice');
        emit(
          RoutineMutationState(
            notice: CreatedNoticeUI(data: data),
          ),
        );
      case AppResultFailed<Routine>(:final exception):
        logInfo('routine creation failed. Emits Failed notice');
        emit(
          RoutineMutationState(
            notice: FailedNoticeUI(
              data: Routine(
                id: 'failed',
                name: event.params.name,
                activeSchedule: RoutineSchedule(
                  id: 'id',
                  routineId: 'routineId',
                  recurrence: const [],
                  status: .active,
                  createdAt: DateTime.utc(0),
                ),
              ),
              operation: .create,
              exception: exception,
            ),
          ),
        );
    }
  }

  Future<void> _onRoutineMutationUpdateRequested(
    RoutineMutationUpdateRequested event,
    Emitter<RoutineMutationState> emit,
  ) async {
    logInfo(
      'RoutineMutationUpdateRequested event received. Emits loading state',
    );
    emit(const RoutineMutationState(isUpdating: true));

    logInfo('delegating routine update to UpdateRoutineUseCase');
    final result = await _updateRoutineUseCase(event.params);
    switch (result) {
      case AppResultSuccess<Routine>(:final data):
        logInfo('routine updated. Emits Updated notice');
        emit(
          RoutineMutationState(
            notice: UpdatedNoticeUI(before: event.routine, after: data),
          ),
        );
      case AppResultFailed<Routine>(:final exception):
        logInfo('routine update failed. Emits Failed notice');
        emit(
          RoutineMutationState(
            notice: FailedNoticeUI(
              data: event.routine,
              operation: .update,
              exception: exception,
            ),
          ),
        );
    }
  }
}
