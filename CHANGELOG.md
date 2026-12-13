# Changelog

All notable changes to Travel Planner are documented in this file.

## [1.0.1] - 2026-12-13

- Recorded `savedAt` timestamp inside `CountriesCache` and displayed cache age on `StaleBanner` when offline.
- Added cache-age persistence verification tests and updated documentation with signed release artifacts and verification results.

## [1.0.0] - 2026-12-13

- Implemented feature-first architecture (`core/`, `catalogue/`, `collection/`, `account/`) enforced by `tool/check_layers.sh`.
- Connected Countries Catalogue (`https://countries.dev`) with debounced search, region chips, responsive 600px+ grid, offline disk cache, map links, and mid-flight cancellation.
- Built full Trips CRUD (`GET`, `POST`, `PUT`, `DELETE`) behind `TripRepository` + `FakeTripRepository`, duplicate-trip business rule, unified create/edit form with dirty-only `PopScope`, and `TripCountBadge` using `select`.
- Added secure token sign-in, persistent dark mode, default region preference, camera-permitted profile photo in documents storage, `About` screen, custom compass/globe icon, Android 12+ splash, and signed release builds (`1.0.0+1`).
