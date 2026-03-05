import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // AuthController is already registered in InitialBinding,
    // but we ensure it's available for auth pages
    Get.lazyPut<AuthController>(
      () => AuthController(),
      fenix: true,
    );
  }
}
