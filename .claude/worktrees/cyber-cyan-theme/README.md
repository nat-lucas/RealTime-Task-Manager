# Orbit Plan

An offline-first, real-time task manager with optional cloud sync "rooms",
ported from a Kotlin / Jetpack Compose Android app to Flutter and running on
**Android, iOS, macOS, Windows, and Linux** from a single codebase.

Dark mode only, "Cosmic Oceanic" theme.

## Features

- **Offline-first local storage** — every task lives in a local SQLite
  database (via `drift`) and the app is fully usable with no network.
- **Cloud sync rooms** — join a shared room code to sync tasks in real time
  with any other device (including the original Android app) using the same
  cloud bucket. Polls every 10 seconds and syncs on every local change.
- **Conflict resolution** — last-writer-wins merge by `updatedAt`, with soft
  deletes that propagate across devices.
- **Task management** — categories (Work / Personal / Health / Leisure /
  Ideas), priorities (Low / Medium / High), and a status lifecycle
  (Todo → InProgress → Done) with filtering by status and category.

## Architecture

Feature-first layering (see `lib/`):

```
lib/
  main.dart                          GetMaterialApp, theme, routes
  core/
    theme/cosmic_theme.dart          Colors + ThemeData + color mappers
    routing/app_pages.dart           GetX routes (GetPage list)
    utils/room_code_generator.dart   ORBIT-XXXXXX generator
  features/tasks/
    domain/sync_result.dart          Sealed sync result type
    data/
      models/task.dart               freezed + json (camelCase keys)
      models/sync_config.dart        freezed + json
      local/app_database.dart        drift database, tables, DAOs
      remote/sync_api.dart           dio client over kvdb.io bucket
      repository/task_repository.dart Merge / join / leave / synchronize
    presentation/
      controllers/task_controller.dart   GetxController, task CRUD
      controllers/sync_controller.dart    GetxController, polling + rooms
      bindings/home_binding.dart          DI wiring
      pages/home_page.dart                Main screen
      widgets/...                          Composed UI widgets
```

- **State / DI / routing:** GetX. Controllers are `GetxController`s with
  reactive `.obs` fields; the UI reacts through `Obx`. The background polling
  timer is owned by `SyncController` and cancelled in `onClose()` so it never
  leaks across hot reloads.
- **Local DB:** `drift` with `NativeDatabase` and `sqlite3_flutter_libs`,
  which bundles the native SQLite library for every target platform.
- **Networking:** `dio`, 15-second timeouts, against
  `https://kvdb.io/t_sync_qzvwpx/`.
- **Serialization:** `freezed` + `json_serializable`. Task JSON keys are
  intentionally camelCase to stay byte-compatible with the Android client.

## Prerequisites

- Flutter 3.41+ (Dart 3.11+).
- Code generation outputs (`*.g.dart`, `*.freezed.dart`) are committed. If you
  change a model or the drift schema, regenerate them:

  ```sh
  dart run build_runner build --delete-conflicting-outputs
  ```

## Running

```sh
flutter pub get

# Mobile
flutter run -d android
flutter run -d ios

# Desktop (enable once per machine)
flutter config --enable-macos-desktop --enable-windows-desktop \
  --enable-linux-desktop
flutter run -d macos
flutter run -d windows
flutter run -d linux
```

### Linux build instructions and system dependencies

Linux desktop builds use the standard Flutter Linux toolchain plus the native
SQLite library bundled by `sqlite3_flutter_libs`. On a fresh Debian/Ubuntu
machine install:

```sh
sudo apt-get update
sudo apt-get install -y \
  clang cmake ninja-build pkg-config \
  libgtk-3-dev liblzma-dev \
  libsqlite3-0 libsqlite3-dev
```

Then build/run:

```sh
flutter build linux --debug
flutter run -d linux
```

Notes:
- `sqlite3_flutter_libs` ships a bundled `libsqlite3`, so `libsqlite3-0` is
  generally sufficient at runtime; `libsqlite3-dev` is listed for completeness.
- No Linux machine was available during development, so the Linux target is
  configured and dependency-verified but not built here. All dependencies are
  pure Dart or cross-platform native (no platform-specific Kotlin/Swift, no
  `sqflite`), so a standard Linux toolchain builds it without code changes.

## Testing

```sh
flutter test
flutter analyze
```

Tests cover the merge/conflict algorithm (cloud-only, local-only, newer-wins,
tie-local-wins, deleted propagation), JSON interop key names, the room-code
generator, the drift DAO behavior, and widget rendering/filtering.

## Cloud sync protocol

- `GET  {roomCode}_tasks` → JSON array of tasks (`404` = room not created yet).
- `PUT  {roomCode}_tasks` → replaces the bucket with the full task array.

`synchronize()` fetches the cloud array, merges it with all local tasks
(including soft-deleted ones) keyed by `id` keeping the entry with the greater
`updatedAt` (local wins ties), writes the merged set back to both local and
cloud, and records `lastSyncTime`.
