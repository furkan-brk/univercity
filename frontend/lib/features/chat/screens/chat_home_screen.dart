import 'package:flutter/material.dart';
class ChatHome extends StatelessWidget {
  static const String id = 'chat_home';
  const ChatHome({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mesajlar'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: const Center(child: Text('Mesajlar — Sprint 4 te WebSocket ile aktif')),
    );
  }
}
