# Chabarkhi

[![CI](https://github.com/fuzzycloud/chabarkhi/actions/workflows/ci.yml/badge.svg)](https://github.com/fuzzycloud/chabarkhi/actions/workflows/ci.yml)

A quiet, completely local home for notes and checklists. Built with Flutter for Android and iOS.

- Colored paper cards in a lazy masonry grid, with a list view when you want it.
- Notes, checklists, search, pinning, archive, recoverable trash, and permanent deletion.
- Local autosave, save-on-back, background flush, and retry without losing editor text.
- Earlier versions you can preview and restore.
- Light, dark, and device themes; phone and tablet layouts; reduced-motion support.
- Bundled Manrope font, no account, no analytics, no cloud, and no runtime network requests.

The original undeployed prototype is replaced with a fresh schema. There is no legacy migration.

## Run

Use **Flutter 3.50.3 / Dart 3.14.3**, recorded in `.flutter-version`.

```sh
flutter pub get
flutter run
```

The app starts empty. Choose **Explore with sample notes** to try editable examples.

## Verify

```sh
flutter analyze
flutter test
flutter build apk --debug
# Requires macOS and Xcode:
flutter build ios --no-codesign
```

Android builds need an installed Android SDK and JDK 21. iOS targets version 15 or newer. Release signing is configured through private local properties or the `android-release` GitHub environment; release builds fail without those credentials.

To regenerate launcher/launch assets from the shared paper-mark painter:

```sh
flutter test tool/generate_brand_assets_test.dart
```

To render the design previews from widget tests:

```sh
flutter test --dart-define=CAPTURE_DESIGN=true test/app_test.dart
```

Previews: [phone](docs/screenshots/phone.png), [tablet](docs/screenshots/tablet.png), [dark](docs/screenshots/dark.png), [editor](docs/screenshots/editor.png).

## Local event sourcing

The Dart core in `lib/event_sourcing/` follows the explicit stream, aggregate, and optimistic-concurrency approach of our [Katha](https://github.com/manchhq/katha) project. It stays here until real reuse justifies extracting a package. It introduces no Rust bindings, server, or sync.

See [architecture and tradeoffs](docs/architecture.md) and [design decisions](docs/design.md).

## Privacy

Notes and earlier versions live in a private `Chabarkhi/notes.db` SQLite file under the app documents directory. Android release builds request no internet permission. Automatic backup and device transfer are excluded using [Android backup rules](https://developer.android.com/identity/data/autobackup). iOS excludes the private storage folder using [Apple's backup-exclusion flag](https://developer.apple.com/documentation/foundation/urlresourcevalues/isexcludedfrombackup), checked before the database opens.

Permanent deletion purges the note's event stream and read model. SQLite secure-delete is enabled. This is logical application deletion, not a guarantee of forensic erasure from flash storage or previously made device copies. The app relies on OS sandboxing and device protection; it does not add application-level encryption. Uninstalling removes the notes, and there is no cloud recovery.

Manrope is bundled under the [SIL Open Font License](assets/fonts/OFL.txt).

## Releases, reports, and colophon

- [Signed APK releases and one-time signing setup](docs/releases.md)
- [CI, coverage, JUnit, and downloadable reports](docs/quality.md)
- [Colophon source](docs/site/colophon/index.html)

CI enforces an 80% app line-coverage floor and uploads HTML coverage, JUnit, raw test events, logs, and design previews. Version tags publish signed APKs, checksums, signer fingerprints, and reports to GitHub Releases. Manual release runs produce artifacts only. Configure the four signing secrets and enable GitHub Pages as described in the release guide before the first hosted run.

The static documentation site's expected URL after deployment is [fuzzycloud.github.io/chabarkhi](https://fuzzycloud.github.io/chabarkhi/), with its story and credits under `/colophon/`. It is independent of the offline app.
