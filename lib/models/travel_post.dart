import 'package:cloud_firestore/cloud_firestore.dart';
class TravelPost {
  final String id;
  final String userEmail;
  final String userName;
  final String? userAvatarUrl;
  final String title;
  final String content;
  final List<String> imageUrls;
  final String? location;
  final double rating;
  final List<String> highlights;
  final String category;
  final DateTime createdAt;
  final int likesCount;

  TravelPost({
    required this.id,
    required this.userEmail,
    required this.userName,
    this.userAvatarUrl,
    required this.title,
    required this.content,
    required this.imageUrls,
    this.location,
    this.rating = 4.5,
    this.highlights = const [],
    this.category = 'Phổ biến',
    required this.createdAt,
    this.likesCount = 0,
  });

  factory TravelPost.fromMap(String id, Map<String, dynamic> map) {
    return TravelPost(
      id: id,
      userEmail: map['userEmail'] ?? '',
      userName: map['userName'] ?? 'Người dùng',
      userAvatarUrl: map['userAvatarUrl'],
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      location: map['location'],
      rating: (map['rating'] ?? 4.5).toDouble(),
      highlights: List<String>.from(map['highlights'] ?? []),
      category: map['category'] ?? 'Phổ biến',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likesCount: (map['likesCount'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userEmail': userEmail,
      'userName': userName,
      'userAvatarUrl': userAvatarUrl,
      'title': title,
      'content': content,
      'imageUrls': imageUrls,
      'location': location,
      'rating': rating,
      'highlights': highlights,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
      'likesCount': likesCount,
    };
  }

  TravelPost copyWith({int? likesCount}) {
    return TravelPost(
      id: id,
      userEmail: userEmail,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      title: title,
      content: content,
      imageUrls: imageUrls,
      location: location,
      rating: rating,
      highlights: highlights,
      category: category,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
    );
  }
}
