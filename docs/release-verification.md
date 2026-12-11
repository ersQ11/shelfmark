# Shelfmark Android release verification

## Release 1.1.1

Verified on 11 December 2026 in a disposable Android 15 ARM64 emulator. The signed APK is `releases/1.1.1/shelfmark-1.1.1-arm64-v8a.apk`. The archive also contains the matching Dart and native symbols, R8 mapping, and SHA-256 checksums. `apksigner` verified signing scheme v2, with the same SHA-256 certificate fingerprint as the 1.1.0 release. Android reports package `kz.adil.shelfmark`, version name `1.1.1` and version code `2003`; split APKs include Flutter's ABI offset.

```sh
flutter build apk --release --split-per-abi --target-platform android-arm64 \
  --obfuscate --split-debug-info=releases/1.1.1/symbols \
  --dart-define-from-file=env/prod.json --dart-define=USE_FAKES=true
```

- Installed signed 1.1.0, signed in, enabled dark mode and upgraded to signed 1.1.1. The new build reopened the catalogue with the session and the theme retained.
- About displayed `1.1.1 (2003)`, `release`, `production`, `offline demo` and `openlibrary.org`. The shelf endpoint was unconfigured in this demo build. [About screenshot](screenshot_about_release.png)
- Denied camera permission and saw the explanation in Settings. Granted permission on the second attempt, accepted a photo of the virtual emulator scene, force-stopped Shelfmark and confirmed that the photo and session survived reopening. Verified landscape on the same emulator.
- Ran 38 offline tests, including duplicate Save taps, small-screen form scrolling with simulated keyboard insets and catalogue and shelf layout at 600 logical pixels with large text. All passed in 6.83 seconds wall time. Analysis was clean, the formatter found no changes in 55 files, and the layer script produced no output.
- Postman returned 200 for [Open Library](postman-openlibrary.png) and for the [disposable shelf server](postman-shelf.png). A separate HTTP run verified create, list, read, edit, delete and 404 after deletion. The fixture was empty again at the end. [Postman collection](shelfmark.postman_collection.json) · [HTTP response samples](api-response-samples.json)

The archived 1.1.1 APK is for offline demonstration. A hosted HTTPS shelf origin and the physical-phone mobile-data run are still open. The signed baseline and final APKs are distributed through [GitHub Releases](https://github.com/ersQ11/shelfmark/releases).

## Release 1.1.0

Verified on 9 December 2026 using a Pixel 7 API 35 emulator with Android 15 and an `arm64-v8a` ABI.

### Live HTTP

- Open Library returned HTTP 200 and 12 results for each of `Jane Austen` and `The Hobbit` using the catalogue request fields, including nested edition metadata.
- A local json-server 0.17.4 processed shelf create (201), list and item reads (200), update (200) and delete (200). The update was written to the JSON database. The deleted item returned 404, and the database ended empty.

### Live Android flow

- The debug APK used `env/local.json`. The emulator's DNS failed to resolve `openlibrary.org`, so a disposable AVD used the IP returned by the host's DNS for that name. The app still used the original HTTPS URL and its normal TLS verification.
- Signed in, opened *Pride and Prejudice* from the Open Library results, and added it to the shelf with a target date and a note. The server returned 201.
- After a cold restart, the shelf showed the stored entry from `GET /shelf` (200). Updated the entry from 0 to 42 pages in the app and verified the saved value in the server's database (200).
- Removed the entry through the app (200). The shelf showed its empty state, the database was empty, and `GET /shelf/1` returned 404.
- The local archive includes screenshots of the created, updated and deleted states. The [CRUD recording](shelfmark-live-crud.mp4) is also available in this documentation folder.

### Signed Android APK

- `kz.adil.shelfmark` 1.1.0, Android version code 2002, ARM64, offline demo. Flutter applies the ABI offset to the build number for split APKs.
- `apksigner verify --verbose --print-certs` verified the v2 signature. The certificate SHA-256 matched [the release certificate](release-certificate.txt).
- ADB installed and launched the APK. Demo sign-in opened the catalogue, and About displayed `1.1.0 (2002)`, `release` and `offline demo`.
- The local archive at `releases/1.1.0` contains the APK, the About screenshot, Dart symbols, native debug symbols, the R8 mapping and `SHA256SUMS`.
- All 34 tests passed with `flutter test --no-pub`. `flutter analyze --no-pub` and `./tool/check_layers.sh` also passed.

Hosted HTTPS shelf verification and testing on a physical Android phone over mobile data remain open.
