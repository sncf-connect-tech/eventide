# Platform Setup

Eventide is designed with user privacy as a core principle.
- **Minimal permissions**: Only request what you actually need.
- **User choice**: Support for iOS 17+ write-only access.
- **System delegation**: Using Android system for zero-permission event creation.

## Android

If your app reads or modifies calendars directly, add the permissions it needs to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- For reading calendars and events -->
    <uses-permission android:name="android.permission.READ_CALENDAR" />
    
    <!-- For creating, modifying, or deleting calendars and events -->
    <uses-permission android:name="android.permission.WRITE_CALENDAR" />
</manifest>
```

If your app only shares events via `createEventThroughNativePlatform()`, it does not need to declare either calendar permission. `createEventInDefaultCalendar()` throws `ETNotSupportedByPlatform` on Android.

## iOS

Add the following to your `Info.plist` based on the access level required:

### Versions below iOS 17

Declare `NSCalendarsUsageDescription` for operations that access calendars directly, including `createEventInDefaultCalendar()`:

```xml
<key>NSCalendarsUsageDescription</key>
<string>We need access to your calendar to add information about your trip.</string>
```

### iOS 17+ (Granular Access)

#### Write-only

```xml
<key>NSCalendarsWriteOnlyAccessUsageDescription</key>
<string>We need access to your calendar to add information about your trip.</string>
```

`createEventInDefaultCalendar()` requests write-only access when needed. This access lets Eventide add events to the default calendar selected in iOS Settings. Listing calendars or reading existing events requires full access.

#### Full access

```xml
<key>NSCalendarsFullAccessUsageDescription</key>
<string>We need access to your calendar to add information about your trip.</string>
```
