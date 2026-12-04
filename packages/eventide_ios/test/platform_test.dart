import 'package:flutter/services.dart';

import 'package:eventide_platform_interface/eventide_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eventide_ios/eventide_ios.dart';
import 'package:eventide_ios/src/calendar_api.g.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const account = ETAccount(id: '1', name: 'Local', type: 'local');
  const color = Color(0xFF112233);
  const calendar = ETCalendar(id: '1', title: 'Calendar', color: color, isWritable: true, account: account);
  final start = DateTime.utc(2026, 12, 4, 9);
  final end = DateTime.utc(2026, 12, 4, 10);
  final event = ETEvent(id: '1', title: 'Meeting', isAllDay: false, startDate: start, endDate: end, calendarId: '1');
  const reminder = Duration(minutes: 10);

  test('registerWith installs the iOS implementation', () {
    EventideIOS.registerWith();

    expect(EventidePlatformInterface.instance, isA<EventideIOS>());
  });

  final calls = <String, Future<void> Function(EventideIOS)>{
    'createCalendar': (api) => api.createCalendar(title: 'Calendar', color: color),
    'retrieveCalendars': (api) => api.retrieveCalendars(account: account),
    'updateCalendar': (api) => api.updateCalendar(calendar, color: color),
    'deleteCalendar': (api) => api.deleteCalendar(calendarId: '1'),
    'createEvent': (api) =>
        api.createEvent(calendarId: '1', title: 'Meeting', startDate: start, endDate: end, reminders: const [reminder]),
    'createEventInDefaultCalendar': (api) =>
        api.createEventInDefaultCalendar(title: 'Meeting', startDate: start, endDate: end),
    'createEventThroughNativePlatform': (api) => api.createEventThroughNativePlatform(title: 'Meeting'),
    'retrieveEvents': (api) => api.retrieveEvents(calendarId: '1'),
    'updateEvent': (api) => api.updateEvent(event, originalInstanceDate: start),
    'deleteEvent': (api) => api.deleteEvent(eventId: '1'),
    'createReminder': (api) => api.createReminder(eventId: '1', durationBeforeEvent: reminder),
    'deleteReminder': (api) => api.deleteReminder(eventId: '1', durationBeforeEvent: reminder),
  };

  for (final MapEntry(key: method, value: call) in calls.entries) {
    test('$method translates a native error to ETNotFoundException', () async {
      final channel = BasicMessageChannel<Object?>(
        'dev.flutter.pigeon.eventide_ios.CalendarApi.$method',
        CalendarApi.pigeonChannelCodec,
      );
      final messenger = binding.defaultBinaryMessenger;
      messenger.setMockDecodedMessageHandler(channel, (_) async => ['NOT_FOUND', 'Calendar item unavailable', null]);
      addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

      await expectLater(
        call(EventideIOS()),
        throwsA(isA<ETNotFoundException>().having((error) => error.message, 'message', 'Calendar item unavailable')),
      );
    });
  }
}
