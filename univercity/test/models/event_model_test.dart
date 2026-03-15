import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/events/models/event_model.dart';

void main() {
  group('Event.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'event-1',
        'title': 'Hackathon 2026',
        'description': 'Annual university hackathon',
        'creator_id': 'user-1',
        'university_id': 'uni-1',
        'club_id': 'club-1',
        'location': 'Main Hall',
        'event_date': '2026-04-01T09:00:00Z',
        'max_attendees': 200,
        'is_attending': true,
        'created_at': '2026-03-14T12:00:00Z',
      };

      final event = Event.fromJson(json);

      expect(event.id, 'event-1');
      expect(event.title, 'Hackathon 2026');
      expect(event.description, 'Annual university hackathon');
      expect(event.creatorId, 'user-1');
      expect(event.universityId, 'uni-1');
      expect(event.clubId, 'club-1');
      expect(event.location, 'Main Hall');
      expect(event.eventDate, DateTime.utc(2026, 4, 1, 9, 0, 0));
      expect(event.maxAttendees, 200);
      expect(event.isAttending, true);
      expect(event.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'event-min',
        'title': 'Simple Event',
        'event_date': '2026-05-01T10:00:00Z',
        'created_at': '2026-03-14T12:00:00Z',
      };

      final event = Event.fromJson(json);

      expect(event.description, isNull);
      expect(event.creatorId, isNull);
      expect(event.universityId, isNull);
      expect(event.clubId, isNull);
      expect(event.location, isNull);
      expect(event.maxAttendees, isNull);
      expect(event.isAttending, false);
    });

    test('handles _id field (MongoDB fallback)', () {
      final json = <String, dynamic>{
        '_id': 'mongo-event',
        'title': 'Event',
        'event_date': '2026-05-01T10:00:00Z',
        'created_at': '2026-03-14T12:00:00Z',
      };

      final event = Event.fromJson(json);
      expect(event.id, 'mongo-event');
    });

    test('handles empty JSON without crashing', () {
      final event = Event.fromJson(<String, dynamic>{});

      expect(event.id, '');
      expect(event.title, '');
    });
  });

  group('Event.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'rt-event',
        'title': 'RT Event',
        'description': 'Test',
        'creator_id': 'u-1',
        'university_id': null,
        'club_id': null,
        'location': 'Room 101',
        'event_date': '2026-04-01T09:00:00.000Z',
        'max_attendees': 50,
        'is_attending': false,
        'created_at': '2026-03-14T12:00:00.000Z',
      };

      final e1 = Event.fromJson(json);
      final exported = e1.toJson();
      final e2 = Event.fromJson(exported);

      expect(e2.id, e1.id);
      expect(e2.title, e1.title);
      expect(e2.location, e1.location);
      expect(e2.maxAttendees, e1.maxAttendees);
      expect(e2.isAttending, e1.isAttending);
    });
  });

  group('Event.copyWith', () {
    test('toggles isAttending', () {
      final event = Event.fromJson(<String, dynamic>{
        'id': 'e',
        'title': 'T',
        'event_date': '2026-01-01T00:00:00Z',
        'is_attending': false,
        'created_at': '2026-01-01T00:00:00Z',
      });

      final updated = event.copyWith(isAttending: true);

      expect(updated.isAttending, true);
      expect(updated.id, event.id);
      expect(updated.title, event.title);
    });
  });
}
