# Vilio Mobile

Vilio Mobile is the Flutter application for the Vilio digital book platform.
The project is currently focused on Android.

## Prerequisites

Install and configure the following before running the application:

- **Flutter SDK** with a bundled Dart SDK compatible with the constraint in
  `pubspec.yaml` (Dart 3.13.7 or later, before Dart 4.0).
- **Android Studio** with the Android SDK and Android toolchain installed.
- **An Android emulator** created in Android Studio, or a physical Android
  device with USB debugging enabled.
- **Git** to clone the repository.

After installing Flutter and Android Studio, check your environment:

```bash
flutter doctor -v
```

Resolve any required Android toolchain issues reported by Flutter Doctor before
continuing.

## Get the project

Clone the repository and move into its directory:

```bash
git clone https://github.com/JosueEtta/vilio-mobile.git
cd vilio-mobile
```

Install the Dart and Flutter dependencies:

```bash
flutter pub get
```

## Run the application

Vilio has separate development and production entry points. Both start the
application through `lib/bootstrap.dart` and use the configuration defined in
`lib/core/config/app_config.dart`.

### Development

The development configuration uses this API base URL by default:

```text
http://10.0.2.2:8000/api/
```

`10.0.2.2` is the Android emulator address for reaching a service running on
your computer. Make sure the Vilio backend is running locally on port
`8000`.

Start an Android emulator, then run the default development entry point:

```bash
flutter run
```

You can also select the development entry point explicitly:

```bash
flutter run -t lib/main_development.dart
```

For a physical Android device, the development API URL must point to an address
the device can reach. Update the development URL in
`lib/core/config/app_config.dart` to your computer's LAN IP address and ensure
the device and computer are on the same network.

### Production

The production entry point reads the API URL from the
`API_BASE_URL` compile-time environment variable. A valid HTTPS URL is
required. The production API domain has not yet been configured in this
repository, so replace the example URL with the deployed Vilio API URL.

Run the production entry point:

```bash
flutter run \
  -t lib/main_production.dart \
  --dart-define=API_BASE_URL=https://your-api-domain/api/
```

Build a release APK:

```bash
flutter build apk --release \
  -t lib/main_production.dart \
  --dart-define=API_BASE_URL=https://your-api-domain/api/
```

The production configuration rejects a missing, invalid, or non-HTTPS API URL.

**Security note:** Do not pass passwords, private keys, or other secrets through
`--dart-define`. Values supplied this way are compiled into the application
and must not be treated as secrets.

## Run quality checks

Run these commands before pushing your changes:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

The formatting command checks formatting without changing files. If it reports
files that need formatting, run `dart format .`, review the changes, and run
the checks again.
