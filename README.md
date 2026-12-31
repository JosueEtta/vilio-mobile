# Vilio Mobile

Vilio is the Flutter application for the Vilio digital book platform. It supports
Android and Flutter Web.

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
flutter pub get
```

## Run the application

Vilio has separate development and production entry points. Both start the
application through `lib/bootstrap.dart` and use the configuration defined in
`lib/core/config/app_config.dart`.

### Development on Flutter Web

The default development API URL is `http://127.0.0.1:8000/api/`. Start Django
from `backend/` in a terminal:

```bash
python manage.py runserver 127.0.0.1:8000
```

Then start the web app from `frontend/` on the CORS-enabled local origin:

```bash
flutter run -d chrome -t lib/main_development.dart \
  --web-hostname localhost --web-port 5000
```

Django must have `http://localhost:5000` and `http://127.0.0.1:5000` in
`DJANGO_CORS_ALLOWED_ORIGINS`. The same origins belong in
`DJANGO_CSRF_TRUSTED_ORIGINS` when browser requests use CSRF protection. Both
settings are read from `backend/.env`.

Override the API address for a different backend host or port with
`--dart-define=DEV_API_BASE_URL=http://host:port/api/`.

### Development on an Android emulator

Use the Android emulator host alias as the API URL:

```text
http://10.0.2.2:8000/api/
```

This special address lets the Android emulator reach a backend running on your
computer. Start the backend, then run:

```bash
flutter run -t lib/main_development.dart \
  --dart-define=DEV_API_BASE_URL=http://10.0.2.2:8000/api/
```

### Development on a physical Android device

The phone and computer must be connected to the same Wi-Fi network.

1. Find your computer's LAN IPv4 address. On Ubuntu, run:

   ```bash
   hostname -I
   ```

   Use the address belonging to the Wi-Fi network, not `127.0.0.1` or a
   Docker/virtual-machine interface.

2. In the backend project's local `.env`, add that IP to
   `DJANGO_ALLOWED_HOSTS`. For example, if the computer's address is
   `192.168.1.10`:

   ```env
   DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,192.168.1.10
   ```

3. Start Django so it listens on the network interface:

   ```bash
   python manage.py runserver 0.0.0.0:8000
   ```

4. From the mobile project directory, run the app with the same computer IP:

   ```bash
   flutter run -t lib/main_development.dart \
     --dart-define=DEV_API_BASE_URL=http://192.168.1.10:8000/api/
   ```

   Replace `192.168.1.10` in both places with your actual computer Wi-Fi IP.

5. If Ubuntu's firewall is enabled, allow TCP port 8000 on your trusted local
   network. Do not expose the Django development server to the public internet.

The development URL can be changed at launch with `DEV_API_BASE_URL`, so you
do not need to edit Dart source when switching between the emulator and phone.
The emulator default remains `10.0.2.2`.

**Local HTTP note:** Android permits cleartext HTTP only in the debug build
configuration for local-device testing. Release builds do not receive this
debug-only permission; deployed APIs must use HTTPS.

### Production

The production entry point reads the API URL from the
`API_BASE_URL` compile-time environment variable. A valid HTTPS URL is
required. Replace the example URL with the deployed Vilio API URL.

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
