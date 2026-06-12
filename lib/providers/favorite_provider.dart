import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum FavoriteType { destination, post }

class FavoriteProvider extends ChangeNotifier {
  final Map<String, FavoriteType> _favorites = {};
  // Lưu số like thực tế của từng post
  final Map<String, int> _postLikeCounts = {};

  Map<String, FavoriteType> get favorites => _favorites;

  bool isFavorite(String id) => _favorites.containsKey(id);

  int getLikeCount(String postId) => _postLikeCounts[postId] ?? 0;

  void toggleFavorite(String id, FavoriteType type) {
    final wasLiked = _favorites.containsKey(id);
    if (wasLiked) {
      _favorites.remove(id);
    } else {
      _favorites[id] = type;
    }

    // Cập nhật count local ngay lập tức
    if (type == FavoriteType.post) {
      final current = _postLikeCounts[id] ?? 0;
      _postLikeCounts[id] = wasLiked ? (current - 1).clamp(0, 9999) : current + 1;

      // Cập nhật lên Firestore
      FirebaseFirestore.instance.collection('posts').doc(id).update({
        'likesCount': FieldValue.increment(wasLiked ? -1 : 1),
      }).catchError((_) {});
    }

    notifyListeners();
  }

  /// Gọi khi load danh sách posts để sync likesCount từ Firestore
  void syncLikeCount(String postId, int count) {
    if (_postLikeCounts[postId] != count) {
      _postLikeCounts[postId] = count;
    }
  }
}
