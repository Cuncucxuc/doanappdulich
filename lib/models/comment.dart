   import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String id;
  final String postId;
  final String userEmail;
  final String userName;
  final String? userAvatarUrl;
  final String content;
  final double? rating;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.postId,
    required this.userEmail,
    required this.userName,
    this.userAvatarUrl,
    required this.content,
    this.rating,
    required this.createdAt,
  });

  factory Comment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Comment(
      id: doc.id,
      postId: data['postId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      userName: data['userName'] ?? 'Người dùng',
      userAvatarUrl: data['userAvatarUrl'],
      content: data['content'] ?? '',
      rating: (data['rating'] as num?)?.toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'postId': postId,
      'userEmail': userEmail,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'content': content,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
