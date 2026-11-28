import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/progress/domain/domain.dart';

part 'routine_progress_event.dart';
part 'routine_progress_state.dart';

/// Bloc to manage per-routine progress state and month navigation
@Injectable(env: [Environment.prod])
class RoutineProgressBloc
    extends Bloc<RoutineProgressEvent, RoutineProgressState>
    with Loggable {
  /// Creates new [RoutineProgressBloc]
  new({
    required this._watchRoutineProgressUseCase,
  }) : super(const RoutineProgressInitial()) {
    on<RoutineProgressSubscribeRequested>(
      _onSubscribeRequested,
      transformer: restartable(),
    );
    on<RoutineProgressMonthChanged>(_onMonthChanged);
  }

  final WatchRoutineProgressUseCase _watchRoutineProgressUseCase;

  Future<void> _onSubscribeRequested(
    RoutineProgressSubscribeRequested event,
    Emitter<RoutineProgressState> emit,
  ) async {
    logInfo(
      'RoutineProgressSubscribeRequested event received. Emits loading state',
    );
    emit(const RoutineProgressLoadData());

    logInfo('delegate watching progress to WatchRoutineProgressUseCase');
    await emit.forEach(
      _watchRoutineProgressUseCase(event.routineId),
      onData: (result) {
        switch (result) {
          case AppResultSuccess<RoutineProgress>(:final data):
            logInfo('new progress received. Emit loaded state');
            final minMonth = DateTime(
              data.startDate.year,
              data.startDate.month,
            );
            final maxMonth = DateTime(
              data.referenceDate.year,
              data.referenceDate.month,
            );
            var month = maxMonth;
            if (state case RoutineProgressLoadSuccess(:final displayedMonth)) {
              if (displayedMonth.isBefore(minMonth)) {
                month = minMonth;
              } else if (displayedMonth.isAfter(maxMonth)) {
                month = maxMonth;
              } else {
                month = displayedMonth;
              }
            }
            return RoutineProgressLoadSuccess(
              progress: data,
              displayedMonth: month,
            );
          case AppResultFailed<RoutineProgress>(:final exception):
            logInfo('failed progress result received. Emit failed state');
            return RoutineProgressLoadFailed(exception: exception);
        }
      },
    );
  }

  void _onMonthChanged(
    RoutineProgressMonthChanged event,
    Emitter<RoutineProgressState> emit,
  ) {
    final current = state;
    if (current is! RoutineProgressLoadSuccess) return;

    final target = DateTime(event.month.year, event.month.month);
    if (target.isBefore(current.minMonth) || target.isAfter(current.maxMonth)) {
      return;
    }

    emit(
      RoutineProgressLoadSuccess(
        progress: current.progress,
        displayedMonth: target,
      ),
    );
  }
}
