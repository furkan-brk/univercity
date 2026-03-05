// Comments — Sprint 2 stub
import 'package:flutter/material.dart';
class CommentsPage extends StatelessWidget {
  static const String id = 'comments';
  final String postId;
  const CommentsPage({super.key, required this.postId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yorumlar'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: const Center(child: Text('Yorumlar — Sprint 2 de aktif olacak')),
    );
  }
}
