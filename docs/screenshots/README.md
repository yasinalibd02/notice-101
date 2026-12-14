# Screenshots

All on one phone (iPhone 17 simulator), light mode unless noted. Made by
`scripts/capture_screenshots.sh` (see the main README); the table says how to reach
each screen by hand.

| # | File | Screen | How to get there |
| --- | --- | --- | --- |
| 1 | `01_loading.png` | Loading (skeleton) | Within 5 s of starting the app |
| 2 | `02_notices.png` | Notices | After the load |
| 3 | `03_notice_opened.png` | Notice opened (in place) | Tap an unread notice |
| 4 | `04_save_failed.png` | Save failed (rollback) | ⋮ → Fail next save, tap an unread notice |
| 5 | `05_error.png` | Error | Wi-Fi off and start the app, or ⋮ → Fail next load |
| 6 | `06_empty.png` | Empty | Comment out the mock response (see main README). The tour uses an empty mock server instead |
| 7 | `07_all_caught_up.png` | Unread filter, all caught up | Mark all read → Unread chip |
| 8 | `08_category_filter.png` | Category filter | Tap Exams |
| 9 | `09_swipe_undo.png` | Swipe + Undo snackbar | Swipe a card sideways |
| 10 | `10_attachment.png` | Attachment chip | Open "Exam routine published" |
| 11 | `11_bangla.png` | Bangla | ⋮ → বাংলায় দেখুন |
| 12 | `12_dark.png` | Dark mode | Turn on the system dark mode |

Screen recording (about 25 seconds): `recording.mp4`, made by
`scripts/record_demo.sh`. Order: loading → open a notice → fail a save and Retry →
swipe and Undo → Unread and Exams chips → switch to Bangla.

- [x] 01 – 12 screenshots
- [x] recording.mp4
