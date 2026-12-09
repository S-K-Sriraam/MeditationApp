# Serene Meditation App

A Flutter meditation application featuring guided mindfulness sessions, an interactive breathing timer, and immediate Light/Dark theme switching to help reduce eye strain.

## Implemented Features

- **Light & Dark Theme Switching (`Settings`)**:
  - Dedicated **Theme** toggle (`SwitchListTile`) and quick **Light mode / Dark mode** selectors in the Settings tab.
  - Updates `MaterialApp.themeMode` immediately without refreshing or restarting the app.
  - Persists theme selection and session preferences via `shared_preferences`.
- **Guided Meditation Sessions (`Meditate`)**:
  - Curated sessions across Mindfulness, Breathing, Focus, and Sleep categories with category filtering and session statistics.
- **Interactive Meditation & Breathing Timer (`Timer`)**:
  - Selectable duration presets (`1`, `5`, `10`, `15`, and `20` minutes), Start/Pause/Resume/Reset controls, and guided breathing phase cues (`Inhale`, `Hold`, `Exhale`).
- **User Stories**:
  - Documented in [`meditation_user_stories.md`](meditation_user_stories.md).

## Running Locally

```sh
flutter pub get
flutter test
flutter run
```
