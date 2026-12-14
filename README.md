# Notice 101

A small, calm notice board for students, on a single screen. Unread notices stand
out, tapping a notice opens it in place and marks it read at once, and a failed save
rolls back kindly with a Retry snackbar.

- English and Bangla, light and dark mode
- Mock API only: no server, no API keys
- AI usage log: [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md)
- Screenshots and recording: [docs/screenshots/](docs/screenshots/)

## How to run

Requirements: Flutter **3.50.3** (stable) with Dart **3.14.3**, and an Android or iOS
device or simulator.

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) are committed, so
the app runs straight after cloning. After changing a model, provider or translation:

```bash
dart run build_runner build
dart run easy_localization:generate -S assets/translations -f keys -O lib/core/l10n -o locale_keys.g.dart
```

Checks:

```bash
flutter analyze                               # no issues
dart format --set-exit-if-changed lib test    # formatted
flutter test                                  # 57 tests
```

Screenshots and the screen recording are made by integration-test tours on a booted
iOS simulator (find the id with `xcrun simctl list devices booted`):

```bash
scripts/capture_screenshots.sh <simulator-udid>   # 12 PNGs into docs/screenshots/
scripts/record_demo.sh <simulator-udid>           # docs/screenshots/recording.mp4
```

## How to see each state

The ⋮ menu (top right) switches language. In debug builds it also has
**Fail next load** and **Fail next save**. Each one fails exactly once, then turns
itself off.

| State | How to see it |
| --- | --- |
| **Loading** (skeleton) | Start the app. The mock API answers after 5 seconds. |
| **Notices** | Wait for the load. 7 of 12 notices are unread. |
| **Notice opened** | Tap a card. It expands in place, "New" goes away and the badge counts down at once. Tap again to close it. |
| **Save failed (rollback)** | ⋮ → **Fail next save**, then tap an unread notice. After about a second it turns unread again and a snackbar says "Couldn't mark as read" with **RETRY**. |
| **Mark all read rollback** | ⋮ → **Fail next save**, then **Mark all read**. |
| **Error** | Turn off Wi-Fi and mobile data, then start the app (or pull to refresh). Turn it back on and tap **Retry**. Alternatively, ⋮ → **Fail next load** reloads at once and shows the error screen. |
| **Empty** | In [mock_notice_adapter.dart](lib/features/notices/data/mock/mock_notice_adapter.dart), find `EMPTY STATE DEMO`, comment out the `listNotices` line and uncomment the empty one below it. Hot restart. |
| **All caught up** | **Mark all read**, then the **Unread** chip. |
| **Category filter** | Tap **Exams**, **Classes** or **General**. Tap it again to clear. |
| **Swipe + Undo** | Swipe a card left or right to flip read/unread. A snackbar offers **UNDO**. |
| **Attachment** | Notices with a link show 📎. Open one to see the attachment chip (tap copies the link). |
| **Bangla** | ⋮ → **বাংলায় দেখুন**. The choice is saved. |
| **Dark mode** | Follows the system setting. |
| **Read state survives restart** | Open a few notices, close the app fully, start it again. |

To shorten the 5-second load while developing, change `MockApiConfig.loadDelay` in
[mock_api_config.dart](lib/features/notices/data/mock/mock_api_config.dart).

## Architecture

```
lib/
  main.dart                  bootstrap: localization, local storage, ProviderScope
  bootstrap.dart             composition root: binds domain contracts to data implementations
  app.dart                   MaterialApp.router, themes, locales
  core/
    theme/                   palette, spacing/radius/size/colour tokens (ThemeExtensions), ThemeData
    router/                  go_router (one route)
    l10n/                    supported locales + generated LocaleKeys
    network/                 shared Dio client
    storage/                 KeyValueStore over shared_preferences
    debug/                   "fail next load / save" switch
  features/notices/
    domain/                  Notice, NoticeFeed, NoticeFailure, NoticeRepository contract (pure Dart)
    data/                    DTOs, mapper, mock server + Dio adapter, local read state, repository
    presentation/            controller, state, formatting, widgets, screen
assets/
  mock/notices.json          12 fictional notices in English and Bangla
  translations/              en.json, bn.json
test/                        unit, controller and widget tests, plus an architecture test
```

**Data flow:** screen → `NoticesController` (Riverpod) → `NoticeRepository` (domain
contract) → `NoticeRepositoryImpl` → `NoticeRemoteSource` (Dio) → `MockNoticeAdapter`
→ `MockNoticeServer`. Read flags are also saved on the device by
`ReadStateLocalSource`.

**Mock API**

| Call | Returns |
| --- | --- |
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | same shape, only `is_read: false` |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }` (added for swipe) |
| `POST /notices/read-all` | `200 { updated: <count> }` |

Unknown ids answer `404`. With no connection the adapter throws a real Dio
connection error, and the debug switch answers `503`.

## Key decisions

- **Screens never see the data layer.** `NoticeRepository` is declared in `domain/`
  and bound to its implementation in `lib/bootstrap.dart`. An architecture test fails
  the build if `presentation/` imports `data/`, or if `domain/` imports Flutter.
- **Optimistic updates with exact rollback.** Opening a notice, swiping and
  Mark all read update the screen at once. A failed save undoes only what that action
  changed, then emits a one-shot event that becomes a snackbar.
- **No raw errors in the UI.** Every error becomes a typed `NoticeFailure`
  (network / server / unknown) in the repository. The error screen picks a friendly
  message by type.
- **Double taps are ignored.** The controller keeps a set of ids that are saving,
  checked before any `await`. Mark all read is blocked while it runs.
- **Riverpod's automatic retry is off for the notices controller.** Riverpod 3
  retries failed providers by itself, which would hide the error state. Retry is a
  button instead.
- **One load, local filtering.** The list loads once with `GET /notices`, and the
  chips filter it on the device, so switching chips is instant instead of another
  5-second load. The repository still supports `?filter=unread` (tested).
- **The open notice stays visible in the Unread view** until it is closed, even
  though opening it marked it read.
- **Pull to refresh keeps the list.** If it fails, a snackbar appears instead of the
  error page. **Retry is a full reload:** it shows the skeleton again and, if it
  fails, the error page. (Riverpod 3 keeps the old data during a reload, so the screen
  tells a refresh from a reload with `isRefreshing`.)
- **Read state on the device.** After each successful save the repository stores the
  flag in `shared_preferences`. The mock server starts from those flags, the way a
  real server would remember them.
- **Realistic times.** Seed timestamps are shifted onto the real clock at start-up,
  so "2 h ago", "Yesterday" and weekday names stay true. Times are measured against
  `server_time`.
- **Timing.** Loads take 5 seconds, as the brief asks, so the skeleton is visible.
  Saves take 0.8 seconds, so optimistic updates and rollbacks feel quick.
- **Unread without colour alone:** bold title, a dot, the word "New" and a stronger
  border. Read cards fade. Screen readers hear "Unread"/"Read", and swiping is also
  offered as a screen-reader action.
- **Theme tokens.** Colours, spacing, radii and sizes come from `ThemeExtension`s,
  and widgets read `context.spacing`, `context.radii`, `context.sizes` and
  `context.appColors`.
- **Localization.** Every user-facing string is in `en.json` / `bn.json` and read
  through generated `LocaleKeys`. Numbers and dates follow the language (১২৩ in Bangla).
- **Latest stable toolchain.** Flutter 3.50.3. Since 3.47, Material widgets come from
  the `material_ui` package. Its own localization delegates are added in `app.dart`,
  otherwise Bangla crashes.

## What I cut

- **Opening links.** The attachment chip copies the link instead of opening it, to
  avoid adding `url_launcher` for a mock-only app.
- **Extras the brief did not ask for:** no push notifications, search or pagination.
- **Theme switch in the app.** Dark mode follows the system.
- **Integration tests as a test suite.** The two `integration_test` tours only drive
  the app for screenshots and the recording. The flows themselves are covered by
  widget tests with a fake repository, and by unit tests against the real mock adapter.

## What I would do with more time

- Turn the screenshot tours into asserting integration tests that run in CI, plus
  golden tests for light, dark and Bangla.
- An offline queue: keep failed saves and send them when the connection returns,
  instead of only rolling back.
- Pagination and a real "new notices" indicator from `server_time`.
- Open attachments in an in-app browser.
- A CI workflow running analyze, format and tests on every push.

## AI usage

All prompts, in order, with the decisions made along the way:
[docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).
