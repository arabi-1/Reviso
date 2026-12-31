# Phase 2 handoff

Phase 2 integrates the approved Stitch design system with the Today, Focus and Flashcard Review workspaces. The [inventory](SCREEN_INVENTORY.md) records all 33 references, including six screen variants used in this batch and two dark references. The [design system](DESIGN_SYSTEM.md) records the exported visual tokens.

## Implementation

- `app/lib/app/theme/` maps the approved palette into Flutter colour roles and selects the appropriate typography for headings, body text and metrics. The font files and their SIL Open Font License notices are in `app/assets/fonts/`. Light and dark Focus illustrations came from the approved Stitch HTML.
- `app/lib/app/app_shell.dart` uses one destination model for the sidebar and bottom bar. The shell adapts at 1,000 logical pixels. Each screen can adapt its composition to the actual width left after navigation. The selected workspace survives resizing and the named appearance page uses Flutter's route stack.
- `app/lib/features/today/` renders a time-of-day greeting, sample progress and study queues. Task checkboxes are local previews.
- `app/lib/features/focus/` owns the timer and session summary. A monotonic deadline determines remaining time. A periodic callback updates the display and the provider cancels it on pause, reset, completion or disposal.
- `app/lib/features/review/` separates the sample decks and session state from rendering. Reveal, previous, next, ratings, deck switching and restart all run locally. A rating advances to an unrated card and the session completes when all cards have ratings.
- `app/test/` covers navigation, themes, elapsed-time calculation, review actions and responsive layouts with enlarged text.

Appearance, task checks, focus statistics and review progress are held in memory. Android and web use the same Flutter feature widgets. Account, study, planner and analytics destinations are development states. Flashcard scheduling, saved history, notifications and authentication are future features.

## Validation

- Flutter formatting and static analysis passed. All 12 Flutter tests passed, including layout checks at 390, 768, 1280 and 1440 logical pixels with 130% text scaling in both themes.
- The standard web build, WebAssembly dry run and Android debug APK build passed. The backend health test passed with the existing Starlette TestClient deprecation warning.
- Chrome exercised the dashboard, timer controls and flashcard interactions in light and dark at all four widths. The Android API 36.1 emulator exercised Today, Focus and Review on the installed APK.
- Local runtime captures are in the ignored `app/build/phase2-screenshots/` directory. No physical-device or release build was tested.

## Interview questions

1. **How do light and dark mode share screens?** Each theme maps the same semantic roles to different colours. Widgets ask ThemeData for a role such as surface or primary container, and MaterialApp selects the theme from the current appearance setting.
2. **What makes the shell adaptive?** LayoutBuilder uses the available width to select a sidebar or bottom bar. Each destination stays the same, and the screen layout measures the width available within the shell.
3. **Where does Riverpod help?** Notifiers expose state and actions for appearance, timer, review and task checks. The widgets watch what they render and invoke actions in response to user input.
4. **How does the timer handle delayed callbacks?** It subtracts monotonic elapsed time from a deadline. Pausing preserves the remaining duration, and resuming creates a new deadline using that duration.
5. **How can sample reviews become real reviews later?** The controller owns deck selection, card navigation, reveal and ratings independently of the UI. A later data source can supply decks and store results through application logic while preserving the presentation contract.

## Next batch

Use the approved Welcome, Sign In, Create Account, Study Library and desktop Study Workspace references as the next implementation batch. Supabase authentication and row-level security belong to Phase 3. Add saved notes and scheduled review once the corresponding data models are in place.
