import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/chat/models/chat_model.dart';
import 'package:unipp/features/chat/services/chat_service.dart';
import 'package:unipp/features/chat/services/chat_socket_service.dart';

class ChatController extends GetxController {
  // ── Observable state ───────────────────────────────────────────────────────
  final RxList<ChatConversation> conversations = <ChatConversation>[].obs;
  final RxList<ChatConversation> filteredConversations =
      <ChatConversation>[].obs;
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isMessagesLoading = false.obs;
  final RxBool isTyping = false.obs;
  final Rxn<String> error = Rxn<String>();
  final RxString searchQuery = ''.obs;

  // Current conversation context
  final Rxn<String> currentConversationId = Rxn<String>();
  final Rxn<String> currentParticipantName = Rxn<String>();
  final Rxn<String> currentParticipantAvatar = Rxn<String>();
  final RxBool currentParticipantOnline = false.obs;

  // Text input controller for message compose
  final TextEditingController messageInputController = TextEditingController();

  Timer? _searchDebounce;
  StreamSubscription<Map<String, dynamic>>? _wsSub;

  @override
  void onInit() {
    super.onInit();
    fetchConversations();
    _connectWebSocket();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _wsSub?.cancel();
    messageInputController.dispose();
    super.onClose();
  }

  // ── WebSocket ──────────────────────────────────────────────────────────────

  Future<void> _connectWebSocket() async {
    final socket = Get.find<ChatSocketService>();
    await socket.connect();
    _wsSub = socket.messageStream.listen(_handleWsEvent);
  }

  void _handleWsEvent(Map<String, dynamic> event) {
    final eventType = event['event'] as String?;
    final data = event['data'];

    switch (eventType) {
      case 'message.new':
        if (data is Map<String, dynamic>) {
          final msg = ChatMessage.fromJson(data);
          // Add to current thread if it matches
          if (msg.conversationId == currentConversationId.value) {
            messages.add(msg);
          }
          // Update conversation list preview
          _updateConversationPreview(msg);
        }
        break;

      case 'message.read':
        // Optionally update read receipts
        break;

      default:
        break;
    }
  }

  void _updateConversationPreview(ChatMessage msg) {
    final idx = conversations.indexWhere(
      (c) => c.id == msg.conversationId,
    );
    if (idx >= 0) {
      conversations[idx] = conversations[idx].copyWith(
        lastMessage: msg.text,
        lastMessageTime: msg.createdAt,
        unreadCount: msg.isMe
            ? conversations[idx].unreadCount
            : conversations[idx].unreadCount + 1,
      );
      _applySearch();
    } else {
      // New conversation — refresh list
      fetchConversations();
    }
  }

  // ── Conversations ──────────────────────────────────────────────────────────

  Future<void> fetchConversations() async {
    isLoading.value = true;
    error.value = null;
    try {
      final service = Get.find<ChatService>();
      final result = await service.getConversations();
      conversations.value = result;
      _applySearch();
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Beklenmeyen bir hata olustu';
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _searchDebounce?.cancel();
    if (query.trim().isEmpty) {
      _applySearch();
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _applySearch();
    });
  }

  void _applySearch() {
    final query = searchQuery.value.toLowerCase().trim();
    if (query.isEmpty) {
      filteredConversations.value = List.from(conversations);
    } else {
      filteredConversations.value = conversations
          .where((c) => c.participantName.toLowerCase().contains(query))
          .toList();
    }
  }

  // ── Messages ───────────────────────────────────────────────────────────────

  Future<void> openConversation({
    required String conversationId,
    required String participantName,
    String? participantAvatar,
    bool isOnline = false,
  }) async {
    currentConversationId.value = conversationId;
    currentParticipantName.value = participantName;
    currentParticipantAvatar.value = participantAvatar;
    currentParticipantOnline.value = isOnline;
    await fetchMessages(conversationId);
  }

  Future<void> fetchMessages(String conversationId) async {
    isMessagesLoading.value = true;
    error.value = null;
    try {
      final service = Get.find<ChatService>();
      final result = await service.getMessages(conversationId);
      messages.value = result;
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Beklenmeyen bir hata olustu';
    } finally {
      isMessagesLoading.value = false;
    }
  }

  Future<void> sendMessage() async {
    final text = messageInputController.text.trim();
    if (text.isEmpty) return;
    final convId = currentConversationId.value;
    if (convId == null) return;

    messageInputController.clear();

    try {
      final service = Get.find<ChatService>();
      final sent = await service.sendMessage(convId, text);
      if (sent != null) {
        messages.add(sent);
        // Update the conversation list to reflect new last message
        _updateConversationPreview(sent);
      }
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Beklenmeyen bir hata olustu';
    }
  }

  /// Open or create a conversation with a user, then navigate to detail.
  Future<void> startConversationWith(String userId, String username,
      {String? avatarUrl}) async {
    try {
      final service = Get.find<ChatService>();
      final convId = await service.getOrCreateConversation(userId);
      if (convId != null) {
        await openConversation(
          conversationId: convId,
          participantName: username,
          participantAvatar: avatarUrl,
        );
      }
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Beklenmeyen bir hata olustu';
    }
  }
}
