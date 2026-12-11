# Shelfmark 1.0.0 Android release verification

The Android demo is configured with `USE_FAKES=true`. It covers sign-in, catalogue search, details, and shelf creation, editing and deletion.

The public catalogue and local shelf API are described in [TEAM.md](../TEAM.md). See the [Postman collection](shelfmark.postman_collection.json) and [captured HTTP responses](api-response-samples.json) for integration evidence. The HTTP responses were captured against the shared Open Library and json-server endpoints.

Verified the signed ARM64 APK with `apksigner`. The certificate matches the final release certificate. Android reports package `kz.adil.shelfmark`, version name `1.0.0` and version code `2001`. The offline suite passed 37 tests, Flutter analysis reported no issues, and the check for layer violations produced no output. The APK and the matching Dart symbols are archived in `releases/1.0.0/`.

A hosted HTTPS shelf endpoint and installation on a physical device over mobile data remain open.
