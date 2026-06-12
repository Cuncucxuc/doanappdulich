import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../services/destination_service.dart';


/// Provider để quản lý state của destinations
class DestinationProvider extends ChangeNotifier {
  final DestinationService _destinationService = DestinationService();
  List<Destination> _firebaseDestinations = [];
  bool _isLoading = false;
  String? _error;

  List<Destination> get destinations => _firebaseDestinations;
  List<Destination> get firebaseDestinations => _firebaseDestinations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DestinationProvider() {
    // Chỉ lấy dữ liệu từ Firebase
    _listenToDestinations();
  }

  /// Lắng nghe thay đổi từ Firebase
  void _listenToDestinations() {
    _destinationService.getDestinations().listen(
      (destinations) {
        _firebaseDestinations = destinations;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = 'Lỗi khi tải dữ liệu: $error';
        notifyListeners();
      },
    );
  }

  /// Thêm destination mới
  Future<bool> addDestination(Destination destination) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _destinationService.addDestination(destination);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cập nhật destination
  Future<bool> updateDestination(String id, Destination destination) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _destinationService.updateDestination(id, destination);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Xóa destination
  Future<bool> deleteDestination(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _destinationService.deleteDestination(id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Tìm kiếm destinations
  List<Destination> searchDestinations(String query) {
    if (query.isEmpty) return destinations;
    
    final lowerQuery = query.toLowerCase();
    return destinations.where((dest) {
      return dest.name.toLowerCase().contains(lowerQuery) ||
          dest.location.toLowerCase().contains(lowerQuery) ||
          dest.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Lọc theo category
  List<Destination> filterByCategory(String category) {
    if (category == 'Tất cả') return destinations;
    return destinations.where((dest) => dest.category == category).toList();
  }
}
