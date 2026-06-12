import 'package:flutter/material.dart';
import '../models/comment.dart';
import '../services/comment_service.dart';

class CommentProvider with ChangeNotifier {
  final CommentService _commentService = CommentService();
  final Map<String, List<Comment>> _postComments = {};
  final Map<String, bool> _loadingStates = {};

  List<Comment> getCommentsForPost(String postId) => _postComments[postId] ?? [];
  bool isLoading(String postId) => _loadingStates[postId] ?? false;

  void fetchComments(String postId) {
    _loadingStates[postId] = true;
    // notifyListeners();

    _commentService.getComments(postId).listen((data) {
      _postComments[postId] = data;
      _loadingStates[postId] = false;
      notifyListeners();
    });
  }

  Future<void> addComment(String postId, Comment comment) async {
    await _commentService.addComment(postId, comment);
  }

  Future<void> updateComment(String postId, String commentId, String text, double? rating) async {
    await _commentService.updateComment(postId, commentId, text, rating);
  }

  Future<void> deleteComment(String postId, String commentId) async {
    await _commentService.deleteComment(postId, commentId);
  }
}
