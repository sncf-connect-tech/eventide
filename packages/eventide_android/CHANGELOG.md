## 1.0.1

- Downgrade Android Gradle Plugin to `9.1.1` and Gradle wrapper to `9.3.1` to ensure full compatibility with Flutter `3.47.x` (while staying compatible with Flutter `3.50+`).

## 1.0.0

- Initial release of the endorsed Android implementation of `eventide`, using `CalendarContract` for calendar, event, reminder, and attendee management.
- Supports recurring events and sharing prefilled `.ics` files through `createEventThroughNativePlatform()` without calendar permissions.
- `createEventInDefaultCalendar()` throws `ETNotSupportedByPlatform` on Android.
