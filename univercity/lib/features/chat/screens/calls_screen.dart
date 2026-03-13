import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

enum _CallType { incoming, outgoing, missed }

class _CallEntry {
  final String name;
  final String? avatarUrl;
  final _CallType type;
  final String time;
  final String? duration;
  final bool isVideo;

  const _CallEntry({
    required this.name,
    // ignore: unused_element_parameter
    this.avatarUrl,
    required this.type,
    required this.time,
    this.duration,
    this.isVideo = false,
  });
}

// Mock data
const _mockCalls = <_CallEntry>[
  _CallEntry(
    name: 'Ahmet Yılmaz',
    type: _CallType.outgoing,
    time: '14:32',
    duration: '5:23',
  ),
  _CallEntry(
    name: 'Elif Demir',
    type: _CallType.incoming,
    time: '12:10',
    duration: '12:45',
    isVideo: true,
  ),
  _CallEntry(
    name: 'Mehmet Kaya',
    type: _CallType.missed,
    time: 'Dün',
  ),
  _CallEntry(
    name: 'Zeynep Çelik',
    type: _CallType.outgoing,
    time: 'Dün',
    duration: '2:11',
    isVideo: true,
  ),
  _CallEntry(
    name: 'Can Özkan',
    type: _CallType.missed,
    time: '2 gün önce',
  ),
  _CallEntry(
    name: 'Selin Arslan',
    type: _CallType.incoming,
    time: '3 gün önce',
    duration: '8:30',
  ),
];

class CallsChat extends StatelessWidget {
  static const String id = 'calls_chat';
  const CallsChat({super.key});

  @override
  Widget build(BuildContext context) {
    final missedCalls =
        _mockCalls.where((c) => c.type == _CallType.missed).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.darkText,
          elevation: 0,
          title: Text('Aramalar', style: AppTextStyles.navTitle),
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2.5,
            labelStyle: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: AppTextStyles.body,
            tabs: const [
              Tab(text: 'Tümü'),
              Tab(text: 'Cevapsız'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ── All calls ──
            _mockCalls.isEmpty
                ? const AppEmptyState(
                    icon: FontAwesomeIcons.phoneVolume,
                    title: 'Henüz arama yok',
                    subtitle: 'Arama geçmişin burada görünecek',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    itemCount: _mockCalls.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      indent: 76,
                      color: AppColors.divider,
                    ),
                    itemBuilder: (_, i) => _CallTile(call: _mockCalls[i]),
                  ),

            // ── Missed calls ──
            missedCalls.isEmpty
                ? const AppEmptyState(
                    icon: Icons.phone_missed,
                    title: 'Cevapsız arama yok',
                    subtitle: 'Cevapsız aramalar burada görünecek',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    itemCount: missedCalls.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      indent: 76,
                      color: AppColors.divider,
                    ),
                    itemBuilder: (_, i) =>
                        _CallTile(call: missedCalls[i]),
                  ),
          ],
        ),
      ),
    );
  }
}

class _CallTile extends StatelessWidget {
  final _CallEntry call;
  const _CallTile({required this.call});

  @override
  Widget build(BuildContext context) {
    final isMissed = call.type == _CallType.missed;

    IconData typeIcon;
    Color typeColor;
    switch (call.type) {
      case _CallType.incoming:
        typeIcon = Icons.call_received;
        typeColor = AppColors.online;
        break;
      case _CallType.outgoing:
        typeIcon = Icons.call_made;
        typeColor = AppColors.accent;
        break;
      case _CallType.missed:
        typeIcon = Icons.call_missed;
        typeColor = AppColors.error;
        break;
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: Builder(builder: (context) {
        final r = AppResponsive.of(context);
        return AppAvatar(
        url: call.avatarUrl,
        displayName: call.name,
        radius: r.scale(24),
      );
      }),
      title: Text(
        call.name,
        style: AppTextStyles.h6.copyWith(
          fontSize: 15,
          color: isMissed ? AppColors.error : AppColors.darkText,
          fontWeight: isMissed ? FontWeight.w600 : FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Row(
        children: [
          Icon(typeIcon, size: 14, color: typeColor),
          AppSpacing.hXs,
          Flexible(
            child: Text(
              call.duration != null
                  ? '${call.time} · ${call.duration}'
                  : call.time,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          call.isVideo ? Icons.videocam_outlined : Icons.phone_outlined,
          color: AppColors.primary,
          size: 22,
        ),
        onPressed: () {
          // TODO: Initiate call
        },
      ),
    );
  }
}
