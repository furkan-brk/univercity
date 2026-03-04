import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class FeedCache {
  static const _boxName = 'feed_cache';
  static const _inUniversityKey = 'in_university';
  static const _betweenKey = 'between';

  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  Future<void> saveInUniversityFeed(List<Map<String, dynamic>> posts) async {
    await _box.put(_inUniversityKey, jsonEncode(posts));
    await _box.put('${_inUniversityKey}_ts', DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> saveBetweenFeed(List<Map<String, dynamic>> posts) async {
    await _box.put(_betweenKey, jsonEncode(posts));
    await _box.put('${_betweenKey}_ts', DateTime.now().millisecondsSinceEpoch);
  }

  List<Map<String, dynamic>>? getInUniversityFeed() => _getFromBox(_inUniversityKey);
  List<Map<String, dynamic>>? getBetweenFeed() => _getFromBox(_betweenKey);

  List<Map<String, dynamic>>? _getFromBox(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    final List decoded = jsonDecode(raw as String);
    return decoded.cast<Map<String, dynamic>>();
  }

  bool isStale(String key, {Duration maxAge = const Duration(minutes: 5)}) {
    final ts = _box.get('${key}_ts') as int?;
    if (ts == null) return true;
    return DateTime.now().millisecondsSinceEpoch - ts > maxAge.inMilliseconds;
  }

  Future<void> clear() => _box.clear();
}
