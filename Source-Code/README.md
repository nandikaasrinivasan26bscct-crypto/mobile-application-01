# Women & Child Safety

An offline-first Flutter learning app with child-friendly stories and quizzes,
trusted-adult information, parent guidance, and always-available safety help.

## Requirements and setup

- Flutter stable with Dart SDK `^3.14.4`
- Android SDK and a Java 17-compatible runtime for Android builds
- From this directory, run:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Build Android packages from this directory:

```powershell
flutter build apk --debug
flutter build apk --release
```

The Android package ID is `com.safetylearning.app`. Configure production signing
before distributing a release APK; the current Gradle release variant uses the
debug signing configuration.

## Features

- Bundled story and quiz content at `assets/content/`; no network is needed to
  read or complete activities.
- Learning progress stores completed story, quiz, and topic IDs locally.
- Trusted-adult names, relationships, and optional contact details use
  `flutter_secure_storage`. Contact details are not displayed in the
  child-facing list.
- Parent access uses a locally stored, salted PBKDF2 verifier and protects
  editing and parent settings. It is a local friction barrier, not device
  security.
- Safety Help stays accessible without parent access.

## Local data and privacy

No account, server, analytics, advertising, location, child profile, or answer
history is used. Progress uses `shared_preferences`; trusted-adult records and
the parent-access verifier use secure device storage. Android backup is
disabled for the app. Parent Settings provides separate actions to clear
progress or delete trusted-adult details; both ask for confirmation.

Progress and trusted-adult records are schema-versioned. Older story progress
and trusted-adult records are migrated when recognized. Invalid or unsupported
data is reported in the UI and is not silently replaced. Storage errors can
prevent a completion or edit from being saved; retry after resolving device
storage issues.

## Project layout

```text
lib/app/                 App root, navigation shell, and design theme
lib/core/storage/        Secure-store adapter
lib/core/widgets/        Shared accessible UI components
lib/features/home/       Dashboard, progress, and next activity
lib/features/learning/   Bundled story and quiz models, content, and flows
lib/features/parent/     Parent access, guide, and protected data settings
lib/features/progress/   Versioned local learning progress
lib/features/safety_help/ Always-accessible safety guidance
lib/features/trusted_adults/ Secure local adult records and parent editor
assets/content/          Offline story and quiz JSON
test/                    Widget and local-data tests
```

## Safety and release limitations

The stories and parent guidance use general, supportive language and do not
name a local emergency number. Have safeguarding content reviewed for the
intended age group and launch region before release. The story pages currently
provide illustration guidance with a bundled icon fallback; finished,
age-appropriate artwork still needs to be added. A production signing key and
on-device Android visual/accessibility review are also required before release.
