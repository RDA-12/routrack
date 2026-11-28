part of 'routine_progress_bloc.dart';

/// States for [RoutineProgressBloc]
sealed class RoutineProgressState extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// Initial state
final class RoutineProgressInitial extends RoutineProgressState {
  /// Creates new [RoutineProgressInitial]
  const new();
}

/// Loading progress state
final class RoutineProgressLoadData extends RoutineProgressState {
  /// Creates new [RoutineProgressLoadData]
  const new();
}

/// Progress loaded state
final class RoutineProgressLoadSuccess extends RoutineProgressState {
  /// Creates new [RoutineProgressLoadSuccess]
  const new({
    required this.progress,
    required this.displayedMonth,
  });

  /// Calculated progress data
  final RoutineProgress progress;

  /// Currently displayed month (`DateTime(year, month)`)
  final DateTime displayedMonth;

  /// Earliest navigable month (routine creation month)
  DateTime get minMonth =>
      DateTime(progress.startDate.year, progress.startDate.month);

  /// Latest navigable month (current month)
  DateTime get maxMonth =>
      DateTime(progress.referenceDate.year, progress.referenceDate.month);

  /// Whether user can navigate to an earlier month
  bool get canGoPrevious => displayedMonth.isAfter(minMonth);

  /// Whether user can navigate to a later month
  bool get canGoNext => displayedMonth.isBefore(maxMonth);

  @override
  List<Object> get props => [progress, displayedMonth];
}

/// Failed to load progress state
final class RoutineProgressLoadFailed extends RoutineProgressState {
  /// Creates new [RoutineProgressLoadFailed]
  const new({required this.exception});

  /// Failure reason
  final AppException exception;

  @override
  List<Object> get props => [exception];
}
