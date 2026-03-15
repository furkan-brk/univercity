import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/core/auth/auth_manager.dart';
import 'package:unipp/features/chat/models/chat_model.dart';
import 'package:unipp/features/chat/services/chat_service.dart';
import 'package:unipp/features/chat/services/chat_socket_service.dart';

class ChatController extends GetxController {
  // ── Dependencies ──────────────────────────────────────────────────────────
  final ChatSocketService _socketService = Get.find<ChatSocketService>();
  final ChatService _chatService = Get.find<ChatService>();

  // ── Observable state ──────────────────────────────────────────────────────
  final RxList<ChatConversation> conversations = <ChatConversation>[].obs;
  final RxList<ChatConversation> filteredConversations =
      <ChatConversation>[].obs;
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isMessagesLoading = false.obs;
  final Rxn<String> error = Rxn<String>();
  final RxString searchQuery = ''.obs;

  // Current conversation context
  final Rxn<String> currentConversationId = Rxn<String>();
  final Rxn<String> currentParticipantName = Rxn<String>();
  final Rxn<String> currentParticipantAvatar = Rxn<String>();
  final RxBool currentParticipantOnline = false.obs;

  // Typing indicators: conversationId -> true when remote user is typing
  final RxMap<String, bool> typingUsers = <String, bool>{}.obs;

  /// Whether the remote participant in the current conversation is typing.
  bool get isTyping =>
      currentConversationId.value != null &&
      (typingUsers[currentConversationId.value] ?? false);

  // Text input controller for message compose
  final TextEditingController messageInputController = TextEditingController();

  // ── Internal state ────────────────────────────────────────────────────────
  Timer? _searchDebounce;
  StreamSubscription<Map<String, dynamic>>? _wsSub;
  Timer? _typingDebounce;
  String? _currentUserId;
  String? _currentUsername;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _loadCurrentUser();
    _socketService.connect();
    _listenToSocket();
    fetchConversations();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _wsSub?.cancel();
    _typingDebounce?.cancel();
    messageInputController.dispose();
    super.onClose();
  }

  Future<void> _loadCurrentUser() async {
    final authManager = Get.find<AuthManager>();
    final user = await authManager.getCurrentUser();
    if (user != null) {
      _currentUserId = user.id;
      _currentUsername = user.username;
    }
  }

  // ── WebSocket ─────────────────────────────────────────────────────────────

  void _listenToSocket() {
    _wsSub = _socketService.messageStream.listen(_handleWsEvent);
  }

  void _handleWsEvent(Map<String, dynamic> event) {
    final eventType = event['event'] as String?;
    final data = event['data'];
    if (eventType == null || data == null) return;

    switch (eventType) {
      case 'message.new':
        if (data is Map<String, dynamic>) {
          _handleNewMessage(data);
        }
        break;
      case 'typing':
        if (data is Map<String, dynamic>) {
          _handleTyping(data);
        }
        break;
      case 'message.delivered':
        if (data is Map<String, dynamic>) {
          _handleDelivered(data);
        }
        break;
      case 'message.read':
        if (data is Map<String, dynamic>) {
          _handleRead(data);
        }
        break;
      default:
        break;
    }
  }

  void _handleNewMessage(Map<String, dynamic> data) {
    final msg = ChatMessage.fromJson(data);
    // Add to current conversation messages if viewing that conversation
    if (msg.conversationId == currentConversationId.value) {
      // Avoid duplicates from optimistic update — the server-confirmed message
      // will replace the temp one in sendMessage(), so only add here if it's
      // from the remote participant (not our own echo).
      if (!msg.isMe) {
        messages.add(msg);
      }
    }
    // Update conversation list preview
    _updateConversationPreview(msg);
  }

  void _handleTyping(Map<String, dynamic> data) {
    final convId = data['conversation_id'] as String?;
    final senderId = data['sender_id'] as String?;
    // Ignore our own typing echo
    if (convId == null || senderId == _currentUserId) return;

    typingUsers[convId] = true;
    // Auto-clear after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      typingUsers.remove(convId);
    });
  }

  void _handleDelivered(Map<String, dynamic> data) {
    final messageId = data['message_id'] as String?;
    if (messageId == null) return;
    final idx = messages.indexWhere((m) => m.id == messageId);
    if (idx != -1 && messages[idx].isMe) {
      messages[idx] = messages[idx].copyWith(status: MessageStatus.delivered);
    }
  }

  void _handleRead(Map<String, dynamic> data) {
    final messageId = data['message_id'] as String?;
    final conversationId = data['conversation_id'] as String?;

    if (messageId != null) {
      // Single message read receipt
      final idx = messages.indexWhere((m) => m.id == messageId);
      if (idx != -1 && messages[idx].isMe) {
        messages[idx] = messages[idx].copyWith(
          status: MessageStatus.read,
          readAt: DateTime.now(),
        );
      }
    } else if (conversationId != null) {
      // Bulk read — mark all our messages in the conversation as read
      for (int i = 0; i < messages.length; i++) {
        if (messages[i].isMe &&
            messages[i].conversationId == conversationId &&
            messages[i].status != MessageStatus.read) {
          messages[i] = messages[i].copyWith(
            status: MessageStatus.read,
            readAt: DateTime.now(),
          );
        }
      }
    }
  }

  /// Send a typing indicator via WebSocket (debounced to avoid flooding).
  void sendTyping() {
    final convId = currentConversationId.value;
    if (convId == null) return;

    // Only send once per 2 seconds
    if (_typingDebounce?.isActive ?? false) return;
    _socketService.send({
      'type': 'typing',
      'conversation_id': convId,
    });
    _typingDebounce = Timer(const Duration(seconds: 2), () {});
  }

  // ── Conversations ─────────────────────────────────────────────────────────

  Future<void> fetchConversations() async {
    isLoading.value = true;
    error.value = null;
    try {
      final result = await _chatService.getConversations();
      conversations.value = result;
      _applySearch();
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Beklenmeyen bir hata oluştu';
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

  void _updateConversationPreview(ChatMessage msg) {
    final idx = conversations.indexWhere(
      (c) => c.id == msg.conversationId,
    );
    if (idx >= 0) {
      conversations[idx] = conversations[idx].copyWith(
        lastMessage: msg.content,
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

  // ── Messages ──────────────────────────────────────────────────────────────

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
    // Clear typing state for the conversation being opened
    typingUsers.remove(conversationId);
    await fetchMessages(conversationId);
  }

  Future<void> fetchMessages(String conversationId) async {
    isMessagesLoading.value = true;
    error.value = null;
    try {
      final result = await _chatService.getMessages(conversationId);
      messages.value = result;
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      isMessagesLoading.value = false;
    }
  }

  /// Sends a message with optimistic update.
  ///
  /// 1. Creates a temporary local message with `sending` status.
  /// 2. Sends via REST API (backend saves and broadcasts via WS to recipient).
  /// 3. Replaces temp message with server-confirmed message on success.
  /// 4. Marks as `failed` on error so user can retry.
  Future<void> sendMessage() async {
    final text = messageInputController.text.trim();
    if (text.isEmpty) return;
    final convId = currentConversationId.value;
    if (convId == null) return;

    messageInputController.clear();

    // Optimistic update — add temp message immediately
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMessage = ChatMessage(
      id: tempId,
      conversationId: convId,
      senderId: _currentUserId ?? '',
      senderUsername: _currentUsername,
      content: text,
      type: 'text',
      isMe: true,
      status: MessageStatus.sending,
      createdAt: DateTime.now(),
    );
    messages.add(tempMessage);

    try {
      final sent = await _chatService.sendMessage(convId, text);
      // Replace temp message with server-confirmed message
      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        if (sent != null) {
          messages[index] = sent;
        } else {
          // Server returned null — mark as sent anyway
          messages[index] = tempMessage.copyWith(status: MessageStatus.sent);
        }
      }
      // Update conversation list preview
      if (sent != null) {
        _updateConversationPreview(sent);
      }
    } on ApiException catch (e) {
      // Mark message as failed
      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        messages[index] = tempMessage.copyWith(status: MessageStatus.failed);
      }
      error.value = e.message;
    } catch (_) {
      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        messages[index] = tempMessage.copyWith(status: MessageStatus.failed);
      }
    }
  }

  /// Retries sending a failed message.
  Future<void> retrySendMessage(String messageId) async {
    final index = messages.indexWhere((m) => m.id == messageId);
    if (index == -1) return;

    final failedMsg = messages[index];
    if (failedMsg.status != MessageStatus.failed) return;

    final convId = failedMsg.conversationId;

    // Mark as sending again
    messages[index] = failedMsg.copyWith(status: MessageStatus.sending);

    try {
      final sent = await _chatService.sendMessage(convId, failedMsg.content);
      if (sent != null) {
        messages[index] = sent;
        _updateConversationPreview(sent);
      } else {
        messages[index] = failedMsg.copyWith(status: MessageStatus.sent);
      }
    } catch (_) {
      messages[index] = failedMsg.copyWith(status: MessageStatus.failed);
    }
  }

  /// Open or create a conversation with a user, then navigate to detail.
  Future<void> startConversationWith(String userId, String username,
      {String? avatarUrl}) async {
    try {
      final convId = await _chatService.getOrCreateConversation(userId);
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
      error.value = 'Beklenmeyen bir hata oluştu';
    }
  }
}
