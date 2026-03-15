import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_animations.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/chat/controllers/chat_controller.dart';
import 'package:unipp/features/chat/models/chat_model.dart';
import 'package:unipp/features/chat/services/chat_socket_service.dart';
import 'package:unipp/features/chat/widgets/message_bubble.dart';
import 'package:unipp/shared/widgets/app_back_button.dart';
import 'package:unipp/shared/widgets/app_bottom_sheet.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class ChatDetailScreen extends GetView<ChatController> {
  const ChatDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final socketService = Get.find<ChatSocketService>();

    return Scaffold(
      backgroundColor: AppColors.chatBg,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // ── Connection status banner ──────────────────────────────────
          Obx(() {
            if (socketService.isConnected.value) {
              return const SizedBox.shrink();
            }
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
                  SizedBox(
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
          }),

          // ── Message list ─────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isMessagesLoading.value) {
                return const AppLoadingIndicator();
              }
              if (controller.messages.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'Henüz mesaj yok',
                  subtitle: 'Bir mesaj göndererek sohbeti başlat',
                );
              }
              return _MessageListView(controller: controller);
            }),
          ),

          // ── Typing indicator ─────────────────────────────────────────
          Obx(() {
            if (!controller.isTyping) return const SizedBox.shrink();
            return Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.lg,
                  bottom: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _TypingIndicator(),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'yazıyor...',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          // ── Input bar ────────────────────────────────────────────────
          _buildInputBar(context),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.darkText,
      elevation: 0,
      leading: const AppBackButton(),
      title: Obx(() {
        return Row(
          children: [
            // ── Avatar ──
            Stack(
              children: [
                CircleAvatar(
                  radius: AppResponsive.of(context).scale(18),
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
                      width: AppResponsive.of(context).scale(10),
                      height: AppResponsive.of(context).scale(10),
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
            AppSpacing.hMd,

            // ── Name + status ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.currentParticipantName.value ?? '',
                    style: AppTextStyles.h5.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            ),
          ],
        );
      }),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam_outlined, size: 24),
          onPressed: () {
            AppSnackbar.warning('Yakında',
                message: 'Video arama özelliği yakında geliyor!');
          },
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, size: 22),
          onPressed: () => _showChatOptionsSheet(Get.context!),
        ),
      ],
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Attachment button
            IconButton(
              icon: const Icon(Icons.add_circle_outline,
                  color: AppColors.subtitleText, size: 24),
              onPressed: () => _showAttachmentPicker(context),
            ),

            // Text field
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: TextField(
                  controller: controller.messageInputController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 4,
                  minLines: 1,
                  onChanged: (_) => controller.sendTyping(),
                  decoration: InputDecoration(
                    hintText: 'Mesaj yaz...',
                    hintStyle: AppTextStyles.searchHint.copyWith(
                      color: AppColors.hintText,
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 10),
                  ),
                  style: AppTextStyles.body,
                ),
              ),
            ),

            AppSpacing.hXs,

            // Send button
            Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send,
                    color: AppColors.onPrimary, size: 20),
                onPressed: controller.sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Chat Options Bottom Sheet ─────────────────────────────────────────────
  void _showChatOptionsSheet(BuildContext context) {
    AppBottomSheet.show(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _OptionTile(
                icon: Icons.notifications_off_outlined,
                label: 'Sessize Al',
                onTap: () {
                  Get.back();
                  AppSnackbar.success('Sohbet sessize alındı');
                },
              ),
              _OptionTile(
                icon: Icons.block_outlined,
                label: 'Engelle',
                color: AppColors.error,
                onTap: () {
                  Get.back();
                  _showConfirmDialog(
                    context,
                    title: 'Kullanıcıyı Engelle',
                    message:
                        'Bu kullanıcıyı engellemek istediğine emin misin?',
                    confirmLabel: 'Engelle',
                    onConfirm: () {
                      AppSnackbar.success('Kullanıcı engellendi');
                    },
                  );
                },
              ),
              _OptionTile(
                icon: Icons.flag_outlined,
                label: 'Şikayet Et',
                onTap: () {
                  Get.back();
                  AppSnackbar.success('Şikayet bildirildi',
                      message: 'Geri bildiriminiz için teşekkürler');
                },
              ),
              const Divider(height: 1, indent: 56),
              _OptionTile(
                icon: Icons.delete_outline,
                label: 'Sohbeti Temizle',
                color: AppColors.error,
                onTap: () {
                  Get.back();
                  _showConfirmDialog(
                    context,
                    title: 'Sohbeti Temizle',
                    message:
                        'Tüm mesajlar silinecek. Bu işlem geri alınamaz.',
                    confirmLabel: 'Temizle',
                    onConfirm: () {
                      controller.messages.clear();
                      AppSnackbar.success('Sohbet temizlendi');
                    },
                  );
                },
          ),
        ],
      ),
    );
  }

  // ── Attachment Picker ─────────────────────────────────────────────────────
  void _showAttachmentPicker(BuildContext context) {
    AppBottomSheet.show(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _AttachmentOption(
                  icon: Icons.camera_alt,
                  label: 'Kamera',
                  color: AppColors.primary,
                  onTap: () {
                    Get.back();
                    AppSnackbar.warning('Yakında',
                        message: 'Kamera özelliği yakında!');
                  },
                ),
                _AttachmentOption(
                  icon: Icons.photo_library,
                  label: 'Galeri',
                  color: AppColors.accent,
                  onTap: () {
                    Get.back();
                    AppSnackbar.warning('Yakında',
                        message: 'Galeri özelliği yakında!');
                  },
                ),
                _AttachmentOption(
                  icon: Icons.insert_drive_file,
                  label: 'Dosya',
                  color: AppColors.warning,
                  onTap: () {
                    Get.back();
                    AppSnackbar.warning('Yakında',
                        message: 'Dosya paylaşımı yakında!');
                  },
                ),
                _AttachmentOption(
                  icon: Icons.location_on,
                  label: 'Konum',
                  color: AppColors.online,
                  onTap: () {
                    Get.back();
                    AppSnackbar.warning('Yakında',
                        message: 'Konum paylaşımı yakında!');
                  },
                ),
              ],
            ),
            AppSpacing.vLg,
          ],
        ),
      ),
    );
  }

  // ── Confirm Dialog ────────────────────────────────────────────────────────
  void _showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        title: Text(title, style: AppTextStyles.h5),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('İptal',
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              onConfirm();
            },
            child: Text(confirmLabel,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

}

// ── Message List with Auto-Scroll ────────────────────────────────────────────
class _MessageListView extends StatefulWidget {
  final ChatController controller;
  const _MessageListView({required this.controller});

  @override
  State<_MessageListView> createState() => _MessageListViewState();
}

class _MessageListViewState extends State<_MessageListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Listen to message list changes to auto-scroll
    ever(widget.controller.messages, (_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    // The ListView is reversed, so scrolling to 0.0 is the bottom (latest message)
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final messages = widget.controller.messages;
      return ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final msg = messages[messages.length - 1 - index];
          final showDate = _shouldShowDate(index, msg, messages);
          return Column(
            children: [
              if (showDate) _DateSeparator(date: msg.createdAt),
              MessageBubble(
                message: msg,
                onRetry: msg.status == MessageStatus.failed
                    ? () => widget.controller.retrySendMessage(msg.id)
                    : null,
              ),
            ],
          );
        },
      );
    });
  }

  bool _shouldShowDate(
      int reversedIndex, ChatMessage msg, List<ChatMessage> messages) {
    final realIndex = messages.length - 1 - reversedIndex;
    if (realIndex == 0) return true;
    final prev = messages[realIndex - 1];
    return msg.createdAt.day != prev.createdAt.day ||
        msg.createdAt.month != prev.createdAt.month ||
        msg.createdAt.year != prev.createdAt.year;
  }
}

// ── Option Tile ──────────────────────────────────────────────────────────────
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tileColor = color ?? AppColors.darkText;
    return ListTile(
      leading: Icon(icon, color: tileColor, size: 22),
      title: Text(label,
          style: AppTextStyles.body.copyWith(color: tileColor)),
      onTap: onTap,
    );
  }
}

// ── Attachment Option ────────────────────────────────────────────────────────
class _AttachmentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Builder(builder: (context) {
            final r = AppResponsive.of(context);
            return CircleAvatar(
            radius: r.scale(28),
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: r.scale(24)),
          );
          }),
          AppSpacing.vSm,
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.bodyText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Typing Indicator ────────────────────────────────────────────────────────
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) {
      return AnimationController(
        vsync: this,
        duration: AppAnimations.spring,
      );
    });
    _animations = _controllers.map((ctrl) {
      return Tween<double>(begin: 0, end: -6).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeInOut),
      );
    }).toList();

    // Staggered start
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 180), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.bubble),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return AnimatedBuilder(
            animation: _animations[i],
            builder: (_, __) => Transform.translate(
              offset: Offset(0, _animations[i].value),
              child: Container(
                margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.textTertiary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        }),
      ),
    );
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
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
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
