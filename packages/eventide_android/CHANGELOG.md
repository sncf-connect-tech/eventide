## 1.0.0

- Initial release of the endorsed Android implementation of `eventide`, using `CalendarContract` for calendar, event, reminder, and attendee management.
- Supports recurring events and sharing prefilled `.ics` files through `createEventThroughNativePlatform()` without calendar permissions.
- `createEventInDefaultCalendar()` throws `ETNotSupportedByPlatform` on Android.
