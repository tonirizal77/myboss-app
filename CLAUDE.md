# CLAUDE.md

Guidance for Claude Code when working in this repository. See [README.md](README.md) for the full project overview.

## Project

`myboss_app` — Flutter app for MyBoss (Oraimo), scaffolded from `flutter_app_template` (clean architecture). Theme/branding comes from `mobile_app_core` (git, branch `mybos-core`). Content without a MyBoss version yet (FAQ, support email) is hidden rather than borrowed from another brand (PRD-019).

Targets: Android, iOS, macOS, web (windows folder exists but is unused). Dart SDK `^3.12.2`.

## Common commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed / json_serializable / envied
flutter analyze                                            # must stay at "No issues found"
flutter test

flutter run --flavor staging --android-skip-build-dependency-validation   # Android device
flutter build apk --debug --flavor staging --android-skip-build-dependency-validation
flutter run -d macos --flavor staging                       # macOS flavors: staging | prod | live (Xcode schemes Staging/Prod/Live)
flutter run -d macos --flavor staging --dart-define=DATA_SOURCE=mock   # mock data, no backend (launch.json "(mock)" entries)
```

## Data source: mock vs real API

- One switch: `ServerAccess` in `lib/core_feat/config/server_access.dart`. `--dart-define=DATA_SOURCE=mock|api` (default `api`). Flavor `live` and release builds are locked to `api`.
- Mock answers come from `MockServerInterceptor` (`lib/core_feat/network/`), added last on `DioHttp3.shared.request` in `main.dart`: `GET /store/branches` → `assets/mock/get/store.branches.json` (one folder per method, path `/` → `.`, numeric/`{id}` segments → `_id`). A missing file fails with `Mock not found`, never falls back to the server.
- Branch data: a request on a branch domain reads `<name>@<url_id>.json` first (e.g. `catalog.lists@myboss-magelang.json`), then the plain file. `MockServerSimulation` applies the server rules on top: `search[n]` filters (`=`/`like`), `page`/`per_page` with a recomputed `meta`, and `/catalog/show/{id}` answering for that id (404 when the branch catalog lacks it). Mock catalog products carry a mock-only `brand_id`.
- New endpoint = add its JSON under `assets/mock/<method>/`. Endpoints whose backend is not ready can be mocked in `api` mode via `ServerAccess.mockOverrides`. Non-HTTP sources (`*Static`) are registered with `ServerAccess.pick`.
- Mock data is synthetic — never paste real customer data into `assets/mock/`.

Flavors (Android `build.gradle.kts` + iOS schemes): `staging` (`.staging`), `prod` (`.prod`), `live` (no suffix). Application id / namespace: `com.olsmobile.myboss_app`. VS Code launch configs live in `.vscode/launch.json`.

## Architecture

```
lib/
├── main.dart            # bootstrap: Env.init → EasyLocalization → HydratedStorage → InjectionsCore → InjectionFeatures → runApp
├── core_feat/           # app-specific core; core_feat.dart barrel also re-exports mobile_app_core
│   ├── network/         # Env (envied), ConfigServer, endpoints, access_server
│   ├── navigation/      # go_router routes
│   ├── controller/      # app_menu (bottom nav), app_settings, app_manage_flows
│   ├── shared/ support/ # cross-feature widgets/utils, asset collection
│   ├── template/        # responsive_widget / responsive_style (mobile/tablet/desktop shell)
│   └── translations/    # easy_localization (en, id) — locale_keys.g.dart is generated
└── features/            # auth, home, account, menu, order, stores, verifications, global
    └── <feature>/{data,domain,presenter}   # datasource+repository → entity+usecase → bloc/cubit+pages+widgets
```

- Each feature exposes barrels (`datas.dart`, `domains.dart`, `presenters.dart`, `<name>_ft.dart`); import via `core_feat/core_feat.dart` and `features/features.dart`.
- State: `flutter_bloc` + `hydrated_bloc`. DI: `get_it` (`InjectionsCore`, `InjectionFeatures`). HTTP: Dio through `DioHttp3` (from mobile_app_core). Translations in `assets/translations/{en,id}.json`.
- Responsive: pages are wrapped in `ResponsiveRootPage`; windows ≥1200px fall into the "desktop" category, which falls back to the `tablet` slot (see `docs/prd/PRD-001`).

## Conventions

- Generated files (`*.g.dart`, `*.freezed.dart`) are excluded from the analyzer; regenerate with build_runner, never hand-edit.
- `analysis_options.yaml` intentionally ignores stylistic lints (string interpolation, widget const/key lints, dangling doc comments, TODOs). Real issues (e.g. `prefer_final_fields`, missing deps) should be fixed in code, not ignored. Platform folders are excluded from analysis.
- Secrets: API URLs/keys come from `.env` via `envied` (`lib/core_feat/network/env/env.g.dart` is generated and obfuscated). Use `.env.dummy` as template. **Never print or paste real `.env` values** into chat, docs, PRDs, or commits beyond what is already tracked.
- Locale/tooling: user-facing replies to the user are in Bahasa Indonesia when they write in it; code, commits, and technical docs are in English.

## Platform gotchas

- **Android Gradle**: `android/build.gradle.kts` forces Kotlin `jvmTarget` 17 on all subprojects (fixes plugin JVM-target mismatch, e.g. `screen_protector`). Flutter 3.50 requires Gradle ≥ 9.3.1 / AGP ≥ 9.1.1 / Kotlin ≥ 2.4.10; the project uses Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20 with `android.builtInKotlin=false` (Flutter template default). Because of that flag, `screen_protector` (which skips `kotlin-android` on AGP 9) gets the Kotlin plugin applied from the root `build.gradle.kts`. Migrating to built-in Kotlin waits on plugins (firebase, package_info_plus, share_plus, screen_protector) supporting it.
- **Android styles**: `res/values/styles.xml` and `res/values-night/styles.xml` define `LaunchTheme`/`NormalTheme` required by `AndroidManifest.xml`. Icon/asset generators have deleted them before — check `git status` after running any generator.
- **Splash on Android 12+**: the system Splash Screen API ignores `windowBackground`. `res/values-v31/` and `res/values-night-v31/` set `windowSplashScreenBackground` + `windowSplashScreenAnimatedIcon` (`@drawable/launch_image`); `launch_background.xml` only serves Android < 12.
- **Icons/names**: app name comes from per-flavor `resValue("string","app_name",…)`. Web icon files must be lowercase (`web/icons/icon-192.png`, …) and match `web/manifest.json`; macOS `AppIcon.appiconset` needs its `Contents.json`.
- **macOS**: needs `com.apple.security.network.client` entitlement (Debug/Release) and `FLTEnableMergedPlatformUIThread=false` in `Info.plist`; deployment target 12.0. Flavors mirror iOS: build configurations `Debug|Release|Profile-<flavor>` + schemes `Staging`/`Prod`/`Live`; the `Runner` target sets `PRODUCT_BUNDLE_IDENTIFIER` (`com.olsmobile.myboss_app[.staging|.prod]`) and `FLAVOR_APP_NAME` (→ `CFBundleDisplayName`) per configuration, so `Env.flavor` resolves from the bundle id. Adding a flavor means cloning the 3 configs in all 4 configuration lists of `macos/Runner.xcodeproj` plus a scheme.
- Local test device used in this repo: Realme RMX5566 (adb id in `launch.json` → `RealmeC85`).

## Workflow (Sera-App)

- Project key **MYB** (Oraimo Project), epic **MYB-1**. PRDs live in `docs/prd/PRD-<nnn>-<slug>.md` with a `.sera-map.json` mapping stories/tasks; follow the existing PRD format. Use the `sera-scrum:workflow` skill — no tasks without a PRD.
- Task sizing: 1 task = 1 SP = 30 minutes, ~15 tasks per working day, status `Completed (Local)` when done; commits carry `Sera-Task: MYB-<n>` trailers.
- Sera time fields are in minutes: Est (`estimate_time`) = SP × 30; Real (`real_time`) = actual minutes worked, never Est − Real. Time saved versus the estimate goes in a story comment.
- Commit only when asked; check the active branch first (`dev_myboss_v1` at the time of writing), do not push to `main` unprompted.
