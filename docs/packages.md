# Package Evaluation (`pubspec.yaml` Direct Dependencies)

All dependencies were vetted against `pub.dev` (publisher, release date, supported platforms, pub points, and dependency footprint) and pinned via committed `pubspec.lock`.

| Package | Version | Publisher | Published | Platforms | Points | Deps | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `http` | `1.7.0` | `dart.dev` | 2026-12-10 | Android, iOS, macOS, Windows, Linux, Web | 160/160 | 4 | Official Dart team HTTP client; minimal dependencies and clean `AbortableRequest` + `MockClient` test support make it ideal for `core/api`. |
| `provider` | `6.1.6` | `dash-overflow.net` | 2026-12-10 | Android, iOS, macOS, Windows, Linux, Web | 160/160 | 3 | Lightweight Flutter Favorite wrapper over `InheritedWidget` supporting `watch`, `read`, and `select` across our three feature models. |
| `shared_preferences` | `2.5.6` | `flutter.dev` | 2026-10-05 | Android, iOS, macOS, Windows, Linux, Web | 160/160 | 7 | First-party Flutter plugin ideal for preloading non-sensitive theme, default region, and avatar path settings before `runApp`. |
| `flutter_secure_storage` | `11.2.0` | `steenbakker.dev` | 2026-09-16 | Android, iOS, macOS, Windows, Linux, Web | 160/160 | 7 | De-facto standard encrypted Keystore/Keychain storage for persisting the authentication token safely across restarts. |
| `path_provider` | `2.1.6` | `flutter.dev` | 2026-06-15 | Android, iOS, macOS, Windows, Linux | 160/160 | 6 | Official Flutter plugin giving stable `getApplicationDocumentsDirectory()` paths for the offline country cache and profile photo. |
| `image_picker` | `1.2.4` | `flutter.dev` | 2026-10-06 | Android, iOS, macOS, Windows, Linux, Web | 160/160 | 8 | First-party camera and Photo Picker wrapper that integrates cleanly behind runtime `permission_handler` checks. |
| `permission_handler` | `13.1.1` | `baseflow.com` | 2026-12-07 | Android, iOS, Windows, Web | 160/160 | 7 | Well-maintained cross-platform permission library exposing `denied`, `permanentlyDenied`, and `openAppSettings()` cleanly. |
| `url_launcher` | `6.3.3` | `flutter.dev` | 2026-10-02 | Android, iOS, macOS, Windows, Linux, Web | 160/160 | 8 | Official Flutter plugin for opening external country map links safely while checking the returned `bool`. |
| `package_info_plus` | `10.2.2` | `fluttercommunity.dev` | 2026-10-01 | Android, iOS, macOS, Windows, Linux, Web | 150/160 | 10 | Flutter Community Plus package used on the `About` screen to read the compiled `version` and `buildNumber`. |
| `cupertino_icons` | `1.0.9` | `flutter.dev` | — | Android, iOS, macOS, Windows, Linux, Web | — | 0 | Default Flutter iOS icon font included with the template for Cupertino icon fallback. |
| `flutter_launcher_icons` *(dev)* | `0.14.4` | `fluttercommunity.dev` | 2025-06-10 | Build-time CLI | 150/160 | 7 | Standard build-time generator producing adaptive Android mipmaps and iOS AppIcon sets without shipping runtime code. |
| `flutter_native_splash` *(dev)* | `2.4.8` | `jonhanson.net` | 2026-05-29 | Build-time CLI | 160/160 | 11 | Widely used build-time generator that configures Android 12+ `styles.xml` and iOS launch storyboards before Flutter draws frame 1. |
