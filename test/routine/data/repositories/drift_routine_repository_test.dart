import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:mocktail/mocktail.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';
import 'package:routrack/routine/routine.dart';

import '../../../common/di_mock.dart';
import '../../../helper.dart';
import '../../domain/entities/routine_mocks.dart';

void main() {
  const uid = 'uid';
  final now = DateTime.timestamp();
  final params = CreateRoutineDBParams(
    name: mockRoutine.name,
    recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,TU'],
  );
  late AppDatabase database;
  late UidGenerator uidGenerator;
  late AppClock appClock;
  late RoutineRepository repository;

  setUpAll(initializeMockDependencies);

  setUp(() {
    database = di<AppDatabase>();
    uidGenerator = di<UidGenerator>();
    when(() => uidGenerator.generateUid()).thenReturn(uid);
    appClock = di<AppClock>();
    when(() => appClock.getCurrentDateTime()).thenReturn(now);

    repository = DriftRoutineRepository(
      db: database,
      uidGenerator: uidGenerator,
      clock: appClock,
    );
  });

  tearDown(() async {
    await database.delete(database.routineTable).go();
    reset(uidGenerator);
    reset(appClock);
  });

  group('DriftRoutineDatabase', () {
    group('Save', () {
      test('returns success and saves correct routine '
          'and schedule when success', () async {
        final result = await repository.save(params);

        expect(result, isA<AppResultSuccess<Routine>>());

        final data = (result as AppResultSuccess<Routine>).data;
        expect(
          data,
          Routine(
            id: uid,
            name: params.name,
            activeSchedule: RoutineSchedule(
              id: uid,
              routineId: uid,
              recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,TU'],
              status: .active,
            ),
          ),
        );

        final query = database.select(database.routineTable)
          ..where((tbl) => tbl.id.equals(data.id));
        final row = await query.getSingleOrNull();

        expect(row, isNotNull);
        expect(row!.name, params.name);
        expect(row.createdAt, now);
        expect(row.updatedAt, now);

        final scheduleQuery = database.select(database.scheduleTable)
          ..where((tbl) => tbl.routineId.equals(data.id));
        final scheduleRow = await scheduleQuery.getSingleOrNull();

        expect(scheduleRow, isNotNull);
        expect(scheduleRow!.routineId, row.id);
        expect(scheduleRow.recurrence, params.recurrence);
        expect(scheduleRow.status, ScheduleStatus.active);
        expect(scheduleRow.createdAt, now);
        expect(scheduleRow.updatedAt, now);
      });

      test('returns failed with correct exception '
          'when unexpected Exception occurred', () async {
        final exception = Exception();
        whenCalling(Invocation.method(#save, [params]))
            .on(repository)
            .thenThrow(exception);
        final result = await repository.save(params);

        result.expectFailedWith(UnexpectedException(exception: exception));
      });
    });

    group('watch', () {
      test('emits correct routines when stream emits normally', () async {
        await repository.save(params);

        final stream = repository.watch();

        expect(
          stream,
          emitsInOrder([
            AppResult.success([
              Routine(
                id: uid,
                name: params.name,
                activeSchedule: RoutineSchedule(
                  id: uid,
                  routineId: uid,
                  recurrence: const ['RRULE:FREQ=DAILY;BYDAY=MO,TU'],
                  status: .active,
                ),
              ),
            ]),
          ]),
        );
      });

      test(
        'emits correct failed when stream emits unexpected exception',
        () async {
          final exception = Exception();
          whenCalling(Invocation.method(#watch, []))
              .on(repository)
              .thenThrow(exception);

          final stream = repository.watch();

          expect(
            stream,
            emitsInOrder([
              AppResult<List<Routine>>.failed(
                UnexpectedException(exception: exception),
              ),
            ]),
          );
        },
      );
    });

    group('getById', () {
      setUp(() async {
        for (var i = 0; i < 5; i++) {
          final returned = await database
              .into(database.routineTable)
              .insertReturning(
                RoutineTableCompanion.insert(
                  id: '$i',
                  name: 'routine $i',
                  createdAt: DateTime.timestamp(),
                  updatedAt: DateTime.timestamp(),
                ),
              );
          await database
              .into(database.scheduleTable)
              .insert(
                ScheduleTableCompanion.insert(
                  id: '$i',
                  createdAt: DateTime.timestamp(),
                  updatedAt: DateTime.timestamp(),
                  routineId: returned.id,
                  recurrence: ['RRULE:FREQ=DAILY;BYDAY=TU'],
                  status: .active,
                ),
              );
        }
        await database
            .into(database.scheduleTable)
            .insert(
              ScheduleTableCompanion.insert(
                id: 'inactive-id',
                createdAt: DateTime.timestamp(),
                updatedAt: DateTime.timestamp(),
                routineId: '0',
                recurrence: ['RRULE:FREQ=DAILY;BYDAY=MO'],
                status: .inactive,
              ),
            );
      });

      test(
        'returns success with correct routine when routine exists',
        () async {
          final result = await repository.save(params);

          final expected = (result as AppResultSuccess<Routine>).data;

          final actual = await repository.getById(expected.id);

          expect(actual, AppResult.success(expected));
        },
      );

      test(
        'returns success with active schedule '
        'when inactive schedule also exists',
        () async {
          final actual = await repository.getById('0');

          expect(
            actual,
            AppResult.success(
              Routine(
                id: '0',
                name: 'routine 0',
                activeSchedule: RoutineSchedule(
                  id: '0',
                  routineId: '0',
                  recurrence: const ['RRULE:FREQ=DAILY;BYDAY=TU'],
                  status: .active,
                ),
              ),
            ),
          );
        },
      );

      test(
        'returns failed with NotFoundException when routine is not exists',
        () async {
          final result = await repository.getById('not-exists');

          result.expectFailedWith(
            NotFoundException(entity: .routine, id: 'not-exists'),
          );
        },
      );

      test(
        'returns failed with correct exception '
        'when unexpected exception happened',
        () async {
          final e = Exception();
          whenCalling(Invocation.method(#getById, [uid]))
              .on(repository)
              .thenThrow(e);

          final result = await repository.getById(uid);

          result.expectFailedWith(UnexpectedException(exception: e));
        },
      );
    });

    group('watchById', () {
      const searchedId = '0';

      setUp(() async {
        for (var i = 0; i < 5; i++) {
          final returned = await database
              .into(database.routineTable)
              .insertReturning(
                RoutineTableCompanion.insert(
                  id: '$i',
                  name: 'routine $i',
                  createdAt: DateTime.timestamp(),
                  updatedAt: DateTime.timestamp(),
                ),
              );
          await database
              .into(database.scheduleTable)
              .insert(
                ScheduleTableCompanion.insert(
                  id: '$i',
                  createdAt: DateTime.timestamp(),
                  updatedAt: DateTime.timestamp(),
                  routineId: returned.id,
                  recurrence: ['RRULE:FREQ=DAILY;BYDAY=TU'],
                  status: .active,
                ),
              );
        }
        await database
            .into(database.scheduleTable)
            .insert(
              ScheduleTableCompanion.insert(
                id: 'inactive-id',
                createdAt: DateTime.timestamp(),
                updatedAt: DateTime.timestamp(),
                routineId: searchedId,
                recurrence: ['RRULE:FREQ=DAILY;BYDAY=TU'],
                status: .inactive,
              ),
            );
      });

      test('emits correct routine when exists', () {
        final stream = repository.watchById(searchedId);

        expect(
          stream,
          emitsInOrder([
            AppResult.success(
              Routine(
                id: searchedId,
                name: 'routine $searchedId',
                activeSchedule: RoutineSchedule(
                  id: searchedId,
                  routineId: searchedId,
                  recurrence: const ['RRULE:FREQ=DAILY;BYDAY=TU'],
                  status: .active,
                ),
              ),
            ),
          ]),
        );
      });

      test('emits failed with NotFoundException when routine not found', () {
        final stream = repository.watchById('not-exist');

        expect(
          stream,
          emitsInOrder([
            AppResult<Routine>.failed(
              NotFoundException(entity: .routine, id: 'not-exist'),
            ),
          ]),
        );
      });

      test('emits failed with correct exception '
          'when unexpected exception occurred', () {
        final e = Exception();
        whenCalling(Invocation.method(#watchById, [searchedId]))
            .on(repository)
            .thenThrow(e);
        final stream = repository.watchById(searchedId);

        expect(
          stream,
          emitsInOrder([
            AppResult<Routine>.failed(UnexpectedException(exception: e)),
          ]),
        );
      });
    });

    group('update', () {
      const routineId = 'routine-0';
      const initialScheduleId = 'schedule-0';
      const initialName = 'routine 0';
      const initialRecurrence = ['RRULE:FREQ=DAILY;BYDAY=MO,TU'];
      final initialTime = now.subtract(const Duration(days: 1));

      setUp(() async {
        await database
            .into(database.routineTable)
            .insert(
              RoutineTableCompanion.insert(
                id: routineId,
                name: initialName,
                createdAt: initialTime,
                updatedAt: initialTime,
              ),
            );
        await database
            .into(database.scheduleTable)
            .insert(
              ScheduleTableCompanion.insert(
                id: initialScheduleId,
                routineId: routineId,
                recurrence: initialRecurrence,
                status: .active,
                createdAt: initialTime,
                updatedAt: initialTime,
              ),
            );
      });

      test('updates name and keeps active schedule untouched '
          'when recurrence is null', () async {
        const updateParams = UpdateRoutineDBParams(
          id: routineId,
          name: 'updated routine',
        );

        final result = await repository.update(updateParams);

        expect(
          result,
          AppResult.success(
            Routine(
              id: routineId,
              name: 'updated routine',
              activeSchedule: RoutineSchedule(
                id: initialScheduleId,
                routineId: routineId,
                recurrence: initialRecurrence,
                status: .active,
              ),
            ),
          ),
        );

        final routineRow = await (database.select(
          database.routineTable,
        )..where((tbl) => tbl.id.equals(routineId))).getSingle();
        expect(routineRow.name, 'updated routine');
        expect(routineRow.createdAt, initialTime);
        expect(routineRow.updatedAt, now);

        final scheduleRows = await (database.select(
          database.scheduleTable,
        )..where((tbl) => tbl.routineId.equals(routineId))).get();
        expect(scheduleRows, hasLength(1));
        expect(scheduleRows.first.id, initialScheduleId);
        expect(scheduleRows.first.status, ScheduleStatus.active);
        expect(scheduleRows.first.recurrence, initialRecurrence);
        expect(scheduleRows.first.createdAt, initialTime);
        expect(scheduleRows.first.updatedAt, initialTime);
      });

      test('deactivates old schedule and inserts new active schedule '
          'when recurrence is provided and name is null', () async {
        const newRecurrence = ['RRULE:FREQ=DAILY;BYDAY=WE,FR'];
        const updateParams = UpdateRoutineDBParams(
          id: routineId,
          recurrence: newRecurrence,
        );

        final result = await repository.update(updateParams);

        expect(
          result,
          AppResult.success(
            Routine(
              id: routineId,
              name: initialName,
              activeSchedule: RoutineSchedule(
                id: uid,
                routineId: routineId,
                recurrence: newRecurrence,
                status: .active,
              ),
            ),
          ),
        );

        final routineRow = await (database.select(
          database.routineTable,
        )..where((tbl) => tbl.id.equals(routineId))).getSingle();
        expect(routineRow.name, initialName);
        expect(routineRow.updatedAt, now);

        final scheduleRows = await (database.select(
          database.scheduleTable,
        )..where((tbl) => tbl.routineId.equals(routineId))).get();
        expect(scheduleRows, hasLength(2));

        final oldSchedule = scheduleRows.firstWhere(
          (row) => row.id == initialScheduleId,
        );
        expect(oldSchedule.status, ScheduleStatus.inactive);
        expect(oldSchedule.updatedAt, now);

        final newSchedule = scheduleRows.firstWhere((row) => row.id == uid);
        expect(newSchedule.status, ScheduleStatus.active);
        expect(newSchedule.recurrence, newRecurrence);
        expect(newSchedule.createdAt, now);
        expect(newSchedule.updatedAt, now);
      });

      test('updates both name and schedule when both are provided', () async {
        const newRecurrence = ['RRULE:FREQ=DAILY;BYDAY=SA,SU'];
        const updateParams = UpdateRoutineDBParams(
          id: routineId,
          name: 'weekend routine',
          recurrence: newRecurrence,
        );

        final result = await repository.update(updateParams);

        expect(
          result,
          AppResult.success(
            Routine(
              id: routineId,
              name: 'weekend routine',
              activeSchedule: RoutineSchedule(
                id: uid,
                routineId: routineId,
                recurrence: newRecurrence,
                status: .active,
              ),
            ),
          ),
        );
      });

      test('returns failed with NotFoundException '
          'when routine does not exist', () async {
        const updateParams = UpdateRoutineDBParams(
          id: 'not-exists',
          name: 'updated routine',
        );

        final result = await repository.update(updateParams);

        result.expectFailedWith(
          NotFoundException(entity: .routine, id: 'not-exists'),
        );
      });

      test('returns failed with correct exception '
          'when unexpected exception occurred', () async {
        const updateParams = UpdateRoutineDBParams(
          id: routineId,
          name: 'updated routine',
        );
        final e = Exception();
        whenCalling(Invocation.method(#update, [updateParams]))
            .on(repository)
            .thenThrow(e);

        final result = await repository.update(updateParams);

        result.expectFailedWith(UnexpectedException(exception: e));
      });
    });
  });
}
