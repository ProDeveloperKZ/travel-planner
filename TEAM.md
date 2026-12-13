# Team & Architecture Ownership — Travel Planner

Solo Lab 2 submission by **Rassul** (`ProDeveloperKZ` / `coffeeman`, KBTU 2026), built using the feature-branch + Pull Request review workflow.

## Backend Choices & Base URLs

- **Public Catalogue API:** `https://countries.dev` (250 countries, nested `flags`, `currencies`, `languages`, and `maps` JSON objects; endpoints `/countries`, `/name/<query>`, `/region/<region>`, `/alpha/<code>`). Response evidence captured before Dart implementation in [docs/api_verification.md](docs/api_verification.md) and [docs/api_countries.png](docs/api_countries.png).
- **Collection CRUD Backend:** Local mock Node CRUD server ([`mock/server.mjs`](mock/server.mjs) over [`mock/db.json`](mock/db.json)) exposed to the Android emulator at `http://10.0.2.2:3000` (`env/local.json`, debug-only cleartext exception in `android/app/src/debug/AndroidManifest.xml`), supporting `GET /trips`, `GET /trips/:id`, `POST /trips` (201), `PUT /trips/:id` (200), and `DELETE /trips/:id` (200). Production build config (`env/prod.json`) uses HTTPS (`TRIPS_HOST: api.travel-planner.rassul.kz`), and `--dart-define=USE_FAKES=true` runs the full app with zero network.

## Owners

| Area | Folder / Scope | Owner | Reviewer |
| --- | --- | --- | --- |
| Core networking & Env | `lib/core/api/`, `lib/core/env.dart`, `tool/check_layers.sh` | Rassul | Rassul (PR review) |
| Core storage & shared views | `lib/core/storage/`, `lib/core/widgets/`, `lib/core/routes.dart` | Rassul | Rassul (PR review) |
| Countries catalogue | `lib/features/catalogue/` | Rassul | Rassul (PR review) |
| Trips collection & form | `lib/features/collection/` | Rassul | Rassul (PR review) |
| Account, Settings & About | `lib/features/account/`, `lib/app_shell.dart`, `lib/main.dart` | Rassul | Rassul (PR review) |
| Offline test suite & docs | `test/`, `docs/trace.md`, `docs/packages.md` | Rassul | Rassul (PR review) |
| Signing, icons & releases | `android/`, `ios/`, `CHANGELOG.md`, GitHub Releases | Rassul | Rassul (PR review) |

## Workflow

1. Every change is developed on a named `feature/<name>` branch (`feature/core-api`, `feature/catalogue`, `feature/collection`, `feature/auth-settings`, `feature/release`, `feature/v1-0-1-polish`).
2. Before merging into `main`, each branch runs `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `./tool/check_layers.sh`, and `flutter test`.
3. Each PR receives a review comment inspecting edge cases and layer boundaries before merging via GitHub PR.

## Contributions

Output of `git shortlog -sn` prior to the final release PR:

```text
     6  coffeeman
     5  caskash
```

*(Local commits use git author `coffeeman` and GitHub PR merge commits use account `caskash` / `@ProDeveloperKZ` — both belong to Rassul.)*

## Decisions

1. **Solo full-stack split (Rassul):** Every layer from `ApiClient` to `TripFormScreen` and release signing is owned and tested end-to-end by Rassul.
2. **Typed `countries.dev` endpoint (Rassul):** Chose `https://countries.dev` over legacy v3.1 because legacy returned HTTP 301/410 deprecation while `countries.dev` provides the exact nested schema.
3. **Node CRUD mock server in repo (Rassul):** Committed `mock/server.mjs` + `mock/db.json` so `POST/PUT/DELETE /trips` work reproducibly without third-party SaaS expiry.
4. **Abortable 10s `ApiClient` (Rassul):** Used `http.AbortableRequest` + `Completer` in `ApiClient` so `CatalogueDetailScreen` cancels in-flight fetches in `dispose()`.
5. **No `default` in `ApiErrorView` (Rassul):** Exhaustive `switch` over sealed `ApiException` ensures compiler errors if a new exception type is added.
6. **Repository exception boundary (Rassul):** Models fail loudly on wrong JSON types (`Country.fromJson`), while repositories catch `TypeError`/`FormatException` and emit `BadResponseException`.
7. **Timestamped Documents-dir cache (Rassul):** Stored `countries_cache.json` + `savedAt` in `getApplicationDocumentsDirectory()` instead of temp storage so offline data survives restarts.
8. **Strict `context.select` for `TripCountBadge` (Rassul):** Subscribed only to `items.length` so bottom navigation never rebuilds when trip loading spinners change.
