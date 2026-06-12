/// Model đại diện cho một điểm đến du lịch
class Destination {
  final String id;
  final String name;
  final String location;
  final String description;
  final String imageUrl;
  final List<String> imageUrls; // Nhiều ảnh
  final double rating;
  final List<String> highlights;
  final String category;
  
  // Thông tin lịch sử
  final String? historicalInfo;       // Mô tả lịch sử chi tiết
  final int? yearEstablished;         // Năm thành lập/xây dựng
  final String? historicalFigure;     // Nhân vật lịch sử gắn liền
  final List<HistoricalEvent> historicalEvents; // Dòng thời gian sự kiện

  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.imageUrl,
    this.imageUrls = const [],
    this.rating = 4.5,
    this.highlights = const [],
    this.category = 'Phổ biến',
    this.historicalInfo,
    this.yearEstablished,
    this.historicalFigure,
    this.historicalEvents = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'description': description,
      'imageUrl': imageUrl,
      'rating': rating,
      'highlights': highlights,
      'category': category,
      'historicalInfo': historicalInfo,
      'yearEstablished': yearEstablished,
      'historicalFigure': historicalFigure,
      'historicalEvents': historicalEvents.map((e) => e.toMap()).toList(),
    };
  }

  factory Destination.fromMap(Map<String, dynamic> map, {String? docId}) {
    // Parse historicalEvents an toàn
    List<HistoricalEvent> events = [];
    try {
      final rawEvents = map['historicalEvents'];
      if (rawEvents is List) {
        for (var e in rawEvents) {
          if (e is Map<String, dynamic>) {
            events.add(HistoricalEvent.fromMap(e));
          } else if (e is Map) {
            events.add(HistoricalEvent.fromMap(Map<String, dynamic>.from(e)));
          }
        }
      }
    } catch (_) {}

    // Parse imageUrls
    List<String> allImageUrls = List<String>.from(map['imageUrls'] ?? []);
    String mainImageUrl = map['imageUrl'] ?? '';
    if (mainImageUrl.isEmpty && allImageUrls.isNotEmpty) {
      mainImageUrl = allImageUrls.first;
    }
    if (allImageUrls.isEmpty && mainImageUrl.isNotEmpty) {
      allImageUrls = [mainImageUrl];
    }

    return Destination(
      id: docId ?? map['id'] ?? '',
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      imageUrl: mainImageUrl,
      imageUrls: allImageUrls,
      rating: (map['rating'] ?? 4.5).toDouble(),
      highlights: List<String>.from(map['highlights'] ?? []),
      category: map['category'] ?? 'Phổ biến',
      historicalInfo: map['historicalInfo'],
      yearEstablished: map['yearEstablished'] is int ? map['yearEstablished'] : null,
      historicalFigure: map['historicalFigure'],
      historicalEvents: events,
    );
  }
}

/// Model cho sự kiện
/// jyjjlịch sử (dùng trong timeline)
class HistoricalEvent {
  final int year;
  final String title;
  final String? description;

  const HistoricalEvent({
    required this.year,
    required this.title,
    this.description,
  });

  Map<String, dynamic> toMap() => {
        'year': year,
        'title': title,
        'description': description,
      };

  factory HistoricalEvent.fromMap(Map<String, dynamic> map) {
    // Admin có thể lưu ngược: nội dung trong 'year', hoặc đúng trong 'event'/'title'
    String eventText = map['event']?.toString() ?? map['title']?.toString() ?? '';
    String yearStr = map['year']?.toString() ?? '';
    
    // Nếu year chứa text dài (không phải số) → đó là nội dung sự kiện
    int yearNum = int.tryParse(yearStr) ?? 0;
    if (yearNum == 0 && yearStr.length > 4) {
      // year chứa nội dung sự kiện, event rỗng
      if (eventText.isEmpty) {
        eventText = yearStr;
      }
    }
    
    // Nếu event vẫn rỗng, thử lấy từ description
    if (eventText.isEmpty) {
      eventText = map['description']?.toString() ?? '';
    }

    return HistoricalEvent(
      year: yearNum,
      title: eventText,
      description: map['description']?.toString(),
    );
  }
}
