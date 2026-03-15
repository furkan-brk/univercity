import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/shared/models/user_model.dart';

void main() {
  // ---------------------------------------------------------------------------
  // AppUser
  // ---------------------------------------------------------------------------
  group('AppUser.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'user-1',
        'email': 'test@example.com',
        'uni_email': 'test@isik.edu.tr',
        'uni_email_verified': true,
        'username': 'testuser',
        'display_name': 'Test User',
        'bio': 'Hello, world!',
        'avatar_url': 'https://example.com/avatar.png',
        'university_id': 'uni-1',
        'university_name': 'Isik University',
        'university_domain': 'isik.edu.tr',
        'role': 'verified',
        'followers': 100,
        'following': 50,
        'posts': 25,
      };

      final user = AppUser.fromJson(json);

      expect(user.id, 'user-1');
      expect(user.email, 'test@example.com');
      expect(user.uniEmail, 'test@isik.edu.tr');
      expect(user.uniEmailVerified, true);
      expect(user.username, 'testuser');
      expect(user.displayName, 'Test User');
      expect(user.bio, 'Hello, world!');
      expect(user.avatarUrl, 'https://example.com/avatar.png');
      expect(user.universityId, 'uni-1');
      expect(user.universityName, 'Isik University');
      expect(user.universityDomain, 'isik.edu.tr');
      expect(user.role, UserRole.verified);
      expect(user.followers, 100);
      expect(user.following, 50);
      expect(user.posts, 25);
    });

    test('handles missing optional fields with correct defaults', () {
      final json = <String, dynamic>{
        'id': 'user-minimal',
        'email': 'test@mail.com',
        'username': 'minimal',
      };

      final user = AppUser.fromJson(json);

      expect(user.uniEmail, isNull);
      expect(user.uniEmailVerified, false);
      expect(user.displayName, 'minimal'); // falls back to username
      expect(user.bio, isNull);
      expect(user.avatarUrl, isNull);
      expect(user.universityId, isNull);
      expect(user.universityName, isNull);
      expect(user.universityDomain, isNull);
      expect(user.role, UserRole.user);
      expect(user.followers, 0);
      expect(user.following, 0);
      expect(user.posts, 0);
    });

    test('displayName falls back to username when display_name is null', () {
      final json = <String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'fallback_user',
        'display_name': null,
      };

      final user = AppUser.fromJson(json);
      expect(user.displayName, 'fallback_user');
    });

    test('parses all role values correctly', () {
      final roles = {
        'user': UserRole.user,
        'verified': UserRole.verified,
        'org_admin': UserRole.orgAdmin,
        'super_admin': UserRole.superAdmin,
      };

      for (final entry in roles.entries) {
        final json = <String, dynamic>{
          'id': 'u',
          'email': 'e',
          'username': 'n',
          'role': entry.key,
        };
        final user = AppUser.fromJson(json);
        expect(user.role, entry.value,
            reason: 'role "${entry.key}" should parse to ${entry.value}');
      }
    });

    test('unknown role defaults to user', () {
      final json = <String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
        'role': 'moderator',
      };
      final user = AppUser.fromJson(json);
      expect(user.role, UserRole.user);
    });

    test('handles empty JSON without crashing', () {
      final user = AppUser.fromJson(<String, dynamic>{});

      expect(user.id, '');
      expect(user.email, '');
      expect(user.username, '');
      expect(user.displayName, ''); // both display_name and username are null->''
    });
  });

  group('AppUser.isEduUser', () {
    test('returns true when uni email verified and domain present', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
        'uni_email_verified': true,
        'university_domain': 'isik.edu.tr',
      });
      expect(user.isEduUser, true);
    });

    test('returns false when uni email not verified', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
        'uni_email_verified': false,
        'university_domain': 'isik.edu.tr',
      });
      expect(user.isEduUser, false);
    });

    test('returns false when domain is null', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
        'uni_email_verified': true,
      });
      expect(user.isEduUser, false);
    });

    test('returns false when both missing', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
      });
      expect(user.isEduUser, false);
    });
  });

  group('AppUser.canAccessBetween', () {
    test('mirrors isEduUser', () {
      final eduUser = AppUser.fromJson(<String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
        'uni_email_verified': true,
        'university_domain': 'isik.edu.tr',
      });
      expect(eduUser.canAccessBetween, true);

      final nonEduUser = AppUser.fromJson(<String, dynamic>{
        'id': 'u',
        'email': 'e',
        'username': 'n',
      });
      expect(nonEduUser.canAccessBetween, false);
    });
  });

  group('AppUser.copyWith', () {
    test('updates only specified fields', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id': 'u-1',
        'email': 'e@mail.com',
        'username': 'original',
        'display_name': 'Original Name',
        'bio': 'Old bio',
        'followers': 10,
      });

      final updated = user.copyWith(displayName: 'New Name', bio: 'New bio');

      expect(updated.displayName, 'New Name');
      expect(updated.bio, 'New bio');
      // Unchanged fields
      expect(updated.id, user.id);
      expect(updated.email, user.email);
      expect(updated.username, user.username);
      expect(updated.followers, user.followers);
    });
  });

  group('AppUser.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'rt-1',
        'email': 'rt@mail.com',
        'uni_email': 'rt@isik.edu.tr',
        'uni_email_verified': true,
        'username': 'rtuser',
        'display_name': 'RT User',
        'bio': 'Round trip bio',
        'avatar_url': null,
        'university_id': 'uni-rt',
        'university_name': 'Isik',
        'university_domain': 'isik.edu.tr',
        'role': 'verified',
        'followers': 5,
        'following': 3,
        'posts': 1,
      };

      final user1 = AppUser.fromJson(json);
      final exported = user1.toJson();
      final user2 = AppUser.fromJson(exported);

      expect(user2.id, user1.id);
      expect(user2.email, user1.email);
      expect(user2.username, user1.username);
      expect(user2.displayName, user1.displayName);
      expect(user2.role, user1.role);
      expect(user2.isEduUser, user1.isEduUser);
    });
  });

  // ---------------------------------------------------------------------------
  // University
  // ---------------------------------------------------------------------------
  group('University.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'uni-1',
        'name': 'Isik Universitesi',
        'short_name': 'ISIK',
        'domain': 'isik.edu.tr',
        'city': 'Istanbul',
        'logo_url': 'https://example.com/logo.png',
      };

      final uni = University.fromJson(json);

      expect(uni.id, 'uni-1');
      expect(uni.name, 'Isik Universitesi');
      expect(uni.shortName, 'ISIK');
      expect(uni.domain, 'isik.edu.tr');
      expect(uni.city, 'Istanbul');
      expect(uni.logoUrl, 'https://example.com/logo.png');
    });

    test('handles optional fields', () {
      final json = <String, dynamic>{
        'id': 'uni-2',
        'name': 'Test Uni',
        'domain': 'test.edu.tr',
      };

      final uni = University.fromJson(json);

      expect(uni.shortName, '');
      expect(uni.city, isNull);
      expect(uni.logoUrl, isNull);
    });
  });

  group('University.nameFromEmail', () {
    test('returns university name for known domain', () {
      expect(University.nameFromEmail('user@isik.edu.tr'), 'Işık Üniversitesi');
      expect(University.nameFromEmail('student@itu.edu.tr'),
          'İstanbul Teknik Üniversitesi');
      expect(University.nameFromEmail('ali@boun.edu.tr'),
          'Boğaziçi Üniversitesi');
    });

    test('returns null for unknown domain', () {
      expect(University.nameFromEmail('user@unknown.edu.tr'), isNull);
      expect(University.nameFromEmail('user@gmail.com'), isNull);
    });

    test('returns null for invalid email', () {
      expect(University.nameFromEmail('notanemail'), isNull);
      expect(University.nameFromEmail(''), isNull);
    });

    test('is case-insensitive on domain', () {
      expect(University.nameFromEmail('USER@ISIK.EDU.TR'), 'Işık Üniversitesi');
    });
  });

  group('University.domainFromEmail', () {
    test('returns domain for .edu.tr emails', () {
      expect(University.domainFromEmail('user@isik.edu.tr'), 'isik.edu.tr');
    });

    test('returns null for non-edu emails', () {
      expect(University.domainFromEmail('user@gmail.com'), isNull);
    });

    test('returns null for invalid email', () {
      expect(University.domainFromEmail('notanemail'), isNull);
    });
  });
}
