# Vilio Android App Links

This folder contains the Digital Asset Links file required for verified Android App Links.

## Before hosting

1. Build/install the Android app using the signing certificate you intend to test.
2. Get that certificate's **SHA-256** fingerprint (not SHA-1).
3. Open `.well-known/assetlinks.json` and replace `REPLACE_WITH_YOUR_SHA256_FINGERPRINT` with the full colon-separated SHA-256 fingerprint. Keep the value inside the JSON string and do not include the `SHA256:` label.
4. Host the contents of this folder at the root of your HTTPS domain so the file is publicly available at:

   `https://YOUR_DOMAIN/.well-known/assetlinks.json`

   The response must be served over HTTPS and return the JSON file directly (not an HTML page or redirect).

## Important

- Android package/application ID: `com.vilio.app`.
- Use the fingerprint for the exact certificate that signs the installed APK. A locally installed debug build uses the debug certificate. A Play-distributed release normally uses the **App signing key certificate** fingerprint from Play Console.
- If both debug and Play-signed builds must be verified on the same domain, add both SHA-256 fingerprints as separate strings in `sha256_cert_fingerprints`.
- After choosing the hosting domain, add an HTTPS App Links intent filter for that exact host to `android/app/src/main/AndroidManifest.xml`. Do not use a placeholder host.
- The file alone does not make email verification work end-to-end: the app must receive the incoming verification URL and pass its token to the backend verification endpoint.
