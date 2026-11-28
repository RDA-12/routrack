# AGENTS.md

Guide for AI agents working on **Routrack**, a Flutter app for tracking routines.
This is a **living document**. See [Updating this document](#updating-this-document).

---

## 1. Ground rules (must follow)

1. **Never implement before the plan is approved.** Write a plan, show it to the
   user, and wait until they explicitly approve it. If the plan changes, show the
   new version and wait for approval again.
2. **Never commit** (or push, amend, rebase, stash) unless the user explicitly
   says to.
3. **Always ask before creating a new module** (a new top-level feature folder
   under `lib/`). In the request, explain:
   - why an existing module can't own the change, and
   - which entities the new module will manage (including any aggregate
     entities).
4. **Always ask for approval for database migrations.** See
   [Database migrations](#7-database-migrations).
5. **Use the simplest solution** that meets the task. Don't add abstractions,
   packages, or patterns "for later".
6. **Don't assume anything that isn't in this repository.** If the task is
   unclear or needs knowledge the repo doesn't have (business rules, UX copy,
   edge cases), **ask questions** before planning.
7. **Follow the existing patterns.** If a new pattern seems necessary (for
   example a new kind of test, a new layer type, or a new package), explain in
   the plan why it is needed. If the user approves it, update this file to
   describe the pattern (see rule 8).
8. **Ask before editing `AGENTS.md`.** Explain what you want to document and
   why, then wait for approval before writing it.

---

## 2. Required workflow

```mermaid
flowchart TD
    A[Task given] --> B{Task clear?}
    B -- No --> Q[Ask clarifying questions] --> B
    B -- Yes --> C[Preflight: run tests for related code]
    C -- Fail --> X1[STOP: report failing tests to user]
    C -- Pass --> D["Write plan (incl. tests that verify it)"]
    D --> E{User approves?}
    E -- Revise --> D
    E -- Yes --> F[Implement plan]
    F --> G[Run tests for related code]
    G -- Fail --> H{"Fix attempts < 3?"}
    H -- Yes --> I[Try another fix] --> G
    H -- No --> X2[STOP: report failure and attempted fixes]
    G -- Pass --> J["Lint: fvm flutter analyze (must be clean)"]
    J --> K[Format changed files]
    K --> L[Report to user. Do NOT commit unless told]
```

### Step details

1. **Clarify.** Ask questions until the task, scope, and expected behaviour are
   clear.
2. **Preflight tests.** Run the tests for the code you'll touch (the mirrored
   test files/folders, plus tests of code that depends on it, e.g. pages that use
   a bloc you'll change). Example:
   ```sh
   fvm flutter test test/tracker test/home
   ```
   **If any test fails, stop** and report it. Don't plan or implement on top of a
   broken baseline.
3. **Plan.** The plan must include:
   - the files to add or change, per layer (domain / data / presentation /
     common),
   - which existing pattern each change follows (point to an existing file as the
     reference),
   - the tests to add or update to verify the change (file paths + test cases),
   - whether code generation is needed (`build_runner`),
   - any new module, new pattern, new package, or migration, each with its
     reason (these need explicit approval).
4. **Revise** the plan based on feedback until it is approved.
5. **Implement** exactly the approved plan. If you find the plan needs to change
   along the way, stop and ask.
6. **Run related tests.** If they fail, try up to **3 different fixes**. If they
   still fail after the 3rd, **stop** and report what failed and what you tried.
7. **Lint.** `fvm flutter analyze` must report **no issues** (errors, warnings,
   or infos).
8. **Format.** `fvm dart format <changed files>` (the formatter config lives in
   `analysis_options.yaml`: `page_width: 80`, `trailing_commas: preserve`).
9. **Report** the summary. Don't commit unless the user says so.

---

## 3. Tooling & commands

The Flutter SDK is pinned with **FVM** (`.fvmrc` → Flutter `3.50.0`, Dart SDK
`^3.13.7`). Always prefix commands with `fvm`.

| Purpose | Command |
| --- | --- |
| Install deps | `fvm flutter pub get` |
| Code generation (drift, injectable, go_router) | `fvm dart run build_runner build --delete-conflicting-outputs` |
| Run tests (all / scoped) | `fvm flutter test` / `fvm flutter test test/<module>` |
| Lint | `fvm flutter analyze` |
| Format | `fvm dart format <paths>` |
| Drift migrations | `fvm dart run drift_dev make-migrations` |

Run code generation after changing any of: drift tables or `AppDatabase`,
`@injectable` / `@LazySingleton` / `@module` annotations (in `lib/` **or**
`test/`), or typed routes in `app_routes.dart`.

Generated files (never edit by hand): `*.g.dart`, `lib/common/di.config.dart`,
`test/common/di_mock.config.dart`.

---

## 4. Packages

| Package | Used for |
| --- | --- |
| `flutter`, `material_ui` | UI toolkit. Import widgets from `package:material_ui/material_ui.dart` (or `package:flutter/widgets.dart` for non-material widgets). |
| `drift`, `drift_flutter`, `path_provider` | On-device SQLite database (`AppDatabase`). |
| `go_router` (+ `go_router_builder`) | Typed routing (`GoRouteData` classes, generated `$appRoutes`). |
| `bloc`, `flutter_bloc`, `bloc_concurrency` | State management. Event transformers: `restartable()` for subscriptions, `sequential()` for mutations. |
| `equatable` | Value equality for entities, params, events, states, UI models, exceptions, results. |
| `get_it`, `injectable` (+ `injectable_generator`) | Dependency injection. The global `di` = `GetIt.instance`. |
| `rxdart` | Stream ops (`CombineLatestStream`, `onErrorReturnWith`). |
| `rrule` | Recurrence rules (RFC 5545) for routine schedules. |
| `clock` | Wrapped by `AppClock` so tests can control time. |
| `uuid` | Wrapped by `UidGenerator`. |
| `logging` | Wrapped by `AppLogger` / `Loggable` mixin. |
| `collection`, `meta` | Utilities, `@visibleForTesting`. |
| `mock_exceptions` | `maybeThrowException(this, Invocation...)` in repositories so tests can force exceptions. Note: it's a **runtime** dependency on purpose. |
| **Dev:** `flutter_test`, `bloc_test`, `mocktail` | Testing. |
| **Dev:** `build_runner`, `drift_dev` | Codegen and migrations. |
| **Dev:** `very_good_analysis`, `flutter_lints` | Lints (`analysis_options.yaml` includes `very_good_analysis`). |

Don't add packages without approval (it's a new pattern, see rule 7).

---

## 5. Project structure

The project is **feature-based**: vertical slices with clean architecture inside
each module.

```text
lib/
├── main.dart                 # initializeDependencies(), AppLogger.initialize(), runApp
├── core/                     # Framework-agnostic primitives
│   ├── app_exception.dart    # sealed AppException (UnexpectedException, NotFoundException), Entity enum
│   └── app_result.dart       # sealed AppResult<T> (AppResultSuccess / AppResultFailed)
├── common/                   # Shared infrastructure (barrel: common.dart)
│   ├── base_use_case.dart    # FutureUseCase<P,R>, StreamUseCase<P,R>, NoParamsStreamUseCase<R>
│   ├── repository_mixin.dart # Repository<T> + SaveMixin, WatchMixin, GetByIdMixin, WatchByIdMixin, UpdateMixin
│   ├── app_clock.dart, uid_generator.dart, app_logger.dart (Loggable mixin)
│   ├── di.dart / di.config.dart / external_module.dart
│   ├── types.dart            # Shared enums (WeekDay, ScheduleStatus)
│   ├── bloc/notice_ui.dart   # NoticeUI<T>: Created/Updated/Deleted/FailedNoticeUI, OperationType
│   ├── database/             # AppDatabase, tables/, converters/ (ALL drift tables live here)
│   ├── router/               # AppRouter + typed routes (app_routes.dart is `part of` app_router.dart)
│   ├── shell/                # HomeShell (bottom nav, used by HomeShellRoute)
│   ├── theme/                # context.text / context.color extensions
│   └── widgets/              # AppEmptyBox, AppExceptionBox, AppSpacing, LoadingIndicator, LoadingOverlay
├── routine/                  # Module: Routine (+ RoutineSchedule)
├── tracker/                  # Module: Tracker (+ aggregate TrackableRoutine)
└── home/                     # Module: presentation only; composes routine + tracker
```

### Module anatomy

```text
lib/<module>/
├── <module>.dart             # Module barrel: exports data, domain, and presentation
├── domain/
│   ├── entities/             # Equatable entities (+ aggregates)
│   ├── repositories/         # abstract interface repository + DB params
│   └── use_cases/            # One use case per file (+ its Params class)
├── data/                     # data.dart barrel exports mapper/ and repositories/
│   ├── mapper/               # Extensions: params -> TableCompanion, TableData -> entity
│   └── repositories/         # Drift<Name>Repository implementations
└── presentation/
    ├── bloc/                 # <name>_bloc.dart + part files <name>_event.dart / <name>_state.dart
    ├── models/               # UI models (optional, e.g. TrackableRoutineUI)
    ├── pages/                # Route-level widgets that provide blocs
    └── widgets/              # Presentational widgets (no DI, callbacks only)
```

Every folder has a barrel file (`entities.dart`, `use_cases.dart`, `bloc.dart`,
...) that exports its files.

### Current modules

| Module | Entities | Notes |
| --- | --- | --- |
| `routine` | `Routine`, `RoutineSchedule` | `Routine` holds its `activeSchedule`. Tables: `routines`, `schedules`. Full CRUD-ish repository (save, watch, getById, watchById, update). |
| `tracker` | `Tracker`, `TrackableRoutine` (aggregate) | `TrackableRoutine` = `Routine` + last `Tracker`. Depends on the `routine` module (`GetRoutineByIdUseCase`, `Routine`). Table: `trackers`. |
| `home` | none | Presentation only. `HomeBloc` combines `WatchRoutines` + `WatchLatestRoutineTrackerUseCase` into `TrackableRoutineUI`s. |

**Convention: `routine` is the reference module.** Use cases live in
`domain/use_cases/` (plural), `data/` has a `data.dart` barrel, and the module
barrel exports all three layers:

```dart
// lib/<module>/<module>.dart
export 'data/data.dart';
export 'domain/domain.dart';
export 'presentation/presentation.dart';
```

> [!WARNING]
> `tracker` doesn't follow this yet: it uses `domain/use_case/` (singular), has
> no `data/data.dart` barrel, and `tracker.dart` doesn't export `data`. New code
> must follow the `routine` convention. Don't restructure `tracker` unless the
> task asks for it (or the user approves it in a plan).

### Cross-module rules

- A module may depend on another module's **domain** (entities, use cases)
  through its barrel (e.g. `tracker` → `routine`). A use case reuses another
  module's **use case** (e.g. `TrackRoutineUseCase` uses
  `GetRoutineByIdUseCase`), never its repository.
- Aggregates that combine entities from several modules live in the module that
  owns the combined concept (`TrackableRoutine` lives in `tracker`).
- Screens that compose several modules can be a presentation-only module
  (`home`).

---

## 6. Layers: implementation and testing

Tests live in `test/`, **mirroring** `lib/` paths (`lib/a/b/c.dart` →
`test/a/b/c_test.dart`). Mocks sit next to the tests of the layer they replace.

### 6.1 Code conventions (all layers)

- The code uses **Dart primary-constructor / new constructor syntax**:
  `const new({required this._repo});`, `factory success(T data) => ...`,
  `new _internal(super.e);`. Private fields are initialized with `this._field`
  named params (the caller passes `repo:`). Match this style.
- Use **dot shorthands** where the type is known (`.active`, `.center`,
  `.create`) and null-aware elements (`?action`).
- Every public API has a `///` doc comment (`very_good_analysis` enforces
  `public_member_api_docs`).
- Use package imports (`package:routrack/...`) in `lib/`. Tests import shared
  test files with relative imports.
- Classes that log use `with Loggable` and call `logInfo` / `logError`
  (describe the step, for example `'delegate ... to RoutineRepository'`).
- Errors never throw across layers: return `AppResult.success(data)` /
  `AppResult.failed(AppException)`, and consume them with exhaustive `switch`
  over `AppResultSuccess<T>(:final data)` / `AppResultFailed<T>(:final exception)`.
- New exception kinds go in the sealed `AppException` in
  `lib/core/app_exception.dart`. Update `MessageX.getUserMessage()` in
  `app_exception_box.dart` too (the switch is exhaustive). New entity names go in
  the `Entity` enum.

### 6.2 Domain layer

**Entities** (`domain/entities/`)
- `extends Equatable`, immutable `final` fields, `props` lists every field.
- Business logic belongs here (`Routine.includes(date)`,
  `RoutineSchedule.weekDays`, `Tracker.isSameDayAs(date)`).
- Aggregates (e.g. `TrackableRoutine`) are plain Equatable classes holding other
  entities. They have no table.

**Repository interfaces** (`domain/repositories/`)
- `abstract interface class XRepository extends Repository<X> with SaveMixin<P, X>, ...`.
  Only include the mixins the domain needs. Add custom methods when no mixin
  fits (e.g. `TrackerRepository.watchLatestPerRoutine()`).
- DB param objects (`CreateRoutineDBParams`, `UpdateRoutineDBParams`) are
  Equatable and defined next to the interface. A use case's Params may be reused
  as the DB param when they're identical (`TrackRoutineParams`).
- If a new generic operation is needed by several repositories, add a new mixin
  to `lib/common/repository_mixin.dart` (this needs plan approval).

**Use cases** (`domain/use_cases/`)
- One class per file, `@LazySingleton(env: [Environment.prod])`,
  `with Loggable implements FutureUseCase<P, R> | StreamUseCase<P, R> | NoParamsStreamUseCase<R>`.
- Named `XxxUseCase` (older `WatchRoutines` lacks the suffix. Use the suffix
  for new ones).
- Params class: `final class XxxParams extends Equatable` in the same file.
  Primitive params (`String id`) are fine.
- Holds domain logic that orchestrates repositories or other use cases
  (filtering by date, validating schedule before saving).

**Tests**
- Entities (`test/<m>/domain/entities/<entity>_test.dart`): equality test
  (`equals on a, b, c`: one equal instance, one not-equal instance per field)
  plus a `group` per method.
- Entity fixtures: `test/<m>/domain/entities/<m>_mock(s).dart` with top-level
  `final mockX = ...` / `mockXs` values (e.g. `mockRoutine`, `mockTracker`).
- Use cases: resolve mocked dependencies from DI, construct the real use case
  manually, and cover:
  `calls <Dep> once` (`verify(...).called(1)`), the success result, the failed
  result for each dependency (`result.expectFailedWith(AppException.test())`),
  domain-rule failures (`expectFailedWithType<UnexpectedException>()`), and
  `verifyZeroInteractions` when a step must short-circuit.
- Use case mocks: `test/<m>/domain/use_cases/<m>_use_cases_mock.dart`:
  ```dart
  @LazySingleton(env: [Environment.test], as: TrackRoutineUseCase)
  class MockTrackRoutineUseCase extends Mock implements TrackRoutineUseCase;
  ```

### 6.3 Data layer

**Tables** live in `lib/common/database/tables/` (not in modules). They:
- `extends Table with IDMixin, TimestampMixin`, override `tableName` (plural
  snake_case),
- use FKs with `references(RoutineTable, #id, onDelete: .cascade)` (foreign
  keys are enabled in `beforeOpen`),
- use converters from `database/converters/` and `textEnum<T>()` for enums,
- get registered in `@DriftDatabase(tables: [...])` in `app_database.dart` and
  exported from `tables.dart`.

Adding or changing a table is a **migration** (see §7).

**Mappers** (`data/mapper/<m>_mapper.dart`): extensions only.
- `extension CreateXMapper on CreateXDBParams { XTableCompanion toXDatabase({required String id, required DateTime createdAt}) }`
- `extension XMapper on XTableData { X toDomain() }`

**Repositories** (`data/repositories/drift_<m>_repository.dart`)
```dart
@LazySingleton(env: [Environment.prod], as: XRepository)
final class DriftXRepository with Loggable implements XRepository {
  const new({required this._db, required this._uidGenerator, required this._clock});
  ...
}
```
- IDs come from `UidGenerator.generateUid()`. Timestamps come from
  `AppClock.getCurrentDateTime()`. Never call `DateTime.now()` or `Uuid`
  directly.
- **Future methods:** `try { maybeThrowException(this, Invocation.method(#name, [args])); ... return AppResult.success(...); } on Exception catch (e, st) { logError(...); return AppResult.failed(UnexpectedException(exception: e)); }`.
  Return `NotFoundException(entity: .x, id: id)` when a row is missing. Map
  specific `SqliteException` codes when needed (code 19 = FK violation →
  `NotFoundException`).
- **Stream methods:** `query.watch()/.watchSingleOrNull()` → `.map(...)` with
  `maybeThrowException` inside the map → `.onErrorReturnWith(...)` wrapping the
  error in `UnexpectedException`.
- Use `_db.transaction` for multi-table writes.

**Tests** (`test/<m>/data/repositories/drift_<m>_repository_test.dart`)
- Use the **real in-memory database** from DI (`di<AppDatabase>()`, backed by
  `NativeDatabase.memory()` in `test/common/database/app_database_mock.dart`).
  Mock `UidGenerator` and `AppClock` (`when(uidGenerator.generateUid).thenReturn(uid)`).
- Seed rows in `setUp` with `TableCompanion.insert`. Delete rows from every
  table you touched and `reset` the mocks in `tearDown`.
- Assert both the returned `AppResult` and the persisted rows (including
  `createdAt` / `updatedAt`).
- Exception path:
  `whenCalling(Invocation.method(#save, [params])).on(repository).thenThrow(e)`
  → `result.expectFailedWith(UnexpectedException(exception: e))`.
- Streams: `expect(stream, emitsInOrder([...]))`.
- Repository mocks: `test/<m>/data/repositories/<m>_repository_mocks.dart`:
  `@LazySingleton(env: [Environment.test], as: XRepository) class MockXRepository extends Mock implements XRepository;`

### 6.4 Presentation layer

**Blocs** (`presentation/bloc/`)
- `<name>_bloc.dart` holds the bloc, with `part '<name>_event.dart'; part '<name>_state.dart';`.
  `bloc.dart` exports only the bloc file.
- `@Injectable(env: [Environment.prod])` (a factory, so each page gets a new
  instance). Dependencies are use cases (and `AppClock`), never repositories.
- Events: `sealed class XEvent extends Equatable`, named `<Bloc><Action>Requested`
  (e.g. `HomeSubscriptionRequested`, `RoutineTrackerTrackRequested`).
- States, two styles. Pick the one that matches the use:
  - **Read/subscription blocs:** a sealed state hierarchy:
    `XInitial`, `XLoadingData`/`XLoadData`, `XLoadingSuccess`/`XLoadSuccess`,
    `XLoadingFailed`/`XLoadFailed`. Handler uses `transformer: restartable()`
    and `await emit.forEach(stream, onData: ...)`.
  - **Mutation blocs:** a single `final class XState` with fields such as
    `loadingIds` and `NoticeUI<T>? notice`. Handler uses
    `transformer: sequential()` and emits `CreatedNoticeUI` / `FailedNoticeUI`
    (with `OperationType`) for the UI to show.
- UI models (`presentation/models/`, e.g. `TrackableRoutineUI`) are Equatable
  wrappers that add UI-only derived state (`isTracked`).

**Pages** (`presentation/pages/`)
- Provide blocs with `BlocProvider(create: (_) => di<XBloc>()..add(const XRequested()))`
  (or `MultiBlocProvider`).
- `BlocBuilder` with an exhaustive `switch (state)`:
  `LoadingIndicator` for initial/loading, `AppEmptyBox` for empty data,
  `AppExceptionBox(title:, exception:)` for failures.
- `BlocListener` (`listenWhen: (p, c) => p.notice != c.notice`) to show
  `SnackBar`s for notices.
- Wrap the body in `Padding(padding: AppSpacing.pagePadding)`. Use
  `context.text` / `context.color` for styling.
- Navigate with typed routes: `const CreateRoutineRoute().push<void>(context)`
  (wrapped in `unawaited`).

**Widgets** (`presentation/widgets/`)
- `StatelessWidget`s (or controller-based ones like `WeekDaySelector`) that take
  data plus callbacks (`typedef OnXChanged = void Function(...)`). No DI, no
  bloc access.

**Routing** (`lib/common/router/app_routes.dart`)
- Add a `class XRoute extends GoRouteData with $XRoute` with a `build` method,
  then register it in the `@TypedShellRoute<HomeShellRoute>` tree. Full-screen
  routes set `static final $parentNavigatorKey = rootNavigatorKey;`. Run
  `build_runner` afterwards.

**Tests**
- **Bloc tests** (`bloc_test`): mocked use cases from DI,
  `XBloc buildBloc()` helper, `test('has correct initial state')`, then a
  `group` per event with `blocTest` cases:
  `calls <UseCase> once with correct params` (`verify:`), `emits [...] when ... success`,
  `emits [...] when ... failed` (use `seed:` / `setUp:` as needed). Streams are
  stubbed with `Stream.value(...)` / `StreamController`.
- Bloc mocks: `test/<m>/presentation/bloc/<m>_bloc_mock.dart`:
  `@LazySingleton(env: [Environment.test], as: XBloc) class MockXBloc extends Mock implements XBloc;`.
  Stub them with `whenListen(bloc, Stream.value(state), initialState: state)` and
  `when(bloc.close).thenAnswer((_) async {})`.
- **Widget and page tests** are grouped as:
  - `Init`: events added on build (`verify(() => bloc.add(...)).called(1)`),
  - `Render`: what is shown for each state or input (`find.byType`,
    `tester.widget<T>(finder)` to check properties, `find.text`),
  - `Interactions`: taps and input (callbacks invoked, dialogs shown),
  - `Side Effects`: reactions to bloc output (SnackBars, navigation).
- Pump helpers in `test/helper.dart`:
  `tester.pumpWidgetForTest((context) => Widget)` for widgets, and
  `tester.pumpPageForTest(routes: [GoRoute(...)])` for pages. Each test file
  defines a local `Future<void> pumpWidget(WidgetTester tester, {...})` wrapper.

### 6.5 Common / core

- Tested under `test/common/...` and `test/core/...` using the same conventions
  (plain `group` per class, then per method).
- `test/helper.dart` also provides `AppResult` matchers:
  `expectFailedWith(exception)` and `expectFailedWithType<E>()`.
- Use `AppException.test()` as the canonical failure in tests.

### 6.6 Test DI setup (applies to all layers)

- Every test that needs dependencies calls
  `setUpAll(initializeMockDependencies)` (from `test/common/di_mock.dart`),
  which initializes GetIt with `Environment.test` using the generated
  `test/common/di_mock.config.dart`.
- Mocks are registered with `@LazySingleton(env: [Environment.test], as: RealType)`.
  **Every new injectable class in `lib/` needs a matching mock in `test/`**
  (otherwise dependents can't be resolved in tests). Re-run `build_runner` after
  adding one.
- Mocks are singletons: always `reset(mock)` in `tearDown`, and call
  `registerFallbackValue(params)` in `setUpAll` when using `any()` with custom
  types.
- External deps (`Uuid`, `Clock`) are mocked in `test/common/external_module_mock.dart`.

---

## 7. Database migrations

**Always get explicit approval before any migration** (any change to tables,
columns, constraints, or `@DriftDatabase(tables: [...])`). In the plan, include
the schema diff and how existing data is migrated.

Configuration (`build.yaml`): database `lib/common/database/app_database.dart`,
schema dumps go to `lib/common/database/tables/`, and generated migration tests
go to `test/common/database/`. Date-times are stored as text.

Procedure (after approval):
1. Change the table definitions in `lib/common/database/tables/`.
2. Bump `schemaVersion` in `lib/common/database/app_database.dart`.
3. Run `fvm dart run drift_dev make-migrations`.
4. Implement the migration step in `AppDatabase.migration` using the generated
   step-by-step helpers (keep the existing `beforeOpen` foreign-key pragma).
5. Run `fvm dart run build_runner build --delete-conflicting-outputs`, then fill
   in and run the generated migration tests in `test/common/database/`.

> [!WARNING]
> No schema dump exists yet for the current version (`schemaVersion => 1`). Tell
> the user about this when planning the first migration, since the v1 schema
> must be captured before the tables change.

---

## 8. Creating a new module

Ask first (rule 3). The request must state:
- **Why:** why no existing module (`routine`, `tracker`, `home`) can own the
  feature.
- **Entities:** each entity and aggregate the module will manage, and which
  other modules' entities or use cases it depends on.
- **Tables:** any new tables (this is also a migration, see §7).

After approval, follow the [module anatomy](#module-anatomy), add the module
barrel, mirror the structure in `test/`, add mocks for every injectable, and add
any new `Entity` enum values.

---

## Updating this document

`AGENTS.md` is a living document. Propose an update when you find something that
should be documented: a newly approved pattern, a convention discovered in the
code, a recurring pitfall, or a changed command. **Ask first**: explain what you
want to add and why it needs documenting, and write it only after the user
approves.
