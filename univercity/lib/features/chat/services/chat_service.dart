import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/features/chat/models/chat_model.dart';

class ChatService {
  final ApiClient _api = Get.find<ApiClient>();

  // ── Conversations ──────────────────────────────────────────────────────────

  Future<List<ChatConversation>> getConversations() async {
    try {
      final response = await _api.get('/chat/conversations');
      final data = response.data as Map<String, dynamic>;
      final list = data['conversations'] as List<dynamic>? ?? [];
      return list
          .map((e) => ChatConversation.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (_) {
      // Fallback to mock data while backend is being deployed
      return _mockConversations();
    }
  }

  Future<String?> getOrCreateConversation(String recipientId) async {
    try {
      final response = await _api.post('/chat/conversations',
          data: {'recipient_id': recipientId});
      final data = response.data as Map<String, dynamic>;
      return data['conversation_id'] as String?;
    } on DioException catch (_) {
      return null;
    }
  }

  // ── Messages ───────────────────────────────────────────────────────────────

  Future<List<ChatMessage>> getMessages(String conversationId,
      {int limit = 50, int offset = 0}) async {
    try {
      final response = await _api.get(
        '/chat/conversations/$conversationId/messages',
        params: {'limit': limit, 'offset': offset},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['messages'] as List<dynamic>? ?? [];
      final msgs = list
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      // API returns DESC order; reverse to chronological for display
      return msgs.reversed.toList();
    } on DioException catch (_) {
      return _mockMessages[conversationId] ?? [];
    }
  }

  Future<ChatMessage?> sendMessage(String conversationId, String text) async {
    try {
      final response = await _api.post(
        '/chat/conversations/$conversationId/messages',
        data: {'content': text, 'type': 'text'},
      );
      return ChatMessage.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (_) {
      // Optimistic mock send for offline mode
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: conversationId,
        senderId: 'me',
        text: text,
        createdAt: DateTime.now(),
        isMe: true,
        status: MessageStatus.sent,
      );
    }
  }

  // ── Fallback mock data (used when backend is unavailable) ─────────────────

  List<ChatConversation> _mockConversations() => [
        ChatConversation(
          id: 'conv_1',
          participantId: 'user_2',
          participantName: 'Elif Yılmaz',
          lastMessage: 'Proje toplantısı saat kaçta?',
          lastMessageTime:
              DateTime.now().subtract(const Duration(minutes: 5)),
          unreadCount: 2,
          isOnline: true,
        ),
        ChatConversation(
          id: 'conv_2',
          participantId: 'user_3',
          participantName: 'Ahmet Kaya',
          lastMessage: 'Tamam, görüşürüz!',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
          unreadCount: 0,
          isOnline: false,
        ),
        ChatConversation(
          id: 'conv_3',
          participantId: 'user_4',
          participantName: 'Zeynep Demir',
          lastMessage: 'Ödev dosyasını atar mısın?',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
          unreadCount: 1,
          isOnline: true,
        ),
      ];

  final Map<String, List<ChatMessage>> _mockMessages = {
    'conv_1': [
      ChatMessage(
        id: 'msg_1',
        conversationId: 'conv_1',
        senderId: 'user_2',
        text: 'Selam, yarın proje toplantısı var',
        createdAt:
            DateTime.now().subtract(const Duration(hours: 2)),
        isMe: false,
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'msg_2',
        conversationId: 'conv_1',
        senderId: 'me',
        text: 'Evet, haberim var. Hazırlıkları yaptım',
        createdAt: DateTime.now()
            .subtract(const Duration(hours: 1, minutes: 45)),
        isMe: true,
        status: MessageStatus.read,
      ),
    ],
  };
}
