# Vilio Mobile

Vilio Mobile is the Flutter-powered Android application for the Vilio digital
book platform.

## Requirements

- Flutter SDK (compatible with the Dart SDK constraint in `pubspec.yaml`)
- Android Studio or another configured Android toolchain
- An Android emulator or physical Android device

## Setup

Clone the repository and enter the project directory:

```bash
git clone https://github.com/JosueEtta/vilio-mobile.git
cd vilio-mobile
flutter pub get
```

## Environments

The app has separate development and production entry points. Both use the
shared startup function in `lib/bootstrap.dart` and the configuration model
in `lib/core/config/app_config.dart`.

### Development

The development configuration currently uses
`http://10.0.2.2:8000/api/`. This address reaches the host machine's local
server from the standard Android emulator. For a physical device, change the
development URL to the development server's LAN address when needed.

Run the default development entry point:

```bash
flutter run
```

Or select it explicitly:

```bash
flutter run -t lib/main_development.dart
```

### Production

Production requires an HTTPS API URL supplied at build/run time. The real
production API domain has not been configured in this repository; replace the
example value below with the deployed Vilio API URL.

Run the production entry point:

```bash
flutter run \
  -t lib/main_production.dart \
  --dart-define=API_BASE_URL=https://your-api-domain/api/
```

Build a production APK:

```bash
flutter build apk --release \
  -t lib/main_production.dart \
  --dart-define=API_BASE_URL=https://your-api-domain/api/
```

The production configuration rejects a missing, invalid, or non-HTTPS API URL.
Do not put passwords, private keys, or other secrets in `--dart-define`;
values passed this way are compiled into the application and are not secret.

## Quality checks

Run these commands before pushing changes:

```bash
flutter pub get
flutter analyze
flutter test
```
