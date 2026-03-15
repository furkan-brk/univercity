import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/chat/controllers/chat_controller.dart';
import 'package:unipp/features/chat/services/chat_socket_service.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_conversation_tile.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_search_bar.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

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
          // ── Connection status banner ───────────────────────────────────
          _buildConnectionBanner(),

          // ── Search bar ─────────────────────────────────────────────────
          AppSearchBar(
            hint: 'Sohbet ara...',
            onChanged: controller.onSearchChanged,
          ),

          // ── Conversation list (uses AppConversationTile) ────────────────
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return ListView.builder(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  itemCount: 8,
                  itemBuilder: (_, __) => const ListTileSkeleton(),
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
                    return Dismissible(
                      key: ValueKey(conversation.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: AppSpacing.xxl),
                        color: AppColors.error,
                        child: const Icon(Icons.delete_outline,
                            color: AppColors.white, size: 24),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            title: Text('Sohbeti Sil',
                                style: AppTextStyles.h5),
                            content: Text(
                                '${conversation.participantName} ile sohbet silinecek.',
                                style: AppTextStyles.body),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: Text('İptal',
                                    style: AppTextStyles.body.copyWith(
                                        color: AppColors.textSecondary)),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: Text('Sil',
                                    style: AppTextStyles.body.copyWith(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        controller.conversations
                            .removeWhere((c) => c.id == conversation.id);
                        controller.filteredConversations
                            .removeWhere((c) => c.id == conversation.id);
                        AppSnackbar.success('Sohbet silindi');
                      },
                      child: AppConversationTile(
                        participantName: conversation.participantName,
                        participantAvatar: conversation.participantAvatar,
                        lastMessage: conversation.lastMessage,
                        lastMessageTime: conversation.lastMessageTime,
                        unreadCount: conversation.unreadCount,
                        isOnline: conversation.isOnline,
                        onTap: () {
                          controller.openConversation(
                            conversationId: conversation.id,
                            participantName: conversation.participantName,
                            participantAvatar: conversation.participantAvatar,
                            isOnline: conversation.isOnline,
                          );
                          Get.toNamed(Routes.chatDetail);
                        },
                      ),
                    );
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

  Widget _buildConnectionBanner() {
    final socketService = Get.find<ChatSocketService>();
    return Obx(() {
      if (socketService.isConnected.value) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        color: AppColors.warningLight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.warningBorder,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Bağlanıyor...',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.warningBorder,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    });
  }
}
