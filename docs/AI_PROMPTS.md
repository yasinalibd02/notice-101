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
