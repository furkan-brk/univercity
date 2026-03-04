import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/auth/auth_manager.dart';
import 'package:unipp/features/auth/services/auth_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core services
    Get.lazyPut<ApiClient>(
      () => ApiClient(),
      fenix: true,
    );
    Get.lazyPut<AuthManager>(
      () => AuthManager(),
      fenix: true,
    );

    // Business services
    Get.lazyPut<AuthService>(
      () => AuthService(Get.find<ApiClient>()),
      fenix: true,
    );

    // Controllers
    Get.lazyPut<AuthController>(
      () => AuthController(),
      fenix: true,
    );
  }
}
