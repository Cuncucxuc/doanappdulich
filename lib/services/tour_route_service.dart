import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tour_route.dart';

/// Service lấy tuyến du lịch từ Firebase
class TourRouteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream lấy tất cả tuyến du lịch
  Stream<List<TourRoute>> getRoutes() {
    return _firestore
        .collection('tours')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => TourRoute.fromFirestore(doc)).toList();
    });
  }

  /// Lấy tuyến du lịch theo ID
  Future<TourRoute?> getRouteById(String id) async {
    final doc = await _firestore.collection('tours').doc(id).get();
    if (!doc.exists) return null;
    return TourRoute.fromFirestore(doc);
  }
}
