import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';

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

  Accommodation({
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
  });
}

class RestScreen extends StatefulWidget {
  final String? initialDestinationId;
  final String? initialDestinationName;

  const RestScreen({
    super.key,
    this.initialDestinationId,
    this.initialDestinationName,
  });

  @override
  State<RestScreen> createState() => _RestScreenState();
}

class _RestScreenState extends State<RestScreen> {
  // Điểm du lịch chính Thái Nguyên
  final List<DestinationPoint> _destinations = const [
    DestinationPoint(id: 'atk', name: 'ATK Định Hóa', latitude: 21.9056, longitude: 105.6311),
    DestinationPoint(id: 'hnc', name: 'Hồ Núi Cốc', latitude: 21.5724, longitude: 105.7118),
    DestinationPoint(id: 'tcuong', name: 'Đồi chè Tân Cương', latitude: 21.5756, longitude: 105.7482),
    DestinationPoint(id: 'tp_tn', name: 'TP. Thái Nguyên', latitude: 21.5939, longitude: 105.8442),
  ];

  double? _userLat;
  double? _userLng;
  bool _isLocating = false;
  bool _useGPS = false; // Có định vị GPS thực tế thành công hay không

  String _selectedDestinationId = 'tp_tn';
  bool _isUserNearDestination = false;
  String _nearDestinationName = '';
  String _filterType = 'all'; // 'all', 'hotel', 'motel'

  // Danh sách các chỗ nghỉ phân theo điểm du lịch
  final List<Accommodation> _accommodations = [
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

  @override
  void initState() {
    super.initState();
    _setInitialDestination();
    _determinePosition();
  }

  void _setInitialDestination() {
    if (widget.initialDestinationId != null) {
      _selectedDestinationId = widget.initialDestinationId!;
    } else if (widget.initialDestinationName != null) {
      _selectedDestinationId = _getDestinationIdByName(widget.initialDestinationName!);
    }
  }

  String _getDestinationIdByName(String name) {
    final n = name.toLowerCase();
    if (n.contains('định hóa') || n.contains('atk')) return 'atk';
    if (n.contains('núi cốc')) return 'hnc';
    if (n.contains('tân cương')) return 'tcuong';
    return 'tp_tn';
  }

  Future<void> _determinePosition() async {
    if (!mounted) return;
    setState(() {
      _isLocating = true;
      _useGPS = false;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setMockLocationState();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setMockLocationState();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setMockLocationState();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 4),
        ),
      );

      if (mounted) {
        setState(() {
          _userLat = position.latitude;
          _userLng = position.longitude;
          _isLocating = false;
          _useGPS = true;
        });
        _detectNearDestination(position.latitude, position.longitude);
      }
    } catch (e) {
      debugPrint('Error getting GPS: $e');
      _setMockLocationState();
    }
  }

  void _setMockLocationState() {
    if (mounted) {
      setState(() {
        _isLocating = false;
        _useGPS = false;
        // Nếu không có GPS và chưa có điểm khởi tạo, mặc định TP. Thái Nguyên
        if (widget.initialDestinationId == null && widget.initialDestinationName == null) {
          _selectedDestinationId = 'tp_tn';
        }
      });
    }
  }

  void _detectNearDestination(double userLat, double userLng) {
    String closestId = 'tp_tn';
    double minDistance = double.maxFinite;

    for (var dest in _destinations) {
      double dist = Geolocator.distanceBetween(
        userLat,
        userLng,
        dest.latitude,
        dest.longitude,
      );
      if (dist < minDistance) {
        minDistance = dist;
        closestId = dest.id;
      }
    }

    // Nếu khoảng cách đến điểm tham quan nhỏ hơn 10km, tức là đã đến nơi!
    if (minDistance < 10000) {
      setState(() {
        _selectedDestinationId = closestId;
        _isUserNearDestination = true;
        _nearDestinationName = _destinations.firstWhere((d) => d.id == closestId).name;
      });
    } else {
      setState(() {
        _isUserNearDestination = false;
      });
    }
  }

  // Tính khoảng cách hiển thị
  double _calculateDistance(double accLat, double accLng) {
    // Nếu GPS thành công, tính từ người dùng
    if (_useGPS && _userLat != null && _userLng != null) {
      return Geolocator.distanceBetween(_userLat!, _userLng!, accLat, accLng) / 1000.0;
    }
    // Nếu không có GPS, tính từ điểm du lịch đang chọn làm gốc
    final currentDestNode = _destinations.firstWhere((d) => d.id == _selectedDestinationId);
    return Geolocator.distanceBetween(currentDestNode.latitude, currentDestNode.longitude, accLat, accLng) / 1000.0;
  }

  // Mở Google Maps chỉ đường
  void _openGoogleMapsRoute(Accommodation dest) async {
    final originLat = _userLat ?? _destinations.firstWhere((d) => d.id == _selectedDestinationId).latitude;
    final originLng = _userLng ?? _destinations.firstWhere((d) => d.id == _selectedDestinationId).longitude;
    final urlString = 'https://www.google.com/maps/dir/?api=1&origin=$originLat,$originLng&destination=${dest.latitude},${dest.longitude}&travelmode=driving';
    final url = Uri.parse(urlString);

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không thể mở Google Maps')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error launching url: $e');
    }
  }

  // Gọi điện thoại
  void _callAccommodation(String phoneNumber) async {
    final url = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể gọi điện đến số $phoneNumber')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasRouteBack = Navigator.canPop(context);

    // Lọc theo tuyển địa điểm được chọn
    List<Accommodation> filteredList = _accommodations
        .where((acc) => acc.destinationId == _selectedDestinationId)
        .toList();

    // Sắp xếp theo khoảng cách
    filteredList.sort((a, b) {
      double distA = _calculateDistance(a.latitude, a.longitude);
      double distB = _calculateDistance(b.latitude, b.longitude);
      return distA.compareTo(distB);
    });

    // Lọc theo loại (Khách sạn / Nhà nghỉ)
    if (_filterType == 'hotel') {
      filteredList = filteredList.where((a) => a.isHotel).toList();
    } else if (_filterType == 'motel') {
      filteredList = filteredList.where((a) => !a.isHotel).toList();
    }

    final currentDestName = _destinations.firstWhere((d) => d.id == _selectedDestinationId).name;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            leading: hasRouteBack
                ? IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            backgroundColor: const Color(0xFF4CAF82),
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF4CAF82), Color(0xFF2E7D52)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -20,
                    bottom: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 25,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gợi ý chỗ nghỉ ngơi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isUserNearDestination
                              ? 'Bạn đã đến: $_nearDestinationName'
                              : 'Gợi ý chỗ nghỉ quanh: $currentDestName',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.my_location),
                tooltip: 'Cập nhật GPS',
                onPressed: _isLocating ? null : _determinePosition,
              ),
              const SizedBox(width: 8),
            ],
          ),

          // GPS indicator
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _useGPS ? const Color(0xFF4CAF82).withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isLocating ? Icons.hourglass_empty : (_useGPS ? Icons.gps_fixed : Icons.location_on),
                          color: _useGPS ? const Color(0xFF4CAF82) : Colors.orange[800],
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLocating
                                  ? 'Đang xác định GPS...'
                                  : (_useGPS
                                      ? (_isUserNearDestination ? 'Đang ở gần $_nearDestinationName' : 'Định vị thành công')
                                      : 'Định dạng khoảng cách từ điểm du lịch'),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isLocating
                                  ? 'Đang tìm vị trí hiện tại...'
                                  : (_useGPS
                                      ? 'Khoảng cách tính từ vị trí thực tế của bạn.'
                                      : 'Chưa có GPS. Dùng tọa độ của: $currentDestName làm gốc.'),
                              style: TextStyle(color: Colors.grey[500], fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Selector điểm du lịch
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(18, 12, 16, 4),
                  child: Text(
                    'Chọn điểm du lịch đến tham quan:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF475569)),
                  ),
                ),
                SizedBox(
                  height: 52,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _destinations.length,
                    itemBuilder: (context, index) {
                      final dest = _destinations[index];
                      final isSelected = _selectedDestinationId == dest.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10, top: 4, bottom: 4),
                        child: ChoiceChip(
                          label: Text(
                            dest.name,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey[750],
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedDestinationId = dest.id;
                              });
                            }
                          },
                          selectedColor: const Color(0xFF4CAF82),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          side: BorderSide(
                            color: isSelected ? Colors.transparent : Colors.grey.withValues(alpha: 0.15),
                          ),
                          showCheckmark: false,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Filters Tab (Hotel / Motel)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('Tất cả chỗ nghỉ', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Khách sạn', 'hotel'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Nhà nghỉ', 'motel'),
                ],
              ),
            ),
          ),

          // Danh sách
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            sliver: filteredList.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      padding: const EdgeInsets.only(top: 40),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.hotel_class_outlined, size: 48, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          Text(
                            'Chưa có dữ liệu chỗ nghỉ quanh $currentDestName.',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filteredList[index];
                        final distance = _calculateDistance(item.latitude, item.longitude);
                        return _AccommodationCard(
                          item: item,
                          distance: distance,
                          useGPS: _useGPS,
                          destinationName: currentDestName,
                          onRoutePressed: () => _openGoogleMapsRoute(item),
                          onCallPressed: () => _callAccommodation(item.phone),
                        )
                            .animate()
                            .fadeIn(delay: (index * 80).ms)
                            .slideY(begin: 0.08, end: 0, delay: (index * 80).ms);
                      },
                      childCount: filteredList.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterType == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _filterType = value;
          });
        }
      },
      selectedColor: const Color(0xFF4CAF82),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(
        color: isSelected ? Colors.transparent : Colors.grey.withValues(alpha: 0.15),
      ),
      showCheckmark: false,
    );
  }
}

class _AccommodationCard extends StatelessWidget {
  final Accommodation item;
  final double distance;
  final bool useGPS;
  final String destinationName;
  final VoidCallback onRoutePressed;
  final VoidCallback onCallPressed;

  const _AccommodationCard({
    required this.item,
    required this.distance,
    required this.useGPS,
    required this.destinationName,
    required this.onRoutePressed,
    required this.onCallPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(
                  item.imageUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 150,
                      color: Colors.grey[300],
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported, size: 36, color: Colors.grey),
                    );
                  },
                ),
              ),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: item.isHotel ? const Color(0xFF1E88E5) : const Color(0xFFE53935),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.isHotel ? 'Khách sạn' : 'Nhà nghỉ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(useGPS ? Icons.directions_walk : Icons.location_on, color: Colors.white, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${distance.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            item.rating.toString(),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: Colors.grey, size: 13),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.address,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  useGPS
                      ? 'Tọa độ: ${item.latitude}, ${item.longitude} • Khoảng cách từ bạn'
                      : 'Tọa độ: ${item.latitude}, ${item.longitude} • Cách $destinationName',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[560],
                  ),
                ),
                const Divider(height: 20, thickness: 0.6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCallPressed,
                        icon: const Icon(Icons.call, size: 15),
                        label: const Text('Liên hệ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4CAF82),
                          side: const BorderSide(color: Color(0xFF4CAF82)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onRoutePressed,
                        icon: const Icon(Icons.directions, size: 15),
                        label: const Text('Chỉ đường', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF82),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
