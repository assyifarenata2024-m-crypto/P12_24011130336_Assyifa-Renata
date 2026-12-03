import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/post.dart';

class PostLocalRepository {
  static const boxName = 'posts';
  static const metaBoxName = 'meta';
  static const _kUpdatedAt = 'posts_updated_at';

  Box<Post> get _box => Hive.box<Post>(boxName);
  Box get _meta => Hive.box(metaBoxName);

  List<Post> getAll() =>
      _box.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  List<Post> getFavorites() => getAll().where((p) => p.isFavorite).toList();

  /// Simpan hasil API; status favorit lama dipertahankan.
  Future<void> saveAll(List<Post> posts) async {
    final data = {
      for (final p in posts)
        p.id: p.copyWith(
          isFavorite: _box.get(p.id)?.isFavorite ?? false,
        ),
    };
    await _box.putAll(data); // key = id post
    await _meta.put(_kUpdatedAt, DateTime.now().toIso8601String());
  }

  Future<void> toggleFavorite(int id) async {
    final post = _box.get(id);
    if (post == null) return;
    await _box.put(id, post.copyWith(isFavorite: !post.isFavorite));
  }

  Future<void> clearAll() async {
    await _box.clear();
    await _meta.delete(_kUpdatedAt);
  }

  /// Eviction cache: hapus cache kedaluwarsa (> maxAge) & batasi maksimal maxItems.
  Future<void> evict({
    Duration maxAge = const Duration(hours: 24),
    int maxItems = 50,
  }) async {
    final updated = lastUpdated;
    if (updated != null && DateTime.now().difference(updated) > maxAge) {
      await clearAll();
      debugPrint('Cache eviction: seluruh cache kedaluwarsa dihapus');
      return;
    }

    if (_box.length > maxItems) {
      final nonFavKeys = _box.values
          .where((p) => !p.isFavorite)
          .map((p) => p.id)
          .toList()
        ..sort();
      final excess = _box.length - maxItems;
      final toDelete = nonFavKeys.take(excess).toList();
      await _box.deleteAll(toDelete);
      debugPrint(
        'Cache eviction: ${toDelete.length} item lama dihapus (sisa ${_box.length} item)',
      );
    } else {
      debugPrint('Cache eviction: cache aman (${_box.length} item)');
    }
  }

  DateTime? get lastUpdated {
    final raw = _meta.get(_kUpdatedAt) as String?;
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// Untuk ValueListenableBuilder; keys membatasi item yang didengar.
  ValueListenable<Box<Post>> listenable({List<int>? keys}) =>
      _box.listenable(keys: keys);
}