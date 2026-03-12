import 'package:get/get.dart';
import 'package:hive/hive.dart';

/// Persists notification and privacy toggle settings across restarts using Hive.
class SettingsController extends GetxController {
  static const _boxName = 'settings';

  // ── Observable state ─────────────────────────────────────────────────────
  final pushNotifications = true.obs;
  final emailNotifications = false.obs;
  final privateAccount = false.obs;

  Box? _box;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _box = await Hive.openBox(_boxName);
    pushNotifications.value =
        _box!.get('push_notifications', defaultValue: true) as bool;
    emailNotifications.value =
        _box!.get('email_notifications', defaultValue: false) as bool;
    privateAccount.value =
        _box!.get('private_account', defaultValue: false) as bool;
  }

  void setPushNotifications(bool value) {
    pushNotifications.value = value;
    _box?.put('push_notifications', value);
  }

  void setEmailNotifications(bool value) {
    emailNotifications.value = value;
    _box?.put('email_notifications', value);
  }

  void setPrivateAccount(bool value) {
    privateAccount.value = value;
    _box?.put('private_account', value);
  }
}
