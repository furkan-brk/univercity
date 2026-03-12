import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket service for real-time chat events.
///
/// Connects to the chat service WS endpoint with a JWT token via query param.
/// Broadcasts incoming events to listeners via [messageStream].
///
/// Usage:
/// ```dart
/// final socket = Get.find<ChatSocketService>();
/// await socket.connect();
/// socket.messageStream.listen((event) { ... });
/// socket.disconnect();
/// ```
class ChatSocketService extends GetxService {
  static const String _baseWsUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://10.0.2.2:8000/api/v1',
  );

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;

  /// Stream of incoming WS events: `{ event: String, data: Map }`
  Stream<Map<String, dynamic>> get messageStream =>
      _controller?.stream ?? const Stream.empty();

  final isConnected = false.obs;

  /// Connects to the chat WS endpoint using the stored access token.
  Future<void> connect() async {
    if (isConnected.value) return;

    final token = await _storage.read(key: 'access_token');
    if (token == null) return;

    try {
      final uri = Uri.parse('$_baseWsUrl/chat/ws?token=$token');
      _channel = WebSocketChannel.connect(uri);
      _controller = StreamController<Map<String, dynamic>>.broadcast();

      isConnected.value = true;

      _channel!.stream.listen(
        (raw) {
          try {
            final data = jsonDecode(raw as String) as Map<String, dynamic>;
            _controller?.add(data);
          } catch (_) {
            // Ignore malformed frames
          }
        },
        onDone: () {
          isConnected.value = false;
        },
        onError: (_) {
          isConnected.value = false;
        },
      );
    } catch (_) {
      isConnected.value = false;
    }
  }

  /// Disconnects and cleans up resources.
  void disconnect() {
    _channel?.sink.close();
    _controller?.close();
    _channel = null;
    _controller = null;
    isConnected.value = false;
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
}
