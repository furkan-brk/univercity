import 'package:flutter/material.dart';
class NewMessageChat extends StatelessWidget {
  static const String id = 'new_message_chat';
  const NewMessageChat({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Mesaj'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: const Center(child: Text('Yeni mesaj — Sprint 4 te aktif')),
    );
  }
}
