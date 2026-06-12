import 'package:flutter/material.dart';
import 'dart:async';
import '../models/review.dart';
import '../services/review_service.dart';

class ReviewProvider with ChangeNotifier {
  final ReviewService _reviewService = ReviewService();
  List<Review> _reviews = [];
  bool _isLoading = false;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;

  StreamSubscription? _reviewSubscription; // Biến lưu subscription

  // Lắng nghe reviews theo destinationId
  void fetchReviews(String destinationId) {
    _isLoading = true;
    
    // Hủy lắng nghe cũ nếu có
    _reviewSubscription?.cancel();

    _reviewSubscription = _reviewService.getReviews(destinationId).listen((data) {
      _reviews = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _reviewSubscription?.cancel();
    super.dispose();
  }

  List<Review> getReviewsForDestination(String destinationId) {
    return _reviews.where((review) => review.destinationId == destinationId).toList();
  }

  Map<int, int> getRatingStats(String destinationId) {
    final destReviews = getReviewsForDestination(destinationId);
    Map<int, int> stats = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (var review in destReviews) {
      int rating = review.rating.round();
      if (stats.containsKey(rating)) {
        stats[rating] = stats[rating]! + 1;
      }
    }
    return stats;
  }

  Future<void> addReview(Review review) async {
    await _reviewService.addReview(review);
  }

  Future<void> updateReview(String reviewId, double rating, String comment) async {
    await _reviewService.updateReview(reviewId, rating, comment);
  }

  Future<void> deleteReview(String reviewId) async {
    await _reviewService.deleteReview(reviewId);
  }

  double getAverageRating(String destinationId, double fallback) {
    final destReviews = getReviewsForDestination(destinationId);
    if (destReviews.isEmpty) return fallback;

    double sum = 0;
    for (var review in destReviews) {
      sum += review.rating;
    }
    return sum / destReviews.length;
  }
}
