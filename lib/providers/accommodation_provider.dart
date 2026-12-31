import 'dart:async';
import 'package:flutter/material.dart';
import '../models/accommodation.dart';
import '../services/accommodation_service.dart';

/// Provider quản lý state danh sách khách sạn / nhà nghỉ từ Firebase Firestore
class AccommodationProvider extends ChangeNotifier {
  final AccommodationService _service = AccommodationService();
  StreamSubscription<List<Accommodation>>? _subscription;

  List<Accommodation> _accommodations = [];
  bool _isLoading = true;
  String? _error;

  List<Accommodation> get accommodations => _accommodations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AccommodationProvider() {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.seedDefaultAccommodationsIfEmpty();
    } catch (e) {
      debugPrint('Không thể tự động khởi tạo dữ liệu accommodations: $e');
    }

    _listenToAccommodations();
  }

  void _listenToAccommodations() {
    _subscription?.cancel();
    _subscription = _service.getAccommodations().listen(
      (items) {
        _accommodations = items;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _error = 'Lỗi khi tải dữ liệu chỗ nghỉ từ Firebase: $error';
        notifyListeners();
      },
    );
  }

  /// Tải lại dữ liệu từ Firebase
  Future<void> refresh() async {
    await _init();
  }

  /// Thêm mới chỗ nghỉ
  Future<bool> addAccommodation(Accommodation accommodation) async {
    _error = null;
    try {
      await _service.addAccommodation(accommodation);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Cập nhật chỗ nghỉ
  Future<bool> updateAccommodation(
      String id, Accommodation accommodation) async {
    _error = null;
    try {
      await _service.updateAccommodation(id, accommodation);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Xóa chỗ nghỉ
  Future<bool> deleteAccommodation(String id) async {
    _error = null;
    try {
      await _service.deleteAccommodation(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Lọc danh sách theo điểm du lịch và loại hình ('all', 'hotel', 'motel')
  List<Accommodation> filter({
    required String destinationId,
    String filterType = 'all',
  }) {
    var list = _accommodations
        .where((acc) => acc.destinationId == destinationId)
        .toList();

    if (filterType == 'hotel') {
      list = list.where((a) => a.isHotel).toList();
    } else if (filterType == 'motel') {
      list = list.where((a) => !a.isHotel).toList();
    }
    return list;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
