import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';

class PostDetailScreen extends StatelessWidget {
  const PostDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text('Gönderi Detay', style: AppTextStyles.screenTitle),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
      ),
      body: const AppEmptyState(
        icon: Icons.article_outlined,
        title: 'Gönderi detay sayfası',
        subtitle: 'Yakın zamanda aktif olacak',
      ),
    );
  }
}
