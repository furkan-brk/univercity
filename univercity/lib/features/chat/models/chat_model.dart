// Chat — Sprint 4 stub (WebSocket implementasyonu gelecek)
import 'package:flutter/material.dart';

class PmScreen extends StatelessWidget {
  static const String id = 'chat_pm';
  final String selectedUser;
  final String profileUrl;
  final String name;

  const PmScreen({super.key, required this.selectedUser, required this.name, required this.profileUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: const Center(child: Text('Chat — Sprint 4 te aktif olacak')),
    );
  }
}
