# Chabarkhi

A local notes and todo app for Android and iOS. Notes are stored in SQLite on the device.

## Development

Use **Flutter 3.50.3 / Dart 3.14.3** (stable). The Flutter version is recorded in `.flutter-version`.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Android builds require the Android SDK, accepted SDK licenses, and JDK 21. iOS builds require macOS and Xcode; the current project targets iOS 15 or newer.

```sh
flutter build apk --debug
# On macOS:
flutter build ios --no-codesign
```

The upgrade retains the `com.example.chabarkhi` app identifier, the documents-directory `chabarkhi.db` file, and the original `todo` table. It does not reset existing notes. The database test checks original-schema compatibility, persistence, and CRUD.

The SDK migration follows [Flutter's standalone Material migration](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui) and uses freshly generated Android/iOS platform scaffolding. Android release signing still needs a distribution signing configuration before publishing.
