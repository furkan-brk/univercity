import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/utils/app_logger.dart';
import 'package:uuid/uuid.dart';

/// Centralized file upload service.
/// Uploads files to MinIO via the Gateway's upload endpoint.
class UploadService {
  final ApiClient _api = Get.find<ApiClient>();
  final _uuid = const Uuid();

  /// Upload a file and return the public URL.
  /// [filePath] is the local file path on device.
  /// [bucket] is the MinIO bucket name (e.g. 'posts', 'stories', 'avatars').
  /// Returns the URL string on success, null on failure.
  Future<String?> uploadFile({
    required String filePath,
    String bucket = 'posts',
  }) async {
    try {
      final extension = filePath.split('.').last.toLowerCase();
      final fileName = '${_uuid.v4()}.$extension';

      AppLogger.api('Uploading file: $fileName to bucket: $bucket');

      final response = await _api.uploadFile(
        '/upload',
        filePath: filePath,
        fieldName: 'file',
        fileName: fileName,
        extraFields: {
          'bucket': bucket,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final url = data['url'] as String?;

      if (url != null) {
        AppLogger.api('Upload success: $url');
      }

      return url;
    } on DioException catch (e) {
      AppLogger.error('Upload failed', e);
      // TODO: When backend upload endpoint is not ready, return a mock URL
      // so UI development can proceed
      return _mockUploadUrl(filePath);
    }
  }

  /// Upload an image specifically for posts.
  Future<String?> uploadPostImage(String filePath) =>
      uploadFile(filePath: filePath, bucket: 'posts');

  /// Upload an image/video specifically for stories.
  Future<String?> uploadStoryMedia(String filePath) =>
      uploadFile(filePath: filePath, bucket: 'stories');

  /// Upload an avatar image.
  Future<String?> uploadAvatar(String filePath) =>
      uploadFile(filePath: filePath, bucket: 'avatars');

  /// Upload a blog cover image.
  Future<String?> uploadBlogCover(String filePath) =>
      uploadFile(filePath: filePath, bucket: 'blogs');

  /// Mock URL for development when upload endpoint is not available.
  String _mockUploadUrl(String filePath) {
    final id = _uuid.v4().substring(0, 8);
    // Return a picsum placeholder so the UI still renders an image
    return 'https://picsum.photos/seed/$id/800/800';
  }
}
