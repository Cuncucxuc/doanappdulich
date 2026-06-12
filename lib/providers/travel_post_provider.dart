import 'package:flutter/material.dart';
import '../models/travel_post.dart';
import '../services/travel_post_service.dart';

class TravelPostProvider extends ChangeNotifier {
  final TravelPostService _postService = TravelPostService();
  List<TravelPost> _posts = [];
  bool _isLoading = false;
  String? _error;

  List<TravelPost> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  TravelPostProvider() {
    _listenToPosts();
  }

  void _listenToPosts() {
    _isLoading = true;
    notifyListeners();

    _postService.getPosts().listen(
      (posts) {
        _posts = posts;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = 'Lỗi khi tải bài đăng: $error';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> addPost(TravelPost post) async {
    try {
      await _postService.addPost(post);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePost(String postId) async {
    try {
      await _postService.deletePost(postId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePost(String postId, Map<String, dynamic> data) async {
    try {
      await _postService.updatePost(postId, data);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
