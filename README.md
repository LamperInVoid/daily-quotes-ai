# My Daily Quotes
Fresh reconstruction of a Flutter quote app. Offline preview, categories, email authentication, cloud favorites and server-side OpenRouter generation. Offline favorites are session-only. Daily AI quotes are shared per category per UTC day, fetched on demand. No notification scheduler or translations yet.

## Local setup
Use Flutter 3.47 or later with its bundled Dart. The Android scaffold is included. Run `flutter pub get`, `flutter analyze`, `flutter test` and `flutter build apk --debug`. Offline preview works with the placeholder Firebase configuration. iOS development requires macOS, Xcode and an iOS scaffold.

## Firebase setup
Create a development project, enable email/password auth and Firestore. Run `firebase login`, `firebase use --add`, `flutterfire configure`. In functions run `npm install` and `npm test`. Set the secret using `firebase functions:secrets:set OPENROUTER_API_KEY`. Set OPENROUTER_MODEL in functions/.env locally or at deployment prompt to a currently available model ID; free models are not guaranteed. Test rules and callable with emulators before approved deployment (`firebase deploy --only firestore:rules,functions`). Functions deployment may require Blaze billing. Never commit credentials. Configure budget alerts, provider spending limits and App Check before public release.

## Limitations
The backend has emulator integration tests. The Flutter client uses offline preview unless Firebase options are configured. AI output validation currently checks type and length. Production use still requires content moderation and an aggregate spending cap beyond the four generation attempts per account per UTC day. Failed generation locks expire after 90 seconds. Favorites can duplicate. Monetization, localization, notifications and store release remain open.

## Isolated Windows validation

Use an official portable Node 22 Windows ZIP in a user-local tools directory. Verify the ZIP against the release SHASUMS256 manifest and prepend its directory to PATH only in the test shell so npm and Firebase subprocesses use Node 22. Verify node --version and npm.cmd --version in that shell.

Use a stable Flutter SDK with its bundled Dart matching pubspec.yaml, Android SDK command-line tools/platform-tools/build-tools and a compatible JDK. Verify with flutter doctor -v. Use an isolated Firebase CLI and Java 21 for Auth, Firestore and Functions emulator validation. FlutterFire CLI is needed for authorized cloud configuration. Use a demo project ID and mocked OpenRouter for local emulator tests.

## Run the Firebase integration suite locally

From the project root in a shell with Node 22, Java 21 and the Firebase CLI, create ignored files functions/.secret.local and functions/.env.local with OPENROUTER_API_KEY=emulator-placeholder and OPENROUTER_MODEL=emulator-placeholder respectively. Set QUOTES_TEST_PROVIDER=loopback, GCLOUD_PROJECT=demo-daily-quotes and FUNCTIONS_DISCOVERY_TIMEOUT=60 in that shell, then run:

```powershell
firebase emulators:exec --only auth,firestore,functions --project demo-daily-quotes 'node functions/integration/quotes.emulator.cjs'
```

The integration script uses loopback services and a fake quote provider. It tests owner-only favorites, cache isolation, authentication, daily quota, shared-cache concurrency, provider failure and timeout.

## License

Project code uses MIT. Flutter Android template materials retain the Flutter license in docs/FLUTTER-LICENSE.txt.
