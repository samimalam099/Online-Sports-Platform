# Flutter Test Failure Register

**Baseline:** `204 passed, 91 failed` across `flutter test`  
**Targeted Deterministic Regression Suite:** `7/7 passed` (`router_rbac_and_search_test.dart`, `widget_test.dart`, `env_config_test.dart`)  
**Flutter Static Analysis (`flutter analyze --no-pub`):** `0` compile-time errors; `1,967` pre-existing `info`/`warning` lints.

---

## Classification Summary

| Category | Count | Root Cause | Affected Suites / Examples | Action |
| :--- | :---: | :--- | :--- | :--- |
| **Obsolete Mock Expectations** | ~84 | Legacy unit tests in `test/features/*` assert hardcoded seed/mock items (e.g., `TournamentRepository` returning `>= 3` items, `AcademyRepository` returning pre-populated mock lists, `AdminDashboardPage` metric text) after production repositories were switched to real backend API calls that return empty lists without a live backend. | `test/features/tournaments/tournament_search_and_filter_test.dart`, `tournament_level_and_scoring_test.dart`, `test/features/academies/*`, `test/features/marketplace/*`, `test/core/localization/app_language_and_localization_test.dart:230` | Update tests to inject deterministic mock/stub API responses rather than relying on removed in-memory seed data. |
| **Network-Dependent Test** | ~7 | `live_backend_connection_test.dart` and `directions_service_test.dart` attempt live HTTP connections to `localhost` / `api.playxera.in` / `pub.dev` when no server or external DNS is available. | `test/core/network/live_backend_connection_test.dart`, `test/core/maps/directions_service_test.dart` | Separate into `integration_test/` or inject `MockClient` / `Dio` adapter for deterministic unit runs. |
| **Genuine Application Defects** | 0 remaining | Compile errors in `app_feature_routes.dart`, `checkout_address_section.dart`, `app_router.dart`, and `universal_search_page.dart` were fixed and verified (`0` analyzer errors). | Fixed in commits `d1a9804c`, `d7fd4a8b`, `1d844c2c`. | **FIXED AND VERIFIED** |
