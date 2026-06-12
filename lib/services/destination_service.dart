import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/destination.dart';

/// Service để xử lý các thao tác với Firestore cho Destinations
class DestinationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'destinations';

  /// Lấy tất cả destinations từ Firebase
  Stream<List<Destination>> getDestinations() {
    return _firestore
        .collection(_collectionName)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Xử lý imageUrl - có thể là string hoặc lấy từ imageUrls array
        String imageUrl = data['imageUrl'] ?? '';
        if (imageUrl.isEmpty && data['imageUrls'] != null) {
          final urls = List<String>.from(data['imageUrls'] ?? []);
          if (urls.isNotEmpty) imageUrl = urls.first;
        }
        
        final map = Map<String, dynamic>.from(data);
        map['imageUrl'] = imageUrl;
        
        return Destination.fromMap(map, docId: doc.id);
      }).toList();
    });
  }

  /// Thêm destination mới vào Firebase
  Future<String> addDestination(Destination destination) async {
    try {
      final docRef = await _firestore.collection(_collectionName).add({
        'name': destination.name,
        'location': destination.location,
        'description': destination.description,
        'imageUrl': destination.imageUrl,
        'rating': destination.rating,
        'highlights': destination.highlights,
        'category': destination.category,
        'historicalInfo': destination.historicalInfo,
        'yearEstablished': destination.yearEstablished,
        'historicalFigure': destination.historicalFigure,
        'historicalEvents': destination.historicalEvents.map((e) => e.toMap()).toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm địa điểm: $e');
    }
  }

  /// Cập nhật destination
  Future<void> updateDestination(String id, Destination destination) async {
    try {
      await _firestore.collection(_collectionName).doc(id).update({
        'name': destination.name,
        'location': destination.location,
        'description': destination.description,
        'imageUrl': destination.imageUrl,
        'rating': destination.rating,
        'highlights': destination.highlights,
        'category': destination.category,
        'historicalInfo': destination.historicalInfo,
        'yearEstablished': destination.yearEstablished,
        'historicalFigure': destination.historicalFigure,
        'historicalEvents': destination.historicalEvents.map((e) => e.toMap()).toList(),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật địa điểm: $e');
    }
  }

  /// Xóa destination
  Future<void> deleteDestination(String id) async {
    try {
      await _firestore.collection(_collectionName).doc(id).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa địa điểm: $e');
    }
  }

  /// Lấy một destination theo ID
  Future<Destination?> getDestinationById(String id) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(id).get();
      if (!doc.exists) return null;
      return Destination.fromMap(doc.data()!, docId: doc.id);
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin địa điểm: $e');
    }
  }

  /// Tìm kiếm destinations
  Stream<List<Destination>> searchDestinations(String query) {
    return _firestore
        .collection(_collectionName)
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '$query\uf8ff')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Destination.fromMap(doc.data(), docId: doc.id);
      }).toList();
    });
  }
}
