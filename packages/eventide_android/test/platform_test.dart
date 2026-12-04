import 'package:flutter/services.dart';

import 'package:eventide_platform_interface/eventide_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eventide_android/eventide_android.dart';
import 'package:eventide_android/src/calendar_api.g.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const account = ETAccount(id: '1', name: 'Local', type: 'local');
  const color = Color(0xFF112233);
  const calendar = ETCalendar(id: '1', title: 'Calendar', color: color, isWritable: true, account: account);
  final start = DateTime.utc(2026, 12, 4, 9);
  final end = DateTime.utc(2026, 12, 4, 10);
  final event = ETEvent(id: '1', title: 'Meeting', isAllDay: false, startDate: start, endDate: end, calendarId: '1');
  const reminder = Duration(minutes: 10);
  const attendee = ETAttendee(
    name: 'Person',
    email: 'person@example.com',
    type: ETAttendeeType.requiredPerson,
    status: ETAttendanceStatus.pending,
  );

  test('registerWith installs the Android implementation', () {
    EventideAndroid.registerWith();

    expect(EventidePlatformInterface.instance, isA<EventideAndroid>());
  });

  final calls = <String, Future<void> Function(EventideAndroid)>{
    'createCalendar': (api) => api.createCalendar(title: 'Calendar', color: color),
    'retrieveCalendars': (api) => api.retrieveCalendars(account: account),
    'updateCalendar': (api) => api.updateCalendar(calendar, color: color),
    'deleteCalendar': (api) => api.deleteCalendar(calendarId: '1'),
    'createEvent': (api) => api.createEvent(calendarId: '1', title: 'Meeting', startDate: start, endDate: end),
    'createEventThroughNativePlatform': (api) => api.createEventThroughNativePlatform(title: 'Meeting'),
    'retrieveEvents': (api) => api.retrieveEvents(calendarId: '1'),
    'updateEvent': (api) => api.updateEvent(event, originalInstanceDate: start),
    'deleteEvent': (api) => api.deleteEvent(eventId: '1'),
    'createReminder': (api) =>
        api.createReminder(eventId: '1', durationBeforeEvent: reminder, originalInstanceDate: start),
    'deleteReminder': (api) =>
        api.deleteReminder(eventId: '1', durationBeforeEvent: reminder, originalInstanceDate: start),
    'createAttendee': (api) =>
        api.createAttendee(eventId: '1', name: attendee.name, email: attendee.email, type: attendee.type),
    'deleteAttendee': (api) => api.deleteAttendee(eventId: '1', attendee: attendee),
  };

  for (final MapEntry(key: method, value: call) in calls.entries) {
    test('$method translates a native error to ETNotFoundException', () async {
      final channel = BasicMessageChannel<Object?>(
        'dev.flutter.pigeon.eventide_android.CalendarApi.$method',
        CalendarApi.pigeonChannelCodec,
      );
      final messenger = binding.defaultBinaryMessenger;
      messenger.setMockDecodedMessageHandler(channel, (_) async => ['NOT_FOUND', 'Calendar item unavailable', null]);
      addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

      await expectLater(
        call(EventideAndroid()),
        throwsA(isA<ETNotFoundException>().having((error) => error.message, 'message', 'Calendar item unavailable')),
      );
    });
  }
}
