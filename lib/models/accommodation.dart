import 'package:cloud_firestore/cloud_firestore.dart';

class DestinationPoint {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  const DestinationPoint({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory DestinationPoint.fromMap(Map<String, dynamic> map, {String? docId}) {
    return DestinationPoint(
      id: docId ?? (map['id']?.toString() ?? ''),
      name: map['name']?.toString() ?? '',
      latitude: _parseDouble(map['latitude']),
      longitude: _parseDouble(map['longitude']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class Accommodation {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String imageUrl;
  final double rating;
  final String phone;
  final bool isHotel; // true = Khách sạn, false = Nhà nghỉ
  final String destinationId;
  final DateTime? createdAt;

  const Accommodation({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.imageUrl,
    required this.rating,
    required this.phone,
    required this.isHotel,
    required this.destinationId,
    this.createdAt,
  });

  factory Accommodation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Accommodation.fromMap(data, docId: doc.id);
  }

  factory Accommodation.fromMap(Map<String, dynamic> map, {String? docId}) {
    String imageUrl = map['imageUrl']?.toString() ?? '';
    if (imageUrl.isEmpty && map['imageUrls'] is List) {
      final urls = List<String>.from(map['imageUrls']);
      if (urls.isNotEmpty) imageUrl = urls.first;
    }

    final rawIsHotel = map['isHotel'];
    bool isHotel = true;
    if (rawIsHotel is bool) {
      isHotel = rawIsHotel;
    } else if (rawIsHotel is String) {
      isHotel = rawIsHotel.toLowerCase() == 'true' ||
          rawIsHotel.toLowerCase() == 'hotel';
    } else if (map['type'] is String) {
      isHotel = map['type'].toString().toLowerCase() == 'hotel';
    }

    return Accommodation(
      id: docId ?? (map['id']?.toString() ?? ''),
      name: map['name']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      latitude: _parseDouble(map['latitude']),
      longitude: _parseDouble(map['longitude']),
      imageUrl: imageUrl,
      rating: _parseDouble(map['rating'], defaultValue: 4.0),
      phone: map['phone']?.toString() ?? '',
      isHotel: isHotel,
      destinationId: map['destinationId']?.toString() ?? 'tp_tn',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
      'rating': rating,
      'phone': phone,
      'isHotel': isHotel,
      'destinationId': destinationId,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}

double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
  if (value == null) return defaultValue;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? defaultValue;
  return defaultValue;
}
