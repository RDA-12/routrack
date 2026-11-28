import 'package:injectable/injectable.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/progress/progress.dart';

@LazySingleton(env: [Environment.test], as: RoutineProgressBloc)
class MockRoutineProgressBloc extends Mock implements RoutineProgressBloc;
