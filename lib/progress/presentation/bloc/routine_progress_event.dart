part of 'routine_progress_bloc.dart';

/// Events for [RoutineProgressBloc]
sealed class RoutineProgressEvent extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// Event to subscribe to progress updates for [routineId]
final class RoutineProgressSubscribeRequested extends RoutineProgressEvent {
  /// Creates new [RoutineProgressSubscribeRequested]
  const new(this.routineId);

  /// Target routine ID
  final String routineId;

  @override
  List<Object> get props => [routineId];
}

/// Event to switch the displayed calendar month
final class RoutineProgressMonthChanged extends RoutineProgressEvent {
  /// Creates new [RoutineProgressMonthChanged]
  const new(this.month);

  /// Target month (year and month)
  final DateTime month;

  @override
  List<Object> get props => [month];
}
