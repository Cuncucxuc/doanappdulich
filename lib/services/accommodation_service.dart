import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/accommodation.dart';

/// Service xử lý các thao tác Firestore cho Khách sạn / Nhà nghỉ (accommodations)
class AccommodationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'accommodations';

  /// Dữ liệu mặc định ban đầu để tự động đẩy lên Firestore khi collection còn trống
  static const List<Accommodation> defaultAccommodations = [
    // TP. Thái Nguyên (tp_tn)
    Accommodation(
      id: 'h1',
      name: 'Khách sạn Plaza Thái Nguyên',
      address: '15 Hoàng Văn Thụ, TP. Thái Nguyên',
      latitude: 21.5932,
      longitude: 105.8425,
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=500&auto=format&fit=crop&q=80',
      rating: 4.7,
      phone: '02083658888',
      isHotel: true,
      destinationId: 'tp_tn',
    ),
    Accommodation(
      id: 'h2',
      name: 'Khách sạn Đông Á Plaza',
      address: '668 Phan Đình Phùng, TP. Thái Nguyên',
      latitude: 21.5815,
      longitude: 105.8351,
      imageUrl: 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=500&auto=format&fit=crop&q=80',
      rating: 4.5,
      phone: '02083756888',
      isHotel: true,
      destinationId: 'tp_tn',
    ),
    Accommodation(
      id: 'h3',
      name: 'Grace Hotel & Spa',
      address: 'KĐT Crown Villas, Gia Sàng, TP. Thái Nguyên',
      latitude: 21.5794,
      longitude: 105.8561,
      imageUrl: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=500&auto=format&fit=crop&q=80',
      rating: 4.8,
      phone: '0983123456',
      isHotel: true,
      destinationId: 'tp_tn',
    ),
    Accommodation(
      id: 'm1',
      name: 'Nhà nghỉ An Bình',
      address: 'Ngõ 12 Đường Quang Trung, TP. Thái Nguyên',
      latitude: 21.5975,
      longitude: 105.8282,
      imageUrl: 'https://images.unsplash.com/photo-1561501900-3701fa6a0904?w=500&auto=format&fit=crop&q=80',
      rating: 4.0,
      phone: '0974555666',
      isHotel: false,
      destinationId: 'tp_tn',
    ),

    // Hồ Núi Cốc (hnc)
    Accommodation(
      id: 'h_hnc1',
      name: 'Khách sạn Đông Á Hồ Núi Cốc',
      address: 'Khu du lịch Hồ Núi Cốc, Thái Nguyên',
      latitude: 21.5712,
      longitude: 105.7135,
      imageUrl: 'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=500&auto=format&fit=crop&q=80',
      rating: 4.4,
      phone: '02083825555',
      isHotel: true,
      destinationId: 'hnc',
    ),
    Accommodation(
      id: 'm_hnc2',
      name: 'Nhà nghỉ Công đoàn Hồ Núi Cốc',
      address: 'Khu Nam Hồ Núi Cốc, Tân Thái, Đại Từ',
      latitude: 21.5684,
      longitude: 105.7089,
      imageUrl: 'https://images.unsplash.com/photo-1596394516093-501ba68a0ba6?w=500&auto=format&fit=crop&q=80',
      rating: 4.1,
      phone: '02083825666',
      isHotel: false,
      destinationId: 'hnc',
    ),
    Accommodation(
      id: 'h_hnc3',
      name: 'Phúc Xuân Resort',
      address: 'Đường Tố Hữu, Phúc Xuân, Thái Nguyên',
      latitude: 21.5835,
      longitude: 105.7256,
      imageUrl: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=500&auto=format&fit=crop&q=80',
      rating: 4.6,
      phone: '0915666777',
      isHotel: true,
      destinationId: 'hnc',
    ),

    // Đồi chè Tân Cương (tcuong)
    Accommodation(
      id: 'm_tc1',
      name: 'Homestay Tân Cương Chè',
      address: 'Xóm Hồng Thái II, Tân Cương, TP. Thái Nguyên',
      latitude: 21.5762,
      longitude: 105.7495,
      imageUrl: 'https://images.unsplash.com/photo-1561501900-3701fa6a0904?w=500&auto=format&fit=crop&q=80',
      rating: 4.7,
      phone: '0989222333',
      isHotel: false,
      destinationId: 'tcuong',
    ),
    Accommodation(
      id: 'm_tc2',
      name: 'Nhà nghỉ Green Tea Hill',
      address: 'Ngã ba Tân Cương, Quyết Thắng, Thái Nguyên',
      latitude: 21.5802,
      longitude: 105.7535,
      imageUrl: 'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?w=500&auto=format&fit=crop&q=80',
      rating: 4.2,
      phone: '0978999888',
      isHotel: false,
      destinationId: 'tcuong',
    ),

    // ATK Định Hóa (atk)
    Accommodation(
      id: 'm_atk1',
      name: 'Nhà nghỉ Đèo De',
      address: 'Khu vực Đèo De, Phú Đình, Định Hóa',
      latitude: 21.9075,
      longitude: 105.6288,
      imageUrl: 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=500&auto=format&fit=crop&q=80',
      rating: 4.2,
      phone: '0987111222',
      isHotel: false,
      destinationId: 'atk',
    ),
    Accommodation(
      id: 'm_atk2',
      name: 'Nhà nghỉ ATK Định Hóa',
      address: 'TT. Chợ Chu, Định Hóa, Thái Nguyên',
      latitude: 21.9212,
      longitude: 105.6425,
      imageUrl: 'https://images.unsplash.com/photo-1505691938895-1758d7feb511?w=500&auto=format&fit=crop&q=80',
      rating: 4.0,
      phone: '0976333444',
      isHotel: false,
      destinationId: 'atk',
    ),
  ];

  /// Stream lấy toàn bộ danh sách khách sạn / nhà nghỉ từ Firestore (realtime)
  Stream<List<Accommodation>> getAccommodations() {
    return _firestore
        .collection(_collectionName)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Accommodation.fromFirestore(doc))
          .toList();
    });
  }

  /// Stream lấy danh sách chỗ nghỉ theo điểm du lịch
  Stream<List<Accommodation>> getAccommodationsByDestination(
      String destinationId) {
    return _firestore
        .collection(_collectionName)
        .where('destinationId', isEqualTo: destinationId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Accommodation.fromFirestore(doc))
          .toList();
    });
  }

  /// Lấy một chỗ nghỉ theo ID
  Future<Accommodation?> getAccommodationById(String id) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(id).get();
      if (!doc.exists) return null;
      return Accommodation.fromFirestore(doc);
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin chỗ nghỉ: $e');
    }
  }

  /// Thêm mới khách sạn / nhà nghỉ lên Firestore
  Future<String> addAccommodation(Accommodation accommodation) async {
    try {
      final docRef = await _firestore
          .collection(_collectionName)
          .add(accommodation.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm chỗ nghỉ: $e');
    }
  }

  /// Cập nhật thông tin khách sạn / nhà nghỉ
  Future<void> updateAccommodation(
      String id, Accommodation accommodation) async {
    try {
      final data = accommodation.toMap()..remove('createdAt');
      await _firestore.collection(_collectionName).doc(id).update(data);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật chỗ nghỉ: $e');
    }
  }

  /// Xóa khách sạn / nhà nghỉ khỏi Firestore
  Future<void> deleteAccommodation(String id) async {
    try {
      await _firestore.collection(_collectionName).doc(id).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa chỗ nghỉ: $e');
    }
  }

  /// Nếu collection `accommodations` trên Firestore chưa có dữ liệu,
  /// tự động đẩy danh sách mẫu ban đầu lên Firestore.
  Future<bool> seedDefaultAccommodationsIfEmpty() async {
    final existing =
        await _firestore.collection(_collectionName).limit(1).get();
    if (existing.docs.isNotEmpty) {
      return false;
    }

    final batch = _firestore.batch();
    for (final item in defaultAccommodations) {
      final docRef = _firestore.collection(_collectionName).doc(item.id);
      batch.set(docRef, item.toMap());
    }
    await batch.commit();
    return true;
  }
}
