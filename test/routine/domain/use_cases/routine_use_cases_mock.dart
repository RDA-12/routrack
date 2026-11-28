import 'package:injectable/injectable.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/routine/routine.dart';

@LazySingleton(env: [Environment.test], as: CreateRoutineUseCase)
class MockCreateRoutineUseCase extends Mock implements CreateRoutineUseCase;

@LazySingleton(env: [Environment.test], as: WatchRoutines)
class MockWatchRoutines extends Mock implements WatchRoutines;

@LazySingleton(env: [Environment.test], as: GetRoutineByIdUseCase)
class MockGetRoutineByIdUseCase extends Mock implements GetRoutineByIdUseCase;

@LazySingleton(env: [Environment.test], as: WatchRoutineByIdUseCase)
class MockWatchRoutineByIdUseCase extends Mock
    implements WatchRoutineByIdUseCase;

@LazySingleton(env: [Environment.test], as: UpdateRoutineUseCase)
class MockUpdateRoutineUseCase extends Mock implements UpdateRoutineUseCase;

@LazySingleton(env: [Environment.test], as: WatchRoutineSchedulesUseCase)
class MockWatchRoutineSchedulesUseCase extends Mock
    implements WatchRoutineSchedulesUseCase;
