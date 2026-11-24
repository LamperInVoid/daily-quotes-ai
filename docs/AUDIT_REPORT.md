# Audit report

24 November 2026. Reviewed package.json, pubspec.yaml, Firestore rules and callable configuration.

- Firebase Functions targets Node 22. The five dependency-free logic tests passed under installed Node 24.18.0. App compilation and backend runtime behavior remain unverified under the target tools.
- Public release blockers include emulator negative tests for cross-user access, callable concurrency and provider failure, and review of moderation and an aggregate generation cost cap. The existing per-account quota limits only an individual account.
- Firebase dependencies, lockfiles, package advisories and licenses need review after resolution. SDK downloads and npm/pub installs await approval. No Firebase login or provider credentials are needed for the proposed demo-mode acceptance path.
- npm audit --omit=dev initially reported eight moderate findings. Upgrading Firebase Admin to 14.5.1 and Functions to 7.4.0 on Node 22 cleared the production audit. The npm lockfile preserves the resolved graph.
- Installed direct server dependency licenses: Firebase Admin Apache-2.0 and Firebase Functions MIT.
- Reviewed the bundled licenses of the locked FlutterFire and Material UI application dependencies. Flutter pub get resolved the lockfile from pub.dev.
- The Android debug build passed. Flutter warns that the current cloud_functions Android plugin still applies the Kotlin Gradle Plugin, a future Flutter compatibility risk. Production moderation, aggregate spend limits and App Check remain open.
