# Women & Child Safety

An offline-first Flutter app for learning about body boundaries, personal
safety, trusted adults, and supportive help-seeking.

## Run the app

The Flutter project is in [`Source-Code/`](./Source-Code/). Install Flutter and
the Android SDK, then run from that folder:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

See [`Source-Code/README.md`](./Source-Code/README.md) for features, local data
and privacy details, package ID, build instructions, and known limitations.

## Repository folders

- `Source-Code/` — Flutter app, tests, and offline learning content.
- `assets/screenshots/` — real app screenshots when available.
- `apk/` — generated Android APKs when a build succeeds; currently no APK is
  checked in.
- `setup/` — template and repository workflow materials.
- `IMPLEMENTATION_PLAN.md` — requirements, architecture, milestones, and risks.

The app has no account, backend, analytics, advertising, or location tracking.
Safety content is general and should be reviewed for its intended age group
and launch region before release.
