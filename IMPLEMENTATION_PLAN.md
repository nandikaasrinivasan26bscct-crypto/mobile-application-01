# Women & Child Safety App — Implementation Plan

## Goal

Build an Android-first Flutter learning app that helps young children learn about
personal boundaries through short stories, quizzes, trusted-adult guidance, and
clear safety-help instructions. Parents can manage trusted-adult information
and read supportive guidance. Core learning and help must work offline; personal
information stays on the device.

The app must be reassuring and educational rather than frightening or diagnostic.
It must never blame a child, promise confidentiality, or present emergency help
as something the app can request automatically.

## Functional requirements

### Stories

- Show a browsable library of short, age-appropriate stories.
- Organize stories by topic and provide clear title, short description, estimated
  reading time, completion state, and a text alternative for each illustration.
- Open a story in a page-by-page reader with Previous, Next, and Finish actions.
- Preserve progress between app sessions.
- Mark a story complete only after the learner reaches the final page and confirms
  the closing reflection.
- Handle missing artwork, malformed content, and empty/corrupt story data with
  a recoverable, non-alarming message.

### Safety Lessons

- Present a concise lesson or concept tied to each learning topic.
- Cover topics such as body boundaries, recognizing uncomfortable feelings,
  saying no and moving away, speaking to a trusted adult, and knowing that a
  child is never responsible for someone else's unsafe behavior.
- Use short sentences, supportive language, one main idea per screen, and an
  explicit return path to the Help area.
- Allow lessons to launch a related quiz or story rather than requiring navigation
  through a nested menu.

### Quizzes

- Use one question at a time with large answer controls.
- Support text choices and optional picture choices with text alternatives.
- Show kind, immediate feedback that explains the safety concept without
  identifying the learner or saying they got it wrong.
- Allow retry after an incorrect answer.
- Track quiz completion and the number of completed attempts without storing
  personal answers or profiles.
- Prevent an answer from changing after submission and provide an explicit
  Next/Finish action.

### Trusted Adults

- Show a child-facing list of people or safe roles the child may contact.
- Include a display name or descriptive label and relationship.
- Explain that if one trusted adult is unavailable or does not help, the child
  should move to safety and seek another safe adult.
- Protect editing behind parent access.
- Use an empty state before any trusted adults are configured.
- Never place the app into a call or send a message automatically.

### Parent Guide

- Keep parent-only navigation and editing behind a locally protected verifier.
- Offer practical, supportive guidance for listening, believing disclosures,
  avoiding repeated questioning, and seeking appropriate professional or local
  safeguarding help.
- Make clear that the app does not replace emergency services or trained local
  safeguarding professionals.
- Explain local data storage and the supported reset behavior.
- Keep safety help accessible to the child outside the parent gate.

## Screen inventory

| Screen | Required behavior |
|---|---|
| Onboarding/first-run | Briefly explain what the app teaches, that learning is offline, and that child details are not collected. |
| Home | Welcome, next recommended activity, recent progress, and an always-visible Safety Help entry. |
| Learn | List Safety Lessons, Stories, and Quizzes with topic filters and completion states. |
| Lesson detail | Present one or more short lesson cards with optional picture and return/continue actions. |
| Story library | Browse/filter bundled stories and show completion states. |
| Story reader | Read one illustrated page at a time, move backward/forward, and finish. |
| Quiz | Answer one question at a time, receive kind feedback, retry, and finish. |
| Trusted Adults | Child-safe display of configured trusted adults and a parent-only entry. |
| Parent access | Enter the local verifier and explain reset consequences. |
| Trusted Adult editor | Parent-only add, edit, reorder, and remove trusted-adult records. |
| Parent guide | Read concise response and safeguarding guidance. |
| Safety Help | Always accessible guidance to move to safety and seek help. |
| Settings/about | Theme choice if supported, local-data reset, data explanation, and app/version details. |

## Navigation

- Use bottom navigation for Home, Learn, Trusted Adults, and Safety Help.
- Keep Safety Help outside the parent gate and include a prominent Help action
  on lesson, story, quiz, and first-run surfaces.
- Use a stack navigator for detail screens, with a clear back affordance and
  Android system Back compatibility.
- Deep navigation should return to a sensible parent screen rather than closing
  the app unexpectedly.
- Link the Parent Guide and Trusted Adult editor from a parent access entry,
  separate from the child-facing trusted-adult screen.

## Screens and navigation

| Screen | Purpose |
|---|---|
| Home | Welcome the child, show gentle learning progress, and suggest the next activity. |
| Learn | Browse stories and quizzes, with completion states and clear empty/error states. |
| Story reader | Read one illustrated page at a time, move backward or forward, and finish a story. |
| Quiz | Answer multiple-choice and picture-supported questions, receive kind explanations, and retry. |
| Trusted adults | Let children see their trusted adults and remind them they can ask another safe adult for help. |
| Parent access | Gate parent-only actions; allow a parent to manage the trusted-adult list. |
| Parent guide | Offer simple conversation tips and supportive responses to disclosures. |
| Safety help | Explain how to move to a safe place and seek help from a trusted adult or local emergency service. |

**Bottom navigation:** Home, Learn, Trusted Adults, and Help. The Parent Guide
and trusted-adult editing are reached from parent-only entry points; the safety
help screen remains available without a parent gate.

## Architecture and project structure

Use Flutter/Dart with Material 3 and a small, feature-oriented structure:

```text
lib/
  app/
    app.dart           root widget
    router.dart        named routes and navigation
    theme.dart         light/dark Material 3 themes
  core/
    l10n/              localizable UI strings
    models/            shared immutable value types
    storage/           typed repository contracts and adapters
    widgets/           reusable buttons, cards, states, and accessibility helpers
  features/
    home/              dashboard and next-activity suggestion
    learning/
      lesson/          lesson models, content, and lesson screen
      story/           story models, library, reader, repository
      quiz/            quiz models, engine, question and feedback UI
    progress/          local progress model and repository
    trusted_adults/    adult records, display, and parent-only editing
    parent/            parent access and parent guide
    safety_help/       always-accessible safety guidance
    onboarding/        first-run explanation
    settings/          local data/reset and app information
```

Keep content and persistence behind typed repositories so screens do not depend
on storage details. Prefer Flutter SDK capabilities and the existing project
setup; add packages only where needed for local storage or secure local secrets.
No account, backend, analytics, advertising, location, or network service is
part of this plan.

Use immutable data models and a small state-management approach consistent with
the Flutter SDK and existing project setup. Screens should render loading, empty,
error, and loaded states and should not query storage directly.

## Offline content and asset structure

Bundle learning content and illustrations with the application:

```text
Source-Code/assets/
  content/
    lessons.json
    stories.json
    quizzes.json
  images/
    stories/
    quizzes/
    lessons/
```

- Version the JSON format and validate required fields and stable IDs at startup.
- Keep a single source of truth for topic IDs and activity IDs.
- Use relative asset paths and declare directories/files in `pubspec.yaml`.
- Package every Help/Lesson/Story/Quiz screen so it works without a network
  connection.
- Do not fetch user-created trusted-adult records or verification material from
  a backend.

## Data model and offline storage

- **Story:** stable ID, title, short description, topic, ordered pages, optional
  bundled illustration references, learning takeaway, and reflection question.
- **Safety Lesson:** stable ID, title, short description, topic, ordered content
  blocks, optional illustration, linked story/quiz IDs, and completion state.
- **Quiz:** stable ID, topic, ordered questions, answer choices, correct-choice
  key, and child-friendly explanation. Picture questions reference bundled
  artwork and retain text alternatives.
- **Progress:** completed story IDs, completed quiz IDs, explored topic IDs,
  and an update timestamp. Lesson completion may be represented by completion
  of a lesson ID. Do not store a child’s name, raw answers, or create a profile.
- **Trusted adult:** stable ID, display name, relationship, and optional contact
  detail. Store locally and expose editing only after parent access succeeds.
- **Parent access:** store a locally protected verifier, never a plain-text PIN.
  Do not add an online account or a remote recovery mechanism.

Bundle story and quiz content as versioned JSON/assets so it is available
offline. Store non-sensitive learning progress locally and store trusted-adult
details and parent-access material using platform-backed secure local storage.
Handle missing, malformed, and older local data explicitly; preserve usable
content and show a clear recovery message instead of silently discarding data.
Avoid logging personal details and disable unnecessary Android backup of
sensitive local records.

Use platform-backed secure storage for the parent verifier and trusted-adult
records where feasible. Use a regular local store only for non-sensitive
progress and first-run state. Keep storage keys, migration versions, and reset
behavior explicit.

On upgrade:

- Preserve known progress and valid trusted-adult records.
- Migrate only explicitly recognized schema versions.
- Quarantine malformed entries and offer a clear reset/recovery action.
- Never silently replace usable content or records.

### Privacy requirements

- No account, analytics, advertising, location, diagnostics containing personal
  entries, or network transmission.
- No child name or profile.
- Do not copy trusted-adult contact details into logs, analytics, crash output,
  screenshots, or changelog entries.
- Android backup, file sharing, clipboard, and notification behavior must not
  expose sensitive records.
- Explain stored data and reset behavior in plain language.
- Treat parent access as a local editing barrier, not as device security or
  safeguarding protection.

## Design, safety, privacy, and accessibility

- Use a warm, colourful, child-friendly Material 3 theme with reusable spacing,
  typography, cards, buttons, and illustrations; maintain readable contrast.
- Use short, reassuring, non-blaming language. A child is never responsible
  for another person crossing a boundary.
- Use light and dark themes, but do not rely on color alone to communicate
  completion or feedback.
- Use a clear, calm visual hierarchy and avoid flashing, animated shock cues,
  timers, rankings, penalties, or public leaderboards.
- Provide large touch targets, screen-reader labels/semantics, text scaling,
  adequate contrast, and layouts that adapt to narrow screens.
- Support accessibility focus order and Android TalkBack with descriptive labels
  for pictures, navigation, answer controls, and progress.
- Keep body text at a readable size and preserve control hit areas at enlarged
  text and display scales.
- Support portrait and compact/narrow layouts without truncating Help or editor
  actions.
- Keep safety help available offline and outside the parent gate. Do not claim
  the app can contact help automatically; tell children to reach a trusted
  adult or the appropriate local emergency service.
- Collect the minimum data: no account, tracking, location, child identity, or
  network transmission. Optional contact details remain on-device.
- Treat parent access as a barrier to editing sensitive information, not as a
  substitute for device security. Keep recovery/reset behavior explicit.
- Have safeguarding language and emergency guidance reviewed for the intended
  age group and launch region before release.

## Milestones and verification

Each milestone is a small, reviewable increment. Run `flutter analyze` and
`flutter test` after every milestone; add focused tests for the behavior
introduced. Capture a real Android or app-preview screenshot only after that
milestone runs successfully; never fabricate or reuse a screenshot.

| Milestone | Delivery | Screenshot |
|---|---|---|
| M1 — Foundation | Align Flutter/Android naming, establish the reusable theme and app shell, implement bottom navigation and a welcoming home/dashboard layout. | `assets/screenshots/01-dashboard.png` |
| M2 — Stories | Add typed story content, bundled illustrations, story library states, and an offline page-by-page reader with completion. | `assets/screenshots/02-story-reader.png` |
| M3 — Quizzes | Add typed quiz content, multiple-choice and picture-supported questions, kind answer feedback, completion, and retry. | `assets/screenshots/03-quiz.png` |
| M4 — Progress | Persist completed activities locally, restore progress, show it positively, and recommend the next incomplete activity. | `assets/screenshots/04-learning-progress.png` |
| M5 — Adults and parents | Add trusted-adult viewing/editing, parent access, protected local records, and the parent guide. | `assets/screenshots/05-trusted-adults.png` |
| M6 — Help and release readiness | Add always-available safety help; review accessibility, responsive layouts, offline behavior, error handling, tests, and Android APK builds; update README instructions. | `assets/screenshots/06-safety-help.png` |

The exact screenshot capture route depends on available devices and preview
support. If a real capture cannot be made, record that it was not captured.

## Risks and open questions

1. The repository’s older `PROMPT.md` also describes React Native, FastAPI,
   Supabase, authentication, and SQLite. This plan follows the supplied
   Flutter-only staged prompts and excludes the contradictory stack.
2. The intended child age range and release country are unspecified. Keep
   language simple and emergency guidance generic until those are confirmed;
   do not invent a local emergency number.
3. Flutter analysis and automated tests are available. Android APK builds are
   currently blocked because the configured Gradle 9.5.0 distribution is not
   cached and network downloads time out. Do not claim an APK exists until a
   real build succeeds and its output is checked.
4. Android release signing currently uses the debug signing configuration.
   A generated release APK can be used for testing, but store distribution
   requires a separately configured production signing key.
5. Trusted-adult records use platform secure storage and parent access stores a
   salted PBKDF2 verifier. Validate behavior on supported Android versions and
   devices, including clearing app data and secure-storage recovery. No secret
   or signing key should be committed.
