import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/clubs/models/club_model.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Club
  // ---------------------------------------------------------------------------
  group('Club.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'club-1',
        'name': 'Coding Club',
        'description': 'We code stuff',
        'university_id': 'uni-1',
        'owner_id': 'user-1',
        'category': 'tech',
        'logo_url': 'https://example.com/logo.png',
        'is_org_admin': true,
        'is_verified': true,
        'member_count': 42,
        'is_member': true,
        'created_at': '2026-03-14T12:00:00Z',
      };

      final club = Club.fromJson(json);

      expect(club.id, 'club-1');
      expect(club.name, 'Coding Club');
      expect(club.description, 'We code stuff');
      expect(club.universityId, 'uni-1');
      expect(club.ownerId, 'user-1');
      expect(club.category, 'tech');
      expect(club.logoUrl, 'https://example.com/logo.png');
      expect(club.isOrgAdmin, true);
      expect(club.isVerified, true);
      expect(club.memberCount, 42);
      expect(club.isMember, true);
      expect(club.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'club-min',
        'name': 'Min Club',
        'description': 'Minimal',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final club = Club.fromJson(json);

      expect(club.universityId, isNull);
      expect(club.ownerId, isNull);
      expect(club.category, isNull);
      expect(club.logoUrl, isNull);
      expect(club.isOrgAdmin, false);
      expect(club.isVerified, false);
      expect(club.memberCount, 0);
      expect(club.isMember, false);
    });

    test('handles empty JSON without crashing', () {
      final club = Club.fromJson(<String, dynamic>{});

      expect(club.id, '');
      expect(club.name, '');
      expect(club.description, '');
    });
  });

  group('Club.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'rt-club',
        'name': 'RT Club',
        'description': 'Round trip test',
        'university_id': null,
        'owner_id': 'u-1',
        'category': 'sports',
        'logo_url': null,
        'is_org_admin': false,
        'is_verified': true,
        'member_count': 10,
        'is_member': true,
        'created_at': '2026-03-14T12:00:00.000Z',
      };

      final c1 = Club.fromJson(json);
      final exported = c1.toJson();
      final c2 = Club.fromJson(exported);

      expect(c2.id, c1.id);
      expect(c2.name, c1.name);
      expect(c2.memberCount, c1.memberCount);
      expect(c2.isMember, c1.isMember);
      expect(c2.isVerified, c1.isVerified);
    });
  });

  // ---------------------------------------------------------------------------
  // ClubMember
  // ---------------------------------------------------------------------------
  group('ClubMember.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'user_id': 'user-1',
        'username': 'testuser',
        'role': 'admin',
        'avatar_url': 'https://example.com/avatar.png',
        'joined_at': '2026-03-14T12:00:00Z',
      };

      final member = ClubMember.fromJson(json);

      expect(member.userId, 'user-1');
      expect(member.username, 'testuser');
      expect(member.role, 'admin');
      expect(member.avatarUrl, 'https://example.com/avatar.png');
      expect(member.joinedAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'user_id': 'u',
        'username': 'user',
        'joined_at': '2026-01-01T00:00:00Z',
      };

      final member = ClubMember.fromJson(json);

      expect(member.role, 'member');
      expect(member.avatarUrl, isNull);
    });

    test('handles empty JSON without crashing', () {
      final member = ClubMember.fromJson(<String, dynamic>{});

      expect(member.userId, '');
      expect(member.username, '');
      expect(member.role, 'member');
    });
  });
}
