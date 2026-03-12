import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/shared/models/user_model.dart';

class ExploreService {
  final ApiClient _api = Get.find<ApiClient>();

  /// Search users by query string
  Future<List<AppUser>> searchUsers(String query) async {
    try {
      final response = await _api.get('/user/search', params: {'q': query});
      final data = response.data as Map<String, dynamic>;
      final list = data['users'] as List<dynamic>? ?? [];
      return list
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (_) {
      return [];
    }
  }

  /// Search posts by query string
  Future<List<Post>> searchPosts(String query, {int limit = 20, int offset = 0}) async {
    try {
      final response = await _api.get('/content/posts/search', params: {
        'q': query,
        'limit': limit,
        'offset': offset,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['posts'] as List<dynamic>? ?? [];
      return list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (_) {
      return [];
    }
  }

  /// Fetch trending / popular posts for explore grid
  Future<List<Post>> getTrendingPosts({int limit = 30, int offset = 0}) async {
    try {
      final response = await _api.get('/content/posts/trending', params: {
        'limit': limit,
        'offset': offset,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['posts'] as List<dynamic>? ?? [];
      return list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (_) {
      // TODO: backend endpoint /content/posts/trending not yet implemented
      // Return mock data for UI development
      return _mockTrendingPosts();
    }
  }

  /// Fetch list of universities for discovery
  Future<List<University>> getUniversities() async {
    try {
      final response = await _api.get('/universities');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((e) => University.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (_) {
      return _mockUniversities();
    }
  }

  /// Fetch trending tags/topics
  Future<List<TrendingTag>> getTrendingTags() async {
    try {
      final response = await _api.get('/content/tags/trending');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((e) => TrendingTag.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (_) {
      return _mockTrendingTags();
    }
  }

  // ── Mock data for UI development ────────────────────────────────────────

  List<Post> _mockTrendingPosts() {
    final now = DateTime.now();
    return List.generate(18, (i) {
      final images = [
        'https://picsum.photos/seed/uni${i}a/400/400',
        'https://picsum.photos/seed/uni${i}b/400/500',
        'https://picsum.photos/seed/uni${i}c/400/300',
      ];
      final usernames = [
        'ayse_dev', 'mehmet_k', 'zeynep_d', 'ali_oz', 'elif_s', 'can_y',
        'fatma_a', 'emre_s', 'deniz_b', 'selin_t', 'burak_c', 'gizem_e',
        'omer_f', 'tugce_g', 'kerem_h', 'ilayda_i', 'baris_j', 'aslihan_k',
      ];
      final universities = [
        'Bogazici', 'ODTU', 'ITU', 'Sabanci', 'Koc', 'Bilkent',
        'Hacettepe', 'Ankara Uni', 'Isik Uni',
      ];
      final types = [PostType.photo, PostType.tweet, PostType.photo];
      final contents = [
        'Kampusten muhtesem bir gun',
        'Finaller icin calisma arkadaslari araniyor',
        'Yeni proje fikirlerim var, kim katilmak ister?',
        'Bugunun motivasyon sozu',
        'Hackathon hazirliklari basladi',
        'Kutuphane marathon baslasin',
      ];

      return Post(
        id: 'trending_$i',
        authorId: 'user_$i',
        authorUsername: usernames[i % usernames.length],
        authorAvatarUrl: null,
        universityId: 'uni_${i % 9}',
        universityName: universities[i % universities.length],
        type: types[i % types.length],
        content: contents[i % contents.length],
        mediaUrls: types[i % types.length] == PostType.photo
            ? [images[i % images.length]]
            : [],
        tags: [],
        likeCount: (i * 17 + 5) % 300,
        commentCount: (i * 7 + 2) % 50,
        saveCount: (i * 3 + 1) % 30,
        isLiked: i % 3 == 0,
        isSaved: false,
        scope: i % 4 == 0 ? PostScope.between : PostScope.inUniversity,
        createdAt: now.subtract(Duration(hours: i * 2 + 1)),
      );
    });
  }

  List<University> _mockUniversities() {
    return const [
      University(id: '1', name: 'Bogazici Universitesi', shortName: 'BU', domain: 'boun.edu.tr', city: 'Istanbul'),
      University(id: '2', name: 'Orta Dogu Teknik Universitesi', shortName: 'ODTU', domain: 'metu.edu.tr', city: 'Ankara'),
      University(id: '3', name: 'Istanbul Teknik Universitesi', shortName: 'ITU', domain: 'itu.edu.tr', city: 'Istanbul'),
      University(id: '4', name: 'Sabanci Universitesi', shortName: 'SU', domain: 'sabanciuniv.edu.tr', city: 'Istanbul'),
      University(id: '5', name: 'Koc Universitesi', shortName: 'KU', domain: 'ku.edu.tr', city: 'Istanbul'),
      University(id: '6', name: 'Bilkent Universitesi', shortName: 'Bilkent', domain: 'bilkent.edu.tr', city: 'Ankara'),
      University(id: '7', name: 'Hacettepe Universitesi', shortName: 'HU', domain: 'hacettepe.edu.tr', city: 'Ankara'),
      University(id: '8', name: 'Isik Universitesi', shortName: 'Isik', domain: 'isik.edu.tr', city: 'Istanbul'),
      University(id: '9', name: 'Yildiz Teknik Universitesi', shortName: 'YTU', domain: 'yildiz.edu.tr', city: 'Istanbul'),
    ];
  }

  List<TrendingTag> _mockTrendingTags() {
    return [
      TrendingTag(name: 'finaller', postCount: 342),
      TrendingTag(name: 'hackathon', postCount: 218),
      TrendingTag(name: 'staj', postCount: 195),
      TrendingTag(name: 'erasmus', postCount: 167),
      TrendingTag(name: 'kampus', postCount: 156),
      TrendingTag(name: 'flutter', postCount: 134),
      TrendingTag(name: 'yapay_zeka', postCount: 128),
      TrendingTag(name: 'kariyer', postCount: 112),
      TrendingTag(name: 'mezuniyet', postCount: 98),
      TrendingTag(name: 'kutuphane', postCount: 87),
    ];
  }
}

/// Trending tag model
class TrendingTag {
  final String name;
  final int postCount;

  const TrendingTag({required this.name, required this.postCount});

  factory TrendingTag.fromJson(Map<String, dynamic> json) => TrendingTag(
        name: json['name'] as String,
        postCount: json['post_count'] as int? ?? 0,
      );
}
