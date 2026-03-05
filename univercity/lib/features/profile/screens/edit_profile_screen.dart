import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _bioCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().user.value;
    _displayNameCtrl = TextEditingController(text: user?.displayName ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profileController = Get.find<ProfileController>();
    final success = await profileController.updateProfile(
      displayName: _displayNameCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
    );
    if (success) {
      Get.back();
      Get.snackbar(
        'Başarılı',
        'Profilin güncellendi',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Hata',
        profileController.errorMessage.value ?? 'Güncelleme başarısız',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profili Düzenle'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          Obx(() => TextButton(
                onPressed: profileController.isUpdating.value ? null : _save,
                child: profileController.isUpdating.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Kaydet',
                        style: TextStyle(fontWeight: FontWeight.w600)),
              )),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Ad Soyad',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _displayNameCtrl,
              decoration: InputDecoration(
                hintText: 'Ad Soyad',
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Ad zorunlu' : null,
            ),
            const SizedBox(height: 20),
            const Text('Biyografi',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _bioCtrl,
              maxLines: 4,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: 'Kendini tanıt...',
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
