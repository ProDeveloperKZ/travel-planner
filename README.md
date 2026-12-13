# Travel Planner — a Flutter REST client

An offline-resilient travel planning client for exploring live country data and managing personal trip itineraries, built for mobile learners and travellers.

| Live Catalogue (`v1.0.1` APK) | Offline Cache Banner (`v1.0.1` APK) |
| --- | --- |
| ![Catalogue list](docs/list.png) | ![Offline cache banner](docs/offline.png) |

## Run it

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true           # no network needed
flutter run --dart-define-from-file=env/prod.json
```

Release APK (`arm64-v8a`): see **Releases** -> `v1.0.1` (`app-arm64-v8a-release.apk`, signed & obfuscated).

## Architecture (five lines)

- `features/{catalogue,collection,account}/` — screen, `ChangeNotifier`, repository, per feature
- `core/api/` — `ApiClient`: `Uri.https`, 10 s timeout + abort trigger, sealed `ApiException`
- repositories behind `abstract interface class`; `Fake*Repository` for offline tests & demo mode
- storage: `shared_preferences` (theme/region/avatar), `flutter_secure_storage` (token), Documents file cache (`savedAt`)
- `flutter test`: `27` offline tests — models, `MockClient` error mapping, CRUD business rule, widget states

## Team

| Area | Owner | Reviewer |
| --- | --- | --- |
| `core/`, `catalogue/`, `collection/`, `account/`, `test/`, `release` | Rassul | Rassul (GitHub PRs #1–#6) |

See [TEAM.md](TEAM.md) for ownership details, backend URLs (`https://countries.dev` & `mock/server.mjs`), workflow, and `git shortlog -sn`.

## Decisions

1. Chose `https://countries.dev` as the public nested catalogue API after live testing showed legacy REST Countries v3.1 returned a deprecation error (Rassul).
2. Committed a deterministic Node CRUD server (`mock/server.mjs` + `mock/db.json`) so local `10.0.2.2:3000` tests work reproducibly offline (Rassul).
3. Scoped Android cleartext HTTP exclusively to `android/app/src/debug/` so release builds enforce `Uri.https` across all hosts (Rassul).
4. Centralized every `--dart-define` variable inside `lib/core/env.dart` so `main.dart` switches live vs fake repositories at compile time (Rassul).
5. Kept every UI screen free of `package:http` and every model/repository free of `package:flutter/material`, enforced by `tool/check_layers.sh` (Rassul).
6. Handled JSON contract mismatches strictly at the repository boundary by catching `TypeError` and throwing `BadResponseException` (Rassul).
7. Separated profile/theme persistence into `shared_preferences` read before `runApp` to eliminate startup theme flicker (Rassul).
8. Stored the authentication token in `flutter_secure_storage` and cleared it on sign-out instead of saving tokens in plain preferences (Rassul).
9. Enforced the duplicate-trip business rule (`DuplicateTripException`) inside `CollectionModel` before dispatching network writes (Rassul).
10. Recorded `savedAt` inside `countries_cache.json` in `v1.0.1` so `StaleBanner` tells travellers how fresh offline data is (Rassul).

## Pre-Release Checklist (14 / 14)

- [x] `applicationId` reverse-domain & final — [`android/app/build.gradle.kts`](android/app/build.gradle.kts) (`kz.rassul.travelplanner`)
- [x] `version` bumped on release — [`pubspec.yaml`](pubspec.yaml) (`1.0.0+1` -> `1.0.1+2`)
- [x] Custom app name & launcher icon — [`AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml) (`Travel Planner`), [`assets/icon/icon.png`](assets/icon/icon.png)
- [x] Splash configured for Android 12+ — [`pubspec.yaml`](pubspec.yaml) (`flutter_native_splash`, [`assets/icon/splash12.png`](assets/icon/splash12.png))
- [x] `flutter analyze`: 0; `dart format`: clean; `flutter test`: green — `27` tests passing
- [x] No `print()`; logs gated by `kDebugMode` — [`lib/core/api/api_client.dart`](lib/core/api/api_client.dart) (`log(..., name: 'api')`)
- [x] No secrets in code or repo; keystore & `key.properties` gitignored — [`.gitignore`](.gitignore), [`docs/keytool_cert.txt`](docs/keytool_cert.txt)
- [x] Minimal permissions & iOS usage strings — [`AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml), [`Info.plist`](ios/Runner/Info.plist)
- [x] HTTPS only in release & 10 s timeout on every request — [`lib/core/api/api_client.dart`](lib/core/api/api_client.dart)
- [x] Release built with `env/prod.json` (`--dart-define-from-file=env/prod.json`)
- [x] `--obfuscate` + `--split-debug-info` symbols archived per version (`releases/1.0.0+1/`, `releases/1.0.1+2/`, gitignored)
- [x] Installed signed `app-arm64-v8a-release.apk` from file on Pixel 7 Android 15 emulator (no physical handset available)
- [x] Verified first launch (`docs/list.png`), cold offline cached launch (`docs/offline.png`), rotation, and denied camera permission flow
- [x] About screen displays `1.0.1`, `release`, `prod`, and hosts without debug host switch (`about_screen.dart` + `about_screen_test.dart`)

## Verification

```text
$ flutter analyze
Analyzing travel-planner...
No issues found! (ran in 12.1s)

$ dart format --output=none --set-exit-if-changed .
Formatted 57 files (0 changed) in 1.08 seconds.

$ flutter test
00:11 +27: All tests passed!

$ ./tool/check_layers.sh
```
(`./tool/check_layers.sh` exited `0` with no output.)
