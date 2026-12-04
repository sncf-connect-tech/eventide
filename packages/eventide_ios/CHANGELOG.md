## 1.0.0

- Initial release of the endorsed iOS implementation of `eventide`, using EventKit and EventKitUI with Swift Package Manager and CocoaPods support.
- Supports recurring events, reminders, and reading existing attendees. Adding and removing attendees throws `ETNotSupportedByPlatform`.
- Supports event creation via the native editor and direct creation in the default calendar, with write-only access on iOS 17 and later.
