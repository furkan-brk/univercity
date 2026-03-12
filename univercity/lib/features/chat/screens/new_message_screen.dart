import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/chat/controllers/chat_controller.dart';
import 'package:unipp/features/profile/services/user_service.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_search_bar.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

class NewMessageChat extends StatefulWidget {
  const NewMessageChat({super.key});

  @override
  State<NewMessageChat> createState() => _NewMessageChatState();
}

class _NewMessageChatState extends State<NewMessageChat> {
  final _searchCtrl = TextEditingController();
  final _userService = Get.find<UserService>();
  List<AppUser> _results = [];
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(query));
  }

  Future<void> _search(String query) async {
    setState(() => _isSearching = true);
    final results = await _userService.searchUsers(query.trim());
    if (mounted) {
      setState(() {
        _results = results;
        _isSearching = false;
      });
    }
  }

  Future<void> _onUserTap(AppUser user) async {
    final chatController = Get.find<ChatController>();
    // Get or create real conversation via backend API, then navigate
    await chatController.startConversationWith(
      user.id,
      user.displayName,
      avatarUrl: user.avatarUrl,
    );
    if (chatController.currentConversationId.value != null) {
      Get.offNamed(Routes.chatDetail)?.ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text(
          'Yeni Mesaj',
          style: AppTextStyles.screenTitle,
        ),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────────
          AppSearchBar(
            controller: _searchCtrl,
            hint: 'Kullanici ara...',
            onChanged: _onChanged,
            onClear: () => _onChanged(''),
          ),

          // ── Results ────────────────────────────────────────────────────
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isSearching) {
      return ListView.builder(
        itemCount: 5,
        itemBuilder: (_, __) => const ListTileSkeleton(),
      );
    }

    if (_searchCtrl.text.trim().isEmpty) {
      return const AppEmptyState(
        icon: Icons.person_search,
        title: 'Mesaj gondermek istedigin kisiy ara',
        subtitle: 'Isim veya kullanici adi ile arayabilirsin',
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Text(
          '"${_searchCtrl.text}" icin sonuc bulunamadi',
          style: AppTextStyles.body.copyWith(
            color: AppColors.subtitleText,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, i) {
        final user = _results[i];
        return ListTile(
          onTap: () => _onUserTap(user).ignore(),
          leading: AppAvatar(
            url: user.avatarUrl,
            displayName: user.displayName,
            radius: 24,
          ),
          title: Text(
            user.displayName,
            style: AppTextStyles.h6,
          ),
          subtitle: Text(
            '@${user.username}',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.subtitleText,
            ),
          ),
          trailing: user.universityName != null
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.school,
                          size: 12, color: AppColors.accent),
                      const SizedBox(width: 4),
                      Text(
                        user.universityName!,
                        style: AppTextStyles.smallLabel.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        );
      },
    );
  }
}
