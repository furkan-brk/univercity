import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/clubs/controllers/club_controller.dart';
import 'package:unipp/shared/widgets/app_chip.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class CreateClubScreen extends StatefulWidget {
  const CreateClubScreen({super.key});

  @override
  State<CreateClubScreen> createState() => _CreateClubScreenState();
}

class _CreateClubScreenState extends State<CreateClubScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isCreating = false;
  String _selectedCategory = 'Genel';
  bool _isPrivate = false;

  static const _categories = [
    'Genel',
    'Akademik',
    'Spor',
    'Sanat',
    'Teknoloji',
    'Müzik',
    'Sosyal',
    'Gönüllülük',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isCreating = true);
    try {
      await Get.find<ClubController>().createClub(
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
      );
    } catch (_) {
      // Controller handles error
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.hintText),
      filled: true,
      fillColor: AppColors.sectionBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
    );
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
          'Kulüp Oluştur',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            // ── Logo upload area ──
            Center(
              child: GestureDetector(
                onTap: () {
                  AppSnackbar.warning('Yakında',
                      message: 'Logo yükleme özelliği yakında!');
                },
                child: Builder(builder: (context) {
                  final r = AppResponsive.of(context);
                  return Container(
                  width: r.scale(100),
                  height: r.scale(100),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.sectionBg,
                    border: Border.all(
                      color: AppColors.cardBorder,
                      width: 1.5,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt_outlined,
                          size: r.scale(28), color: AppColors.hintText),
                      const SizedBox(height: 4),
                      const Text(
                        'Logo',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.hintText,
                        ),
                      ),
                    ],
                  ),
                );
                }),
              ),
            ),
            AppSpacing.vXxl,

            // ── Name ──
            _SectionLabel('Kulüp Adı'),
            AppSpacing.vSm,
            TextFormField(
              controller: _nameCtrl,
              decoration: _inputDecoration('Kulüp adını girin'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Kulüp adı zorunlu' : null,
            ),
            AppSpacing.vXl,

            // ── Description ──
            _SectionLabel('Açıklama'),
            AppSpacing.vSm,
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: _inputDecoration('Kulüp hakkında bilgi verin...'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Açıklama zorunlu' : null,
            ),
            AppSpacing.vXl,

            // ── Category ──
            _SectionLabel('Kategori'),
            AppSpacing.vSm,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _categories.map((cat) {
                return AppChip(
                  label: cat,
                  isSelected: _selectedCategory == cat,
                  onTap: () => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
            AppSpacing.vXl,

            // ── Privacy ──
            _SectionLabel('Gizlilik'),
            AppSpacing.vSm,
            Row(
              children: [
                Expanded(
                  child: AppChip(
                    label: 'Açık',
                    isSelected: !_isPrivate,
                    onTap: () => setState(() => _isPrivate = false),
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: AppChip(
                    label: 'Kapalı',
                    isSelected: _isPrivate,
                    onTap: () => setState(() => _isPrivate = true),
                  ),
                ),
              ],
            ),
            AppSpacing.vSm,
            Text(
              _isPrivate
                  ? 'Sadece onaylanan üyeler katılabilir'
                  : 'Herkes katılabilir',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            AppSpacing.vXxl,

            // ── Submit ──
            Builder(builder: (context) {
              final r = AppResponsive.of(context);
              return SizedBox(
              width: double.infinity,
              height: r.scale(52),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.searchBar),
                  ),
                  elevation: 0,
                ),
                onPressed: _isCreating ? null : _create,
                child: _isCreating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Kulüp Oluştur',
                        style: AppTextStyles.buttonLabel.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
              ),
            );
            }),
            AppSpacing.vXxxl,
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
