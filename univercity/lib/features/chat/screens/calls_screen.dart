import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

class CallsChat extends StatelessWidget {
  static const String id = 'calls_chat';
  const CallsChat({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text(
          'Aramalar',
          style: AppTextStyles.navTitle,
        ),
      ),
      body: const AppEmptyState(
        icon: FontAwesomeIcons.phoneVolume,
        title: 'Sesli ve Görüntülü Aramalar',
        subtitle: 'Sesli arama özelliği Sprint 5\'te gelecek.\n'
            'Şimdilik mesajlaşmaya devam edebilirsin.',
      ),
    );
  }
}
