import 'package:cloud_firestore/cloud_firestore.dart';

/// Model cho tuyến du lịch
class TourRoute {
  final String id;
  final String name;
  final String? description;
  final List<String> stops; // Danh sách tên điểm dừng
  final DateTime? createdAt;

  const TourRoute({
    required this.id,
    required this.name,
    this.description,
    this.stops = const [],
    this.createdAt,
  });

  factory TourRoute.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Parse stops - có thể là List<String> hoặc List<Map>
    List<String> parsedStops = [];
    final rawStops = data['stops'];
    if (rawStops is List) {
      for (var item in rawStops) {
        if (item is String) {
          parsedStops.add(item);
        } else if (item is Map) {
          parsedStops.add(item['name']?.toString() ?? '');
        }
      }
    }

    return TourRoute(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'],
      stops: parsedStops,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
