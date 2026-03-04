import 'package:get_it/get_it.dart';
import '../api/api_client.dart';
import '../auth/auth_manager.dart';
import '../../services/auth_service.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Core
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<AuthManager>(() => AuthManager());

  // Services
  sl.registerLazySingleton<AuthService>(() => AuthService(sl<ApiClient>()));
}
