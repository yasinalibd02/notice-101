# AI usage log

The prompts I gave the AI assistant (Claude Code) to build this project, in order,
with the decisions made along the way. Short planning and follow-up messages are not
listed.

---

## Prompt 1: Project setup and structure

```
Set up the Flutter project "notice_101" in this folder (latest stable Flutter, Dart 3).

- Add dependencies: flutter_riverpod, riverpod_annotation, go_router, dio, freezed,
  json_serializable, easy_localization, shared_preferences, connectivity_plus,
  and dev deps: build_runner, riverpod_generator, freezed annotations, flutter_lints.
- Folder structure: lib/core/{theme,router,l10n,network,storage} and
  lib/features/notices/{data,domain,presentation}. Screens must never import the data layer.
- Theme: palette #0891B2 (primary), #E6F6FA (surface tint), #0F2530 (text/dark),
  #E5484D (error). Light and dark mode. Spacing and radius as theme tokens, no magic numbers in widgets.
- easy_localization with assets/translations/en.json and bn.json. No hard-coded user text.
- go_router with a single route for the notices screen (placeholder screen for now).
- Strict analysis_options, proper .gitignore.
- git init, set branch to main, add remote https://github.com/yasinalibd02/notice-101.git.
- Create docs/AI_PROMPTS.md and log this prompt as Prompt 1.
- Make sure flutter analyze is clean and code is formatted.
```

**Follow-up decision during Prompt 1:** the AI found that on Flutter 3.44.4 the latest
stable `freezed` (4.0.3) needs Dart 3.13+, so the package set would only resolve with a
prerelease `freezed`. I chose to upgrade the SDK to the latest stable, Flutter 3.50.3
(Dart 3.14.3). Flutter 3.47+ moved Material widgets to the `material_ui` package, so
the project imports `package:material_ui/material_ui.dart`.
The `android/` and `ios/` folders were then regenerated with the new SDK, because the
old template's Gradle (9.1.0) was below Flutter 3.50's minimum (9.3.1).

---

## Prompt 2: Data layer and mock API

```
Build the data and domain layers for the notices feature.

- Domain: freezed Notice entity (id, category, title/body in en+bn, publishedAt, isRead,
  optional link) and an abstract NoticeRepository (fetchNotices, markRead, markAllRead).
- Mock data: assets/mock/notices.json with 12 fictional notices in English and Bangla
  (fix the broken Bangla words from the brief), categories exams/classes/general,
  full timestamps plus server_time so we can show "2 h ago / Yesterday / Mon".
  A few notices should have a link (for the attachment chip).
- Dio mock adapter that answers after a 5-second delay (configurable constant):
  GET /notices, GET /notices?filter=unread, POST /notices/{id}/read, POST /notices/read-all,
  with the response shapes from the brief. Keep read flags in memory inside the mock API.
- If the device is offline (connectivity_plus), the mock API fails like a real network error.
- Debug switch: "fail next load" and "fail next save", each fails exactly once.
- Persist read flags in local storage so they survive an app restart.
- Repository implementation maps DTOs to domain entities and failures to a typed domain failure.
- Unit tests for the mock API and repository.
- Log this prompt in docs/AI_PROMPTS.md. flutter analyze clean, formatted.
```

**Decisions made while doing Prompt 2:**
- Loads wait 5 s (as the brief asks). Saves wait 0.8 s, so the optimistic update and
  any rollback feel quick. Both live in `MockApiConfig`.
- Seed timestamps are shifted onto the real clock at start-up, so "2 h ago" stays true.
- `POST /notices/{id}/unread` was added alongside the brief's endpoints, ready for the
  swipe-to-unread bonus.
- The debug switch lives in `core/debug`, because both the screen and the mock API
  need it and screens may not import the data layer.
- `NoticeRepository` is declared in the domain layer and bound to its data-layer
  implementation in `lib/bootstrap.dart` (the composition root).

---

## Prompt 3: State management (Riverpod)

```
Build the Riverpod state layer for notices using riverpod_annotation codegen.

- AsyncNotifier controller: load, pull-to-refresh, retry.
- Filter state: All / Unread (plus category filter, ready for the bonus).
- Derived unread count provider for the badge.
- Optimistic mark-as-read on open: update the UI instantly, call the repository,
  and on failure roll back (the notice becomes unread again) and emit a one-shot event
  for a snackbar with Retry. No raw error text ever reaches the UI.
- Mark all read: optimistic, with full rollback on failure.
- Double-tap protection: ignore repeat requests for an id that is already in flight,
  and block Mark all read while it is running.
- Unit tests for success, rollback, double tap and mark-all rollback.
- Log this prompt in docs/AI_PROMPTS.md. flutter analyze clean, formatted.
```

**Decisions made while doing Prompt 3:**
- Riverpod 3 retries failed providers automatically. That would hide the error
  state, so the notices controller turns it off (`retry: noAutomaticRetry`) and
  Retry is a button.
- The full list loads once and the chips filter it locally, so switching between
  All and Unread is instant instead of another 5-second load.
- In the Unread view, the notice you just opened stays visible until you close it,
  even though opening it marked it read.
- Pull to refresh keeps the list on screen. If it fails, a snackbar appears instead
  of an error page.
- "Mark all read" rolls back only the notices it changed.
- Double taps are caught with a plain in-flight set on the controller, checked
  synchronously before any await.

---

## Prompt 4: UI and all states

```
Build the notices screen UI to match the wireframes.

- App bar "Notices" with the unread count badge and a "Mark all read" action.
- Filter chips: All / Unread.
- Notice card: icon by category, title, relative time · category, "New" label.
  Unread must be obvious without colour alone (bold title, dot, "New" text);
  read items fade back.
- Tapping a card expands it in place (animated) to show the full text and marks it read.
- States: skeleton loading (5 s), empty ("No notices yet"), error ("Couldn't load notices"
  + Retry), and the Unread filter's "You're all caught up" view.
- Snackbar "Couldn't mark as read" with RETRY on a failed save.
- Pull to refresh.
- Language toggle (EN / বাংলা) and the debug menu (fail next load / fail next save),
  visible only in debug builds.
- Light and dark mode, all colours and spacing from the theme.
- Widget tests for the key flows.
- Log this prompt in docs/AI_PROMPTS.md. flutter analyze clean, formatted.
```

**Decisions and fixes during Prompt 4:**
- Unread is shown three ways (bold title, dot, the word "New") plus a stronger card
  border; read cards fade to about 55% opacity. Screen readers hear "Unread"/"Read".
- Turning on "Fail next load" in the debug menu reloads at once, so the skeleton and
  then the error screen appear. A pull to refresh failure only shows a snackbar,
  because the list is still good.
- The error message depends on the failure type (network vs. other), never raw text.
- Numbers and dates follow the language: Bangla shows ১২৩ and Bangla weekday names.
- The skeleton pulses, and holds still when the system asks for reduced motion.
- Bug found by the widget tests: switching to Bangla crashed, because Material moved
  to `material_ui` and only its own `GlobalMaterialLocalizations.delegates` provide
  Bangla Material strings. They are now added in `app.dart`.
- Widget tests mount the app inside `tester.runAsync`, because easy_localization
  loads its JSON with real I/O that never completes on the fake test clock.
- Checked on the iPhone 17 simulator (light, dark, skeleton). Filter chips were moved
  to the left to match the wireframe.

---

## Prompt 5: Bonus, polish and README

```
Finish the project.

- Bonus: category filter chips (Exams / Classes / General), swipe to mark read or unread
  with an Undo snackbar, and an attachment chip when a notice has a link.
- Final review of the whole codebase: layering rules, no hard-coded text, accessibility
  (semantics labels, tap targets), dark mode check.
- README: how to run, how to see each state (loading, empty by commenting out the mock
  response, error by turning off wifi or the debug switch, rollback), key decisions,
  what I cut, what I would do with more time, and a link to docs/AI_PROMPTS.md.
- Add a docs/screenshots/ folder with a placeholder list of the screens I need to capture.
- Log this prompt in docs/AI_PROMPTS.md. flutter analyze clean, formatted, all tests pass.
```

**Decisions made while doing Prompt 5:**
- Category chips sit next to All/Unread, as in the wireframe, and combine with them.
  Tapping a selected category clears it.
- Swiping does not remove the card. It flips read/unread through the same optimistic
  path (with rollback), and the snackbar offers Undo. Because swiping is not reachable
  with a screen reader, the same action is offered as a semantics action.
- The attachment chip copies the link. Opening links would need `url_launcher`, which
  was left out of this mock-only app.
- Review result: no presentation → data imports, no colours outside the theme, no
  hard-coded user text, and Material's 48 dp tap targets are kept on chips and buttons.
- Checked again on the iPhone 17 simulator (five chips wrap to two rows, as in the
  wireframe).

---

## Prompt 6: Screenshots and recording

Short request (summarised): the AI should take the screenshots of every screen and
the screen recording, instead of me doing it by hand.

**Decisions made while doing Prompt 6:**
- Screenshots are made by an `integration_test` tour instead of by hand, so they can be
  remade after any change: `scripts/capture_screenshots.sh` runs the tour on the iOS
  simulator, sets the status bar to 9:41 and saves each screen when the test prints a
  marker. Dark mode is switched with `simctl ui appearance`.
- The empty state shot uses an empty mock server through a provider override, so the
  app code and mock data were not changed for it.
- `scripts/record_demo.sh` records a second tour (about 25 seconds) with
  `simctl io recordVideo`.
- Bug found by the tour: after "Fail next load", Retry kept showing the old list instead
  of the skeleton and then the error page, because Riverpod 3 keeps the previous data
  while it reloads. Retry now uses `invalidateSelf(asReload: true)`, the screen shows
  the skeleton when `isLoading && !isRefreshing`, and a failed pull to refresh puts
  the old list back with a snackbar. Two tests were added for this (57 in total).
