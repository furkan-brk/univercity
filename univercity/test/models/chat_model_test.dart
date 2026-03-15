import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/chat/models/chat_model.dart';

void main() {
  // ---------------------------------------------------------------------------
  // ChatConversation
  // ---------------------------------------------------------------------------
  group('ChatConversation.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'conv-1',
        'participant_id': 'user-2',
        'participant_name': 'Ali',
        'participant_avatar': 'https://example.com/avatar.png',
        'last_message': 'Hello!',
        'last_message_time': '2026-03-14T10:30:00Z',
        'unread_count': 3,
        'is_online': true,
      };

      final conv = ChatConversation.fromJson(json);

      expect(conv.id, 'conv-1');
      expect(conv.participantId, 'user-2');
      expect(conv.participantName, 'Ali');
      expect(conv.participantAvatar, 'https://example.com/avatar.png');
      expect(conv.lastMessage, 'Hello!');
      expect(conv.lastMessageTime, DateTime.utc(2026, 3, 14, 10, 30));
      expect(conv.unreadCount, 3);
      expect(conv.isOnline, true);
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'conv-2',
        'participant_id': 'user-3',
        'participant_name': 'Ayse',
      };

      final conv = ChatConversation.fromJson(json);

      expect(conv.participantAvatar, isNull);
      expect(conv.lastMessage, isNull);
      expect(conv.lastMessageTime, isNull);
      expect(conv.unreadCount, 0);
      expect(conv.isOnline, false);
    });

    test('handles completely empty JSON', () {
      final conv = ChatConversation.fromJson(<String, dynamic>{});

      expect(conv.id, '');
      expect(conv.participantId, '');
      expect(conv.participantName, '');
    });
  });

  group('ChatConversation.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'conv-rt',
        'participant_id': 'user-1',
        'participant_name': 'Mehmet',
        'participant_avatar': null,
        'last_message': 'Test',
        'last_message_time': '2026-03-14T12:00:00.000Z',
        'unread_count': 0,
        'is_online': false,
      };

      final conv1 = ChatConversation.fromJson(json);
      final exported = conv1.toJson();
      final conv2 = ChatConversation.fromJson(exported);

      expect(conv2.id, conv1.id);
      expect(conv2.participantName, conv1.participantName);
      expect(conv2.lastMessage, conv1.lastMessage);
    });
  });

  group('ChatConversation.copyWith', () {
    test('updates specified fields only', () {
      final conv = ChatConversation.fromJson(<String, dynamic>{
        'id': 'c-1',
        'participant_id': 'p-1',
        'participant_name': 'User',
        'unread_count': 5,
        'is_online': false,
      });

      final updated = conv.copyWith(unreadCount: 0, isOnline: true);

      expect(updated.unreadCount, 0);
      expect(updated.isOnline, true);
      expect(updated.id, conv.id);
      expect(updated.participantId, conv.participantId);
      expect(updated.participantName, conv.participantName);
    });

    test('updates last message fields', () {
      final conv = ChatConversation.fromJson(<String, dynamic>{
        'id': 'c-2',
        'participant_id': 'p-2',
        'participant_name': 'User2',
        'last_message': 'Old message',
      });

      final now = DateTime.now();
      final updated = conv.copyWith(lastMessage: 'New message', lastMessageTime: now);

      expect(updated.lastMessage, 'New message');
      expect(updated.lastMessageTime, now);
    });
  });

  // ---------------------------------------------------------------------------
  // ChatMessage
  // ---------------------------------------------------------------------------
  group('ChatMessage.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'msg-1',
        'conversation_id': 'conv-1',
        'sender_id': 'user-1',
        'sender_username': 'testuser',
        'content': 'Hello world',
        'type': 'text',
        'created_at': '2026-03-14T10:00:00Z',
        'is_me': true,
        'status': 'delivered',
        'read_at': '2026-03-14T10:01:00Z',
        'reply_to_id': 'msg-0',
      };

      final msg = ChatMessage.fromJson(json);

      expect(msg.id, 'msg-1');
      expect(msg.conversationId, 'conv-1');
      expect(msg.senderId, 'user-1');
      expect(msg.senderUsername, 'testuser');
      expect(msg.content, 'Hello world');
      expect(msg.type, 'text');
      expect(msg.createdAt, DateTime.utc(2026, 3, 14, 10, 0));
      expect(msg.isMe, true);
      expect(msg.status, MessageStatus.delivered);
      expect(msg.readAt, DateTime.utc(2026, 3, 14, 10, 1));
      expect(msg.replyToId, 'msg-0');
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'msg-2',
        'conversation_id': 'conv-2',
        'sender_id': 'user-2',
        'content': 'Hi',
        'created_at': '2026-03-14T12:00:00Z',
        'is_me': false,
      };

      final msg = ChatMessage.fromJson(json);

      expect(msg.senderUsername, isNull);
      expect(msg.type, 'text');
      expect(msg.status, MessageStatus.sent);
      expect(msg.readAt, isNull);
      expect(msg.replyToId, isNull);
    });

    test('parses all MessageStatus values correctly', () {
      for (final entry in {
        'sending': MessageStatus.sending,
        'failed': MessageStatus.failed,
        'sent': MessageStatus.sent,
        'delivered': MessageStatus.delivered,
        'read': MessageStatus.read,
      }.entries) {
        final json = <String, dynamic>{
          'id': 'msg-status',
          'conversation_id': 'c',
          'sender_id': 's',
          'content': 'x',
          'created_at': '2026-01-01T00:00:00Z',
          'is_me': true,
          'status': entry.key,
        };
        final msg = ChatMessage.fromJson(json);
        expect(msg.status, entry.value,
            reason: 'status "${entry.key}" should parse to ${entry.value}');
      }
    });

    test('unknown status defaults to sent', () {
      final json = <String, dynamic>{
        'id': 'msg-unknown',
        'conversation_id': 'c',
        'sender_id': 's',
        'content': 'x',
        'created_at': '2026-01-01T00:00:00Z',
        'is_me': false,
        'status': 'unknown_value',
      };
      final msg = ChatMessage.fromJson(json);
      expect(msg.status, MessageStatus.sent);
    });

    test('handles completely empty JSON', () {
      final msg = ChatMessage.fromJson(<String, dynamic>{});

      expect(msg.id, '');
      expect(msg.conversationId, '');
      expect(msg.senderId, '');
      expect(msg.content, '');
      expect(msg.type, 'text');
      expect(msg.isMe, false);
      expect(msg.status, MessageStatus.sent);
    });
  });

  group('ChatMessage.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'msg-rt',
        'conversation_id': 'conv-rt',
        'sender_id': 'user-rt',
        'sender_username': 'roundtrip',
        'content': 'Round trip test',
        'type': 'text',
        'created_at': '2026-03-14T12:00:00.000Z',
        'is_me': true,
        'status': 'delivered',
        'read_at': null,
        'reply_to_id': null,
      };

      final msg1 = ChatMessage.fromJson(json);
      final exported = msg1.toJson();
      final msg2 = ChatMessage.fromJson(exported);

      expect(msg2.id, msg1.id);
      expect(msg2.content, msg1.content);
      expect(msg2.status, msg1.status);
      expect(msg2.isMe, msg1.isMe);
    });
  });

  group('ChatMessage.copyWith', () {
    test('updates status correctly', () {
      final msg = ChatMessage.fromJson(<String, dynamic>{
        'id': 'msg-copy',
        'conversation_id': 'c',
        'sender_id': 's',
        'content': 'Hello',
        'created_at': '2026-01-01T00:00:00Z',
        'is_me': true,
        'status': 'sending',
      });

      final updated = msg.copyWith(status: MessageStatus.delivered);

      expect(updated.status, MessageStatus.delivered);
      expect(updated.id, msg.id);
      expect(updated.content, msg.content);
      expect(updated.isMe, msg.isMe);
    });

    test('updates content', () {
      final msg = ChatMessage.fromJson(<String, dynamic>{
        'id': 'msg-edit',
        'conversation_id': 'c',
        'sender_id': 's',
        'content': 'Original',
        'created_at': '2026-01-01T00:00:00Z',
        'is_me': true,
      });

      final updated = msg.copyWith(content: 'Edited');
      expect(updated.content, 'Edited');
      expect(updated.id, msg.id);
    });
  });
}
