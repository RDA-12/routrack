// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:clock/clock.dart' as _i454;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:routrack/common/app_clock.dart' as _i81;
import 'package:routrack/common/common.dart' as _i336;
import 'package:routrack/common/database/app_database.dart' as _i430;
import 'package:routrack/common/external_module.dart' as _i735;
import 'package:routrack/common/uid_generator.dart' as _i181;
import 'package:routrack/home/presentation/bloc/home_bloc.dart' as _i797;
import 'package:routrack/progress/domain/domain.dart' as _i468;
import 'package:routrack/progress/domain/use_cases/watch_routine_progress.dart'
    as _i1039;
import 'package:routrack/progress/presentation/bloc/routine_progress_bloc.dart'
    as _i645;
import 'package:routrack/routine/data/repositories/drift_routine_repository.dart'
    as _i85;
import 'package:routrack/routine/domain/domain.dart' as _i547;
import 'package:routrack/routine/domain/repositories/repositories.dart'
    as _i541;
import 'package:routrack/routine/domain/use_cases/create_routine.dart' as _i844;
import 'package:routrack/routine/domain/use_cases/get_routine_by_id.dart'
    as _i961;
import 'package:routrack/routine/domain/use_cases/update_routine.dart' as _i32;
import 'package:routrack/routine/domain/use_cases/watch_routine_by_id.dart'
    as _i876;
import 'package:routrack/routine/domain/use_cases/watch_routine_schedules.dart'
    as _i1033;
import 'package:routrack/routine/domain/use_cases/watch_routines.dart'
    as _i1065;
import 'package:routrack/routine/presentation/bloc/routine_mutation_bloc.dart'
    as _i142;
import 'package:routrack/routine/presentation/bloc/routines_bloc.dart' as _i215;
import 'package:routrack/routine/presentation/bloc/single_routine_bloc.dart'
    as _i862;
import 'package:routrack/routine/routine.dart' as _i617;
import 'package:routrack/tracker/data/repositories/drift_tracker_repository.dart'
    as _i825;
import 'package:routrack/tracker/domain/domain.dart' as _i396;
import 'package:routrack/tracker/domain/repositories/repositories.dart'
    as _i227;
import 'package:routrack/tracker/domain/use_cases/track_routine.dart' as _i221;
import 'package:routrack/tracker/domain/use_cases/untrack_routine.dart' as _i82;
import 'package:routrack/tracker/domain/use_cases/watch_latest_routine_tracker.dart'
    as _i35;
import 'package:routrack/tracker/domain/use_cases/watch_routine_trackers.dart'
    as _i805;
import 'package:routrack/tracker/presentation/bloc/routine_tracker_bloc.dart'
    as _i1068;
import 'package:routrack/tracker/tracker.dart' as _i614;
import 'package:uuid/uuid.dart' as _i706;

const String _prod = 'prod';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final externalModule = _$ExternalModule();
    gh.lazySingleton<_i430.AppDatabase>(
      () => _i430.AppDatabase(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i706.Uuid>(
      () => externalModule.uuid,
      registerFor: {_prod},
    );
    gh.lazySingleton<_i454.Clock>(
      () => externalModule.appClock,
      registerFor: {_prod},
    );
    gh.lazySingleton<_i81.AppClock>(
      () => _i81.AppClock(gh<_i454.Clock>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i181.UidGenerator>(
      () => _i181.UidGenerator(gh<_i706.Uuid>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i547.RoutineRepository>(
      () => _i85.DriftRoutineRepository(
        db: gh<_i336.AppDatabase>(),
        uidGenerator: gh<_i336.UidGenerator>(),
        clock: gh<_i336.AppClock>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i396.TrackerRepository>(
      () => _i825.DriftTrackerRepository(
        db: gh<_i336.AppDatabase>(),
        uidGenerator: gh<_i336.UidGenerator>(),
        clock: gh<_i336.AppClock>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i82.UntrackRoutineUseCase>(
      () => _i82.UntrackRoutineUseCase(
        trackerRepository: gh<_i227.TrackerRepository>(),
        clock: gh<_i336.AppClock>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i35.WatchLatestRoutineTrackerUseCase>(
      () => _i35.WatchLatestRoutineTrackerUseCase(
        trackerRepository: gh<_i227.TrackerRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i805.WatchRoutineTrackersUseCase>(
      () => _i805.WatchRoutineTrackersUseCase(
        trackerRepository: gh<_i227.TrackerRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i844.CreateRoutineUseCase>(
      () => _i844.CreateRoutineUseCase(
        routineRepository: gh<_i541.RoutineRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i961.GetRoutineByIdUseCase>(
      () => _i961.GetRoutineByIdUseCase(
        routineRepository: gh<_i541.RoutineRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i876.WatchRoutineByIdUseCase>(
      () => _i876.WatchRoutineByIdUseCase(
        routineRepository: gh<_i541.RoutineRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i1033.WatchRoutineSchedulesUseCase>(
      () => _i1033.WatchRoutineSchedulesUseCase(
        routineRepository: gh<_i541.RoutineRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i1065.WatchRoutines>(
      () => _i1065.WatchRoutines(
        routineRepository: gh<_i547.RoutineRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i221.TrackRoutineUseCase>(
      () => _i221.TrackRoutineUseCase(
        trackerRepository: gh<_i227.TrackerRepository>(),
        getRoutineByIdUseCase: gh<_i617.GetRoutineByIdUseCase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i1068.RoutineTrackerBloc>(
      () => _i1068.RoutineTrackerBloc(
        trackRoutineUseCase: gh<_i396.TrackRoutineUseCase>(),
        untrackRoutineUseCase: gh<_i396.UntrackRoutineUseCase>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i32.UpdateRoutineUseCase>(
      () => _i32.UpdateRoutineUseCase(
        routineRepository: gh<_i541.RoutineRepository>(),
        getRoutineByIdUseCase: gh<_i961.GetRoutineByIdUseCase>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i1039.WatchRoutineProgressUseCase>(
      () => _i1039.WatchRoutineProgressUseCase(
        watchRoutineByIdUseCase: gh<_i547.WatchRoutineByIdUseCase>(),
        watchRoutineSchedulesUseCase: gh<_i547.WatchRoutineSchedulesUseCase>(),
        watchRoutineTrackersUseCase: gh<_i614.WatchRoutineTrackersUseCase>(),
        clock: gh<_i336.AppClock>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i862.SingleRoutineBloc>(
      () => _i862.SingleRoutineBloc(
        watchRoutineByIdUseCase: gh<_i617.WatchRoutineByIdUseCase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i215.RoutinesBloc>(
      () => _i215.RoutinesBloc(watchRoutines: gh<_i547.WatchRoutines>()),
      registerFor: {_prod},
    );
    gh.factory<_i645.RoutineProgressBloc>(
      () => _i645.RoutineProgressBloc(
        watchRoutineProgressUseCase: gh<_i468.WatchRoutineProgressUseCase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i797.HomeBloc>(
      () => _i797.HomeBloc(
        watchRoutines: gh<_i617.WatchRoutines>(),
        watchLatestRoutineTrackerUseCase:
            gh<_i614.WatchLatestRoutineTrackerUseCase>(),
        clock: gh<_i336.AppClock>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i142.RoutineMutationBloc>(
      () => _i142.RoutineMutationBloc(
        createRoutineUseCase: gh<_i547.CreateRoutineUseCase>(),
        updateRoutineUseCase: gh<_i547.UpdateRoutineUseCase>(),
      ),
      registerFor: {_prod},
    );
    return this;
  }
}

class _$ExternalModule extends _i735.ExternalModule {}
