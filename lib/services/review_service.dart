import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream lấy danh sách đánh giá của một địa điểm
  Stream<List<Review>> getReviews(String destinationId) {
    return _firestore
        .collection('reviews')
        .where('destinationId', isEqualTo: destinationId)
        .snapshots()
        .map((snapshot) {
      // Sắp xếp ở client side để tránh cần index
      final reviews = snapshot.docs.map((doc) => Review.fromFirestore(doc)).toList();
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    });
  }

  // Thêm một đánh giá mới
  Future<void> addReview(Review review) async {
    try {
      await _firestore.collection('reviews').add(review.toFirestore());
    } catch (e) {
      print('Error adding review: $e');
      rethrow;
    }
  }

  // Tính điểm trung bình (có thể dùng cloud function hoặc tính thủ công ở client)
  Future<double> getAverageRating(String destinationId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('destinationId', isEqualTo: destinationId)
        .get();

    if (snapshot.docs.isEmpty) return 4.5; // Mặc định nếu chưa có đánh giá

    double sum = 0;
    for (var doc in snapshot.docs) {
      sum += (doc.data()['rating'] ?? 0).toDouble();
    }
    return sum / snapshot.docs.length;
  }

  // Cập nhật đánh giá
  Future<void> updateReview(String reviewId, double rating, String comment) async {
    try {
      await _firestore.collection('reviews').doc(reviewId).update({
        'rating': rating,
        'comment': comment,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating review: $e');
      rethrow;
    }
  }

  // Xóa đánh giá
  Future<void> deleteReview(String reviewId) async {
    try {
      await _firestore.collection('reviews').doc(reviewId).delete();
    } catch (e) {
      print('Error deleting review: $e');
      rethrow;
    }
  }
}
