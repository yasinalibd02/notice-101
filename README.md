# Notice 101

A small, calm notice board for students. Unread notices stand out, and tapping a
notice opens it in place and marks it read straight away. A failed save rolls back kindly.

> 🚧 Work in progress. This README grows with each step. See [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md) for the AI usage log.

## Requirements

- Flutter **3.50.3** (stable), Dart **3.14.3**
- Android or iOS device or simulator

## Run

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) are committed, so the
app runs straight after cloning. To regenerate them after changing a model, provider or
translation:

```bash
dart run build_runner build
dart run easy_localization:generate -S assets/translations -f keys -O lib/core/l10n -o locale_keys.g.dart
```

## Checks

```bash
flutter analyze
dart format --set-exit-if-changed lib test
flutter test
```

## Project structure

```
lib/
  main.dart                 # bootstrap: localization, local storage, ProviderScope
  app.dart                  # MaterialApp.router, light/dark theme, locales
  core/
    theme/                  # palette, spacing/radius/colour tokens, ThemeData
    router/                 # go_router (single route)
    l10n/                   # supported locales + generated LocaleKeys
    network/                # shared Dio client
    storage/                # KeyValueStore over shared_preferences
  features/
    notices/
      data/                 # mock API, DTOs, repository implementation
      domain/               # entities + repository contract (pure Dart)
      presentation/         # screens, widgets, controllers
assets/translations/        # en.json, bn.json
test/architecture/          # fails the build if layers import the wrong way
```
