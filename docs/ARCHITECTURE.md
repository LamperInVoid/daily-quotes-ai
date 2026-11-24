# Architecture
Flutter UI -> Firebase Auth -> callable dailyQuote -> Firestore cache/quota transaction -> OpenRouter -> cached quote. Favorites are stored under users/{uid}/favorites/{id}, with owner-only rules. Server collections deny all direct client access. Local fallback requires no credentials. UTC day boundaries are intentional; local-day scheduling is future work.

Offline preview uses local quotes. Firebase authorization and callable behavior require separate emulator tests with a demo project and simulated provider responses.
- The emulator integration script starts a loopback fake provider. The callable selects it only when running in the Functions emulator for a demo project with the test flag.

The Android scaffold and launcher artwork came from Flutter 3.50.1 project templates. The Flutter authors' license is preserved in FLUTTER-LICENSE.txt.
