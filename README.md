# Shelfmark

Shelfmark helps students find a book in Open Library and track their reading progress on a personal shelf.

| Sign in | Browse | Book details | My shelf |
| --- | --- | --- | --- |
| ![Login](docs/screenshot_login.png) | ![Catalogue](docs/screenshot_catalogue.png) | ![Book detail](docs/screenshot_book.png) | ![Reading shelf](docs/screenshot_shelf.png) |

[Main flow recording (2:02)](docs/shelfmark-live-crud.mp4) · [Release About screenshot](docs/screenshot_about_release.png)

## Run

With Flutter and an Android device or emulator available, run from this directory.

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

The demo signs in with `reader@example.com` and `shelfmark`. Browse a title, tap **Add to shelf**, choose a target date and save. On the Shelf tab, tap a book to edit or use its menu to remove it. Demo shelf data resets when the process restarts. The session and settings persist.

To test the live catalogue and persistent CRUD on the Android emulator, start json-server on your computer and run the debug client in a second terminal. Run the first command once to create a local working copy of the fixture.

```sh
cp -n mock/db.json mock/db.local.json
npx --yes json-server@0.17.4 --watch mock/db.local.json --host 127.0.0.1 --port 3000
flutter run --dart-define-from-file=env/local.json
```

The hosted release uses `env/prod.json` plus `--dart-define=SHELF_ORIGIN=https://<your-host>`. The server needs a persistent JSON array resource at `/shelf`, accepting the CRUD methods in [TEAM.md](TEAM.md). Use a private test endpoint and demo data. The in-app login is a local demo login.

The [Postman collection](docs/shelfmark.postman_collection.json) runs the catalogue query and shelf CRUD against a disposable fixture. See the [Open Library Postman response](docs/postman-openlibrary.png), the [shelf Postman response](docs/postman-shelf.png) and the [captured CRUD response samples](docs/api-response-samples.json), including the 404 after deletion.

## Architecture

1. `main.dart` configures repositories, secure storage and preferences before opening the UI.
2. `core/api` sends HTTP requests, applies timeouts and maps errors to sealed exceptions.
3. Catalogue, shelf and account features own their data and ChangeNotifiers.
4. Widgets consume provider state and use shared loading, error, empty and data views.
5. The catalogue cache and profile photo use the app documents directory.

## Checks

There are 38 offline tests, including eleven widget tests. The verification run on 11 December 2026 finished in 6.83 seconds wall time. See the [Android release verification](docs/release-verification.md) for the live HTTP and device checks.

```sh
flutter analyze --no-pub
dart format --output=none --set-exit-if-changed .
./tool/check_layers.sh
flutter test --no-pub
```

`flutter analyze` reported no issues. The formatter checked 55 files with zero changes. The layer check produced no output. All 38 tests passed.

## Build a signed Android release

Use an ignored `android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` for your release keystore. This checkout has a local signing configuration. Keep the key and passwords private.

```sh
flutter build apk --release --split-per-abi --target-platform android-arm64 \
  --obfuscate --split-debug-info=releases/1.1.1/symbols \
  --dart-define-from-file=env/prod.json \
  --dart-define=SHELF_ORIGIN=https://YOUR-HTTPS-MOCK
```

For the offline APK, omit `SHELF_ORIGIN` and add `--dart-define=USE_FAKES=true`. The APK output is `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.

### Pre-release checklist

#### Identity and version

- [x] Final reverse-domain application ID and bundle ID are configured. See [Android Gradle](android/app/build.gradle.kts) and the [Xcode project](ios/Runner.xcodeproj/project.pbxproj).
- [x] The version name and build number are bumped to `1.1.1+3`. See [pubspec.yaml](pubspec.yaml) and [CHANGELOG.md](CHANGELOG.md).
- [x] The display name and adaptive icon are Shelfmark. See [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) and [the adaptive icon](android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml).
- [x] The Android 12+ splash uses the platform theme. See [styles.xml](android/app/src/main/res/values-v31/styles.xml).

#### Code and config

- [x] Flutter analysis, formatting, offline tests and the layer check pass. See [Checks](#checks).
- [x] The app uses no `print()` calls. Request, parsing and cache diagnostics are gated on `kDebugMode`.
- [x] The working tree excludes signing keys, signing properties, and local secret config. See [.gitignore](.gitignore). The submission repository history still needs verification when published.
- [x] Android declares only Internet and camera permissions, and iOS includes its camera usage description. See [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) and [Info.plist](ios/Runner/Info.plist).
- [x] Release network requests use HTTPS and the client has a ten-second timeout. The local emulator HTTP exception is debug-only. See [main.dart](lib/main.dart) and [ApiClient](lib/core/api/api_client.dart).

#### Build and test

- [x] The release uses production Dart defines from [env/prod.json](env/prod.json). The archived signed APK has offline demo data enabled.
- [x] Obfuscation and split debug info were used. The matching symbols and hashes are saved with both available signed builds. See [release verification](docs/release-verification.md).
- [ ] Install the published APK from a file and verify it on a physical phone using mobile data.
- [ ] Repeat first launch, an offline launch, camera refusal and rotation on the physical phone. The emulator and widget checks are documented separately.
- [x] The installed release About screen shows version, mode, environment and host. See [screenshot_about_release.png](docs/screenshot_about_release.png).

Signed Android packages for the baseline and the final build are distributed through [GitHub Releases](https://github.com/ersQ11/shelfmark/releases). The hosted HTTPS shelf endpoint and the physical-phone run remain open.

| Team member | Areas |
| --- | --- |
| Adil Tusipov | Catalogue, shelf, account, shared code and release configuration |

## Decisions

1. Adil Tusipov chose Open Library for catalogue data and nested edition metadata.
2. Adil Tusipov chose API-side search and paging to limit transferred results.
3. Adil Tusipov added a 350 ms debounce and a request ID to handle rapid query changes.
4. Adil Tusipov stored the original query and timestamp with the last good catalogue page.
5. Adil Tusipov saved a book title snapshot so shelf entries remain readable when the corresponding catalogue book is unavailable.
6. Adil Tusipov used secure storage for the session and preferences for theme, the default shelf filter and the photo path.
7. Adil Tusipov kept the public catalogue requests free of session authorization headers.
8. Adil Tusipov added deterministic fake repositories for the offline demo and local regression tests.

[Team and endpoints](TEAM.md) · [Proposal](PROPOSAL.md) · [Full decision log](docs/decisions.md) · [Dependencies](docs/packages.md)
