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
