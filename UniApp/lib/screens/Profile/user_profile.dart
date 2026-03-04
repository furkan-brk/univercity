// User Profile — Sprint 2 stub
import 'package:flutter/material.dart';
class UserProfile extends StatelessWidget {
  final String userId;
  const UserProfile({super.key, required this.userId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: const Center(child: Text('Kullanıcı profili — Sprint 2 de aktif olacak')),
    );
  }
}
