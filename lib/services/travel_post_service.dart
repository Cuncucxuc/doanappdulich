import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/travel_post.dart';

class TravelPostService {
  final CollectionReference _postsCollection =
      FirebaseFirestore.instance.collection('posts');

  /// Lấy danh sách bài đăng (stream) theo thời gian mới nhất
  Stream<List<TravelPost>> getPosts() {
    return _postsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TravelPost.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// Thêm bài đăng mới
  Future<void> addPost(TravelPost post) async {
    await _postsCollection.add(post.toMap());
  }

  /// Xóa bài đăng
  Future<void> deletePost(String postId) async {
    await _postsCollection.doc(postId).delete();
  }
  /// Cập nhật bài đăng
  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    await _postsCollection.doc(postId).update(data);
  }
}
