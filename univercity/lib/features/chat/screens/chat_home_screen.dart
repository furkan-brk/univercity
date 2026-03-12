import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/chat/controllers/chat_controller.dart';
import 'package:unipp/features/chat/models/chat_model.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_search_bar.dart';

class ChatHome extends GetView<ChatController> {
  const ChatHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text('Mesajlar', style: AppTextStyles.screenTitle),
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.video,
                size: 20, color: AppColors.darkText),
            onPressed: () => Get.toNamed(Routes.calls),
            tooltip: 'Aramalar',
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.penToSquare,
                size: 20, color: AppColors.darkText),
            onPressed: () => Get.toNamed(Routes.newMessage),
            tooltip: 'Yeni Mesaj',
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────────
          AppSearchBar(
            hint: 'Sohbet ara...',
            onChanged: controller.onSearchChanged,
          ),

          // ── Conversation list ──────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (controller.error.value != null) {
                return AppEmptyState(
                  icon: Icons.error_outline,
                  title: controller.error.value!,
                  onRefresh: controller.fetchConversations,
                  refreshLabel: 'Tekrar Dene',
                );
              }
              if (controller.filteredConversations.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'Henüz mesajın yok',
                  subtitle:
                      'Yeni bir sohbet başlatmak için\nsağ alttaki butona dokun',
                );
              }
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.fetchConversations,
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  itemCount: controller.filteredConversations.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    indent: 76,
                    color: AppColors.divider,
                  ),
                  itemBuilder: (context, index) {
                    final conversation =
                        controller.filteredConversations[index];
                    return _ConversationTile(conversation: conversation);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(Routes.newMessage),
        backgroundColor: AppColors.primary,
        elevation: 0,
        child: const Icon(Icons.message, color: AppColors.onPrimary),
      ),
    );
  }
}

// ── Conversation list tile ──────────────────────────────────────────────────
class _ConversationTile extends StatelessWidget {
  final ChatConversation conversation;
  const _ConversationTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChatController>();
    final hasUnread = conversation.unreadCount > 0;

    return InkWell(
      onTap: () {
        controller.openConversation(
          conversationId: conversation.id,
          participantName: conversation.participantName,
          participantAvatar: conversation.participantAvatar,
          isOnline: conversation.isOnline,
        );
        Get.toNamed(Routes.chatDetail);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            // ── Avatar with online indicator ──
            Stack(
              children: [
                AppAvatar(
                  url: conversation.participantAvatar,
                  displayName: conversation.participantName,
                  radius: 26,
                ),
                if (conversation.isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),

            // ── Name + last message ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.participantName,
                    style: AppTextStyles.h6.copyWith(
                      fontSize: 15,
                      fontWeight:
                          hasUnread ? FontWeight.w700 : FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    conversation.lastMessage ?? 'Henüz mesaj yok',
                    style: AppTextStyles.bodySm.copyWith(
                      color: hasUnread
                          ? AppColors.bodyText
                          : AppColors.textSecondary,
                      fontWeight:
                          hasUnread ? FontWeight.w500 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // ── Time + unread badge ──
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(conversation.lastMessageTime),
                  style: AppTextStyles.timestamp.copyWith(
                    color: hasUnread
                        ? AppColors.primary
                        : AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (hasUnread)
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${conversation.unreadCount}',
                      style: AppTextStyles.smallLabel.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk';
    if (diff.inHours < 24) return '${diff.inHours}sa';
    if (diff.inDays < 7) return '${diff.inDays}g';
    return '${time.day}.${time.month}';
  }
}
