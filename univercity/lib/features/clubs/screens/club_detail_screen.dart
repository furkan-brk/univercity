import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/clubs/controllers/club_controller.dart';
import 'package:unipp/features/clubs/models/club_model.dart';

class ClubDetailScreen extends StatefulWidget {
  const ClubDetailScreen({super.key});

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  final _controller = Get.find<ClubController>();

  @override
  void initState() {
    super.initState();
    final clubId = Get.arguments as String?;
    if (clubId != null) {
      _controller.fetchClub(clubId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Obx(() => Text(
              _controller.selectedClub.value?.name ?? 'Kulup Detay',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            )),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Obx(() {
        final club = _controller.selectedClub.value;
        if (_controller.isLoading.value && club == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (club == null) {
          return const Center(child: Text('Kulup bulunamadi'));
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(club),
              const SizedBox(height: 24),
              const Text(
                'Hakkinda',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                club.description,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              _buildMembersSection(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(Club club) {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.blue.shade50,
            backgroundImage:
                club.avatarUrl != null ? NetworkImage(club.avatarUrl!) : null,
            child: club.avatarUrl == null
                ? Text(
                    club.name.isNotEmpty ? club.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            club.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people, size: 16, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                '${club.memberCount} uye',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: () {
                if (club.isMember) {
                  _controller.leaveClub(club.id);
                } else {
                  _controller.joinClub(club.id);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    club.isMember ? Colors.red.shade50 : Colors.black,
                foregroundColor: club.isMember ? Colors.red : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                club.isMember ? 'Ayril' : 'Katil',
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersSection() {
    return Obx(() {
      final members = _controller.members;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Uyeler',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              Text(
                '${members.length}',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...members.map((m) => _MemberTile(member: m)),
        ],
      );
    });
  }
}

class _MemberTile extends StatelessWidget {
  final ClubMember member;
  const _MemberTile({required this.member});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.grey.shade200,
        backgroundImage:
            member.avatarUrl != null ? NetworkImage(member.avatarUrl!) : null,
        child: member.avatarUrl == null
            ? Text(
                member.username.isNotEmpty
                    ? member.username[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontWeight: FontWeight.w600),
              )
            : null,
      ),
      title: Text(
        member.username,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      trailing: member.role != 'member'
          ? Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                member.role,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.amber.shade800,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }
}
