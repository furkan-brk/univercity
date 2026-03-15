import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket service for real-time chat events.
///
/// Connects to the chat service WS endpoint with a JWT token via query param.
/// Broadcasts incoming events to listeners via [messageStream].
/// Handles app lifecycle transitions (pause/resume) to conserve resources.
///
/// Usage:
/// ```dart
/// final socket = Get.find<ChatSocketService>();
/// await socket.connect();
/// socket.messageStream.listen((event) { ... });
/// socket.disconnect();
/// ```
class ChatSocketService extends GetxService with WidgetsBindingObserver {
  static const String _envWsUrl = String.fromEnvironment('WS_BASE_URL');

  static String get _baseWsUrl {
    if (_envWsUrl.isNotEmpty) return _envWsUrl;
    if (!kIsWeb && Platform.isAndroid) {
      return 'ws://10.0.2.2:8000/api/v1';
    }
    return 'ws://localhost:8000/api/v1';
  }

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;
  final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  static const int _maxReconnectAttempts = 5;

  /// Stream of incoming WS events: `{ event: String, data: Map }`
  Stream<Map<String, dynamic>> get messageStream => _controller.stream;

  final isConnected = false.obs;

  /// Connects to the chat WS endpoint using the stored access token.
  Future<void> connect() async {
    if (isConnected.value) return;

    final token = await _storage.read(key: 'access_token');
    if (token == null) return;

    try {
      final uri = Uri.parse('$_baseWsUrl/chat/ws?token=$token');
      _channel = WebSocketChannel.connect(uri);

      // Wait for the WebSocket handshake to complete before marking connected
      await _channel!.ready;
      isConnected.value = true;
      _reconnectAttempts = 0;

      _channelSubscription = _channel!.stream.listen(
        (raw) {
          try {
            final data = jsonDecode(raw as String) as Map<String, dynamic>;
            _controller.add(data);
          } catch (_) {
            // Ignore malformed frames
          }
        },
        onDone: () {
          isConnected.value = false;
          _scheduleReconnect();
        },
        onError: (_) {
          isConnected.value = false;
          _scheduleReconnect();
        },
      );
    } catch (_) {
      isConnected.value = false;
      _scheduleReconnect();
    }
  }

  /// Schedules a reconnection attempt with exponential backoff.
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) return;
    _reconnectTimer?.cancel();
    final delaySec = math.min(30, 2 * math.pow(2, _reconnectAttempts)).toInt();
    _reconnectAttempts++;
    _reconnectTimer = Timer(Duration(seconds: delaySec), () {
      connect();
    });
  }

  /// Sends a JSON-encodable payload through the WebSocket.
  ///
  /// Silently no-ops if not connected.
  void send(Map<String, dynamic> data) {
    if (_channel != null && isConnected.value) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  /// Disconnects the WebSocket but keeps the stream controller alive.
  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = _maxReconnectAttempts; // Prevent auto-reconnect
    _channelSubscription?.cancel();
    _channelSubscription = null;
    _channel?.sink.close();
    _channel = null;
    isConnected.value = false;
  }

  // ── App Lifecycle ──────────────────────────────────────────────────────────

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      disconnect();
    } else if (state == AppLifecycleState.resumed) {
      _reconnectAttempts = 0;
      connect();
    }
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _reconnectTimer?.cancel();
    disconnect();
    _controller.close();
    super.onClose();
  }
}
