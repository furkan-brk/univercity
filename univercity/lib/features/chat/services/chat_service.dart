import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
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
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String?> getOrCreateConversation(String recipientId) async {
    try {
      final response = await _api.post('/chat/conversations',
          data: {'recipient_id': recipientId});
      final data = response.data as Map<String, dynamic>;
      return data['conversation_id'] as String?;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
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
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ChatMessage?> sendMessage(String conversationId, String text) async {
    try {
      final response = await _api.post(
        '/chat/conversations/$conversationId/messages',
        data: {'content': text, 'type': 'text'},
      );
      return ChatMessage.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
