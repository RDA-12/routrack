import 'package:injectable/injectable.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/progress/domain/entities/entities.dart';
import 'package:routrack/routine/domain/domain.dart';
import 'package:routrack/tracker/tracker.dart';
import 'package:rxdart/rxdart.dart';

/// Use case to watch calculated [RoutineProgress] for a routine ID
@LazySingleton(env: [Environment.prod])
class WatchRoutineProgressUseCase
    with Loggable
    implements StreamUseCase<String, RoutineProgress> {
  /// Creates new [WatchRoutineProgressUseCase]
  const new({
    required this._watchRoutineByIdUseCase,
    required this._watchRoutineSchedulesUseCase,
    required this._watchRoutineTrackersUseCase,
    required this._clock,
  });

  final WatchRoutineByIdUseCase _watchRoutineByIdUseCase;
  final WatchRoutineSchedulesUseCase _watchRoutineSchedulesUseCase;
  final WatchRoutineTrackersUseCase _watchRoutineTrackersUseCase;
  final AppClock _clock;

  @override
  Stream<AppResult<RoutineProgress>> call(String params) {
    logInfo('combining routine, schedules, and trackers streams for progress');
    return CombineLatestStream.combine3(
      _watchRoutineByIdUseCase(params),
      _watchRoutineSchedulesUseCase(params),
      _watchRoutineTrackersUseCase(params),
      (routineResult, schedulesResult, trackersResult) {
        final Routine routine;
        switch (routineResult) {
          case AppResultSuccess<Routine>(:final data):
            routine = data;
          case AppResultFailed<Routine>(:final exception):
            return AppResult<RoutineProgress>.failed(exception);
        }

        final List<RoutineSchedule> schedules;
        switch (schedulesResult) {
          case AppResultSuccess<List<RoutineSchedule>>(:final data):
            schedules = data;
          case AppResultFailed<List<RoutineSchedule>>(:final exception):
            return AppResult<RoutineProgress>.failed(exception);
        }

        final List<Tracker> trackers;
        switch (trackersResult) {
          case AppResultSuccess<List<Tracker>>(:final data):
            trackers = data;
          case AppResultFailed<List<Tracker>>(:final exception):
            return AppResult<RoutineProgress>.failed(exception);
        }

        return AppResult.success(
          RoutineProgress.calculate(
            routine: routine,
            schedules: schedules,
            trackers: trackers,
            now: _clock.getCurrentDateTime(),
          ),
        );
      },
    );
  }
}
