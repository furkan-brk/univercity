import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/core/utils/app_logger.dart';
import 'package:uuid/uuid.dart';

/// Centralized file upload service.
/// Uploads files to the content service via the Gateway's upload endpoint.
///
/// Supported buckets and their size limits:
/// - avatars: 5 MB (images only)
/// - posts: 50 MB (images + video)
/// - stories: 100 MB (images + video)
/// - blogs: 50 MB (images + video)
class UploadService {
  final ApiClient _api = Get.find<ApiClient>();
  final _uuid = const Uuid();

  /// Upload a file and return the public URL.
  ///
  /// [filePath] is the local file path on device.
  /// [bucket] is the storage bucket name (e.g. 'posts', 'stories', 'avatars', 'blogs').
  /// [fileName] overrides the generated filename if provided.
  /// [onProgress] is called with a 0.0-1.0 fraction as upload progresses.
  ///
  /// Returns the URL string on success, throws [ApiException] on failure.
  Future<String?> uploadFile({
    required String filePath,
    String bucket = 'posts',
    String? fileName,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final extension = filePath.split('.').last.toLowerCase();
      final resolvedName = fileName ?? '${_uuid.v4()}.$extension';

      AppLogger.api('Uploading file: $resolvedName to bucket: $bucket');

      final response = await _api.uploadFile(
        '/upload/file',
        filePath: filePath,
        fieldName: 'file',
        fileName: resolvedName,
        extraFields: {
          'bucket': bucket,
        },
        onSendProgress: onProgress != null
            ? (sent, total) {
                if (total > 0) {
                  onProgress(sent / total);
                }
              }
            : null,
      );

      final data = response.data as Map<String, dynamic>;
      final url = data['url'] as String?;

      if (url != null) {
        AppLogger.api('Upload success: $url');
      }

      return url;
    } on DioException catch (e) {
      AppLogger.error('Upload failed', e);
      throw ApiException.fromDio(e);
    }
  }

  /// Delete a previously uploaded file.
  ///
  /// [fileUrl] is the full URL returned from [uploadFile].
  /// Extracts the relative path and sends a DELETE request.
  Future<void> deleteFile(String fileUrl) async {
    try {
      // Extract relative path from URL: everything after /upload/files/
      String path = fileUrl;
      final marker = '/upload/files/';
      final idx = path.indexOf(marker);
      if (idx >= 0) {
        path = path.substring(idx + marker.length);
      }

      AppLogger.api('Deleting file: $path');
      await _api.delete('/upload/file?path=$path');
      AppLogger.api('Delete success: $path');
    } on DioException catch (e) {
      AppLogger.error('Delete file failed', e);
      throw ApiException.fromDio(e);
    }
  }

  /// Upload an image specifically for posts.
  Future<String?> uploadPostImage(String filePath, {
    void Function(double progress)? onProgress,
  }) =>
      uploadFile(filePath: filePath, bucket: 'posts', onProgress: onProgress);

  /// Upload an image/video specifically for stories.
  Future<String?> uploadStoryMedia(String filePath, {
    void Function(double progress)? onProgress,
  }) =>
      uploadFile(filePath: filePath, bucket: 'stories', onProgress: onProgress);

  /// Upload an avatar image.
  Future<String?> uploadAvatar(String filePath, {
    void Function(double progress)? onProgress,
  }) =>
      uploadFile(filePath: filePath, bucket: 'avatars', onProgress: onProgress);

  /// Upload a blog cover image.
  Future<String?> uploadBlogCover(String filePath, {
    void Function(double progress)? onProgress,
  }) =>
      uploadFile(filePath: filePath, bucket: 'blogs', onProgress: onProgress);
}
