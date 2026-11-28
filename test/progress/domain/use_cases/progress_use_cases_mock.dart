import 'package:injectable/injectable.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/progress/progress.dart';

@LazySingleton(env: [Environment.test], as: WatchRoutineProgressUseCase)
class MockWatchRoutineProgressUseCase extends Mock
    implements WatchRoutineProgressUseCase;
