import 'package:unipp/core/api/api_client.dart';
import 'package:get/get.dart';

class ExploreService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<dynamic>> search(String query) async {
    try {
      final response = await _api.get('/search', params: {'q': query});
      return response.data as List<dynamic>? ?? [];
    } catch (_) {
      return [];
    }
  }
}
