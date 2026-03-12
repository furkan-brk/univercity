import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/chat/controllers/chat_controller.dart';
import 'package:unipp/features/chat/models/chat_model.dart';
import 'package:unipp/features/chat/widgets/message_bubble.dart';

class ChatDetailScreen extends GetView<ChatController> {
  const ChatDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Message list ────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isMessagesLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.messages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_outline,
                          size: 48, color: AppColors.iconLight),
                      const SizedBox(height: 12),
                      Text(
                        'Henüz mesaj yok',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.hintText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bir mesaj göndererek sohbeti başlat',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.hintText,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                reverse: true,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  // Reverse index since list is reversed
                  final msg = controller
                      .messages[controller.messages.length - 1 - index];
                  final showDate = _shouldShowDate(index, msg);
                  return Column(
                    children: [
                      if (showDate) _DateSeparator(date: msg.createdAt),
                      // BUG #1 FIX: Use unified MessageBubble instead of inline _MessageBubble
                      MessageBubble(message: msg),
                    ],
                  );
                },
              );
            }),
          ),

          // ── Input bar ──────────────────────────────────────────────────
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.darkText,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(CupertinoIcons.back, size: 20),
        onPressed: () => Get.back(),
      ),
      title: Obx(() {
        return Row(
          children: [
            // ── Avatar ──
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.avatarFallbackBg,
                  backgroundImage:
                      controller.currentParticipantAvatar.value != null
                          ? NetworkImage(
                              controller.currentParticipantAvatar.value!)
                          : null,
                  child: controller.currentParticipantAvatar.value == null
                      ? Text(
                          (controller.currentParticipantName.value ?? '?')
                              .substring(0, 1)
                              .toUpperCase(),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : null,
                ),
                if (controller.currentParticipantOnline.value)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 10),

            // ── Name + status ──
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.currentParticipantName.value ?? '',
                  style: AppTextStyles.h5.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  controller.currentParticipantOnline.value
                      ? 'Çevrimiçi'
                      : 'Çevrimdışı',
                  style: AppTextStyles.smallLabel.copyWith(
                    fontWeight: FontWeight.w400,
                    color: controller.currentParticipantOnline.value
                        ? AppColors.online
                        : AppColors.hintText,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam_outlined, size: 24),
          onPressed: () {
            // TODO: video call
          },
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, size: 22),
          onPressed: () {
            // TODO: chat options
          },
        ),
      ],
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardBorder,
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Attachment button
            IconButton(
              icon: const Icon(Icons.attach_file,
                  color: AppColors.subtitleText, size: 22),
              onPressed: () {
                // TODO: attachment picker
              },
            ),

            // Text field
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: TextField(
                  controller: controller.messageInputController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 4,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'Mesaj yaz...',
                    hintStyle: AppTextStyles.searchHint.copyWith(
                      color: AppColors.hintText,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  style: AppTextStyles.body,
                ),
              ),
            ),

            const SizedBox(width: 4),

            // Send button
            Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: AppColors.onPrimary, size: 20),
                onPressed: controller.sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowDate(int reversedIndex, ChatMessage msg) {
    final realIndex = controller.messages.length - 1 - reversedIndex;
    if (realIndex == 0) return true;
    final prev = controller.messages[realIndex - 1];
    return msg.createdAt.day != prev.createdAt.day ||
        msg.createdAt.month != prev.createdAt.month ||
        msg.createdAt.year != prev.createdAt.year;
  }
}

// ── Date separator ──────────────────────────────────────────────────────────
class _DateSeparator extends StatelessWidget {
  final DateTime date;
  const _DateSeparator({required this.date});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = date.day == now.day &&
        date.month == now.month &&
        date.year == now.year;

    // BUG #5 FIX: Use subtract instead of day-1 for correct month boundary handling
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = date.day == yesterday.day &&
        date.month == yesterday.month &&
        date.year == yesterday.year;

    String label;
    if (isToday) {
      label = 'Bugün';
    } else if (isYesterday) {
      label = 'Dün';
    } else {
      label = '${date.day}.${date.month}.${date.year}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.cardBorder,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: AppTextStyles.smallLabel.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.iconDefault,
            ),
          ),
        ),
      ),
    );
  }
}
