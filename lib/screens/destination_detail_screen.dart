import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/destination.dart';
import '../providers/favorite_provider.dart';
import 'chat_screen.dart';
import 'rest_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/review_provider.dart';
import '../providers/auth_provider.dart';
import '../models/review.dart';
import '../widgets/destination_image.dart';
import '../services/tts_service.dart';
import '../services/ai_service.dart';

class DestinationDetailScreen extends StatefulWidget {
  final Destination destination;

  const DestinationDetailScreen({super.key, required this.destination});

  @override
  State<DestinationDetailScreen> createState() => _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  final TtsService _ttsService = TtsService();
  bool _isTtsPlaying = false;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _initTts();
    // Khởi tạo việc lắng nghe reviews từ Firebase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().fetchReviews(widget.destination.id);
    });
  }

  void _initTts() async {
    await _ttsService.init();

    _ttsService.flutterTts.setStartHandler(() {
      if (mounted) {
        setState(() {
          _isTtsPlaying = true;
        });
      }
    });

    _ttsService.flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isTtsPlaying = false;
        });
      }
    });

    _ttsService.flutterTts.setCancelHandler(() {
      if (mounted) {
        setState(() {
          _isTtsPlaying = false;
        });
      }
    });

    _ttsService.flutterTts.setErrorHandler((message) {
      if (mounted) {
        setState(() {
          _isTtsPlaying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi giọng nói: $message')),
        );
      }
    });
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    if (text.isEmpty) return;
    await _ttsService.speak(text);
  }

  Future<void> _stopSpeak() async {
    await _ttsService.stop();
    if (mounted) {
      setState(() {
        _isTtsPlaying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.white54,
                child: Icon(Icons.arrow_back),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Consumer<FavoriteProvider>(
                builder: (context, favoriteProvider, child) {
                  final isFav = favoriteProvider.isFavorite(destination.id);
                  return IconButton(
                    icon: CircleAvatar(
                      backgroundColor: Colors.white54,
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.black54,
                      ),
                    ),
                    onPressed: () {
                      favoriteProvider.toggleFavorite(destination.id, FavoriteType.destination);
                    },
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: destination.imageUrls.length > 1
                  ? Stack(
                      children: [
                        PageView.builder(
                          itemCount: destination.imageUrls.length,
                          onPageChanged: (i) => setState(() => _currentImageIndex = i),
                          itemBuilder: (context, i) => DestinationImage(
                            imageUrl: destination.imageUrls[i],
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Dot indicator
                        Positioned(
                          bottom: 16,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              destination.imageUrls.length,
                              (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: i == _currentImageIndex ? 20 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: i == _currentImageIndex ? Colors.white : Colors.white54,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Số ảnh
                        Positioned(
                          bottom: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_currentImageIndex + 1}/${destination.imageUrls.length}',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    )
                  : DestinationImage(
                      imageUrl: destination.imageUrl,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          destination.name,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Colors.white, size: 18),
                            const SizedBox(width: 4),
                            Consumer<ReviewProvider>(
                              builder: (context, reviewProvider, child) {
                                final double avg = reviewProvider.getAverageRating(destination.id, destination.rating);
                                return Text(
                                  avg.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 18, color: Color(0xFF388E5E)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          destination.location,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Giới thiệu địa điểm',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF388E5E),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildAudioPlayerCard(destination),
                  const SizedBox(height: 12),
                  Text(
                    destination.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Section Lịch sử
                  _buildHistorySection(context, destination),
                  const SizedBox(height: 24),
                  if (destination.highlights.isNotEmpty) ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF82).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF4CAF82), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Điểm nổi bật',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A202C),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...destination.highlights.asMap().entries.map((entry) {
                    final index = entry.key;
                    final h = entry.value;
                    final icons = [
                      Icons.star_rounded,
                      Icons.landscape_rounded,
                      Icons.photo_camera_rounded,
                      Icons.emoji_nature_rounded,
                      Icons.temple_buddhist_rounded,
                      Icons.water_rounded,
                      Icons.forest_rounded,
                      Icons.castle_rounded,
                    ];
                    final icon = icons[index % icons.length];

                    return GestureDetector(
                      onTap: () => _showHighlightDetail(context, h, destination.name),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF4CAF82).withValues(alpha: 0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF82).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, color: const Color(0xFF4CAF82), size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                h,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2D3748),
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[400], size: 14),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  ], // end if highlights.isNotEmpty
                  _buildReviewsSection(context, destination.id),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomSheet: Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 16 + MediaQuery.of(context).padding.bottom,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            initialQuestion: 'Cho tôi biết thêm về ${destination.name}',
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.chat_bubble_rounded),
                      label: const Text('Hỏi AI về địa điểm'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF388E5E),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RestScreen(
                              initialDestinationName: destination.name,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.hotel_rounded, size: 18),
                      label: const Text('Chỗ nghỉ gần đây'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF388E5E),
                        side: const BorderSide(color: Color(0xFF388E5E)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final String query = Uri.encodeComponent(destination.location);
                        final Uri url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$query');
                        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Không thể mở Google Maps')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.directions_rounded, size: 18),
                      label: const Text('Chỉ đường đi'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF388E5E),
                        side: const BorderSide(color: Color(0xFF388E5E)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewsSection(BuildContext context, String destinationId) {
    return Consumer<ReviewProvider>(
      builder: (context, reviewProvider, child) {
        final reviews = reviewProvider.getReviewsForDestination(destinationId);
        final stats = reviewProvider.getRatingStats(destinationId);
        final avgRating = reviewProvider.getAverageRating(destinationId, 4.5);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Đánh giá & Nhận xét',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF388E5E),
                      ),
                ),
                TextButton.icon(
                  onPressed: () => _showAddReviewSheet(context, destinationId),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Viết đánh giá'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF388E5E)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (reviews.isNotEmpty) ...[
              _buildRatingSummary(avgRating, reviews.length, stats),
              const SizedBox(height: 24),
            ],
            if (reviews.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      Icon(Icons.rate_review_outlined, size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 8),
                      const Text(
                        'Chưa có đánh giá nào. Hãy là người đầu tiên!',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...reviews.map((r) => _buildReviewItem(r)),
          ],
        );
      },
    );
  }

  Widget _buildRatingSummary(double avg, int count, Map<int, int> stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Text(
                  avg.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      Icons.star,
                      size: 16,
                      color: index < avg.round() ? Colors.amber : Colors.grey[300],
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count đánh giá',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            height: 80,
            width: 1,
            color: Colors.grey[300],
            margin: const EdgeInsets.symmetric(horizontal: 16),
          ),
          Expanded(
            flex: 3,
            child: Column(
              children: [5, 4, 3, 2, 1].map((star) {
                final double percent = count > 0 ? (stats[star] ?? 0) / count : 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text('$star', style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percent,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onLongPress: () {
          final auth = context.read<AuthProvider>();
          if (auth.user != null && auth.user!.email.toLowerCase() == review.userId.toLowerCase()) {
            _showOptionsDialog(review);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFF388E5E),
                    radius: 20,
                    backgroundImage: review.userImageUrl != null 
                        ? NetworkImage(review.userImageUrl!) 
                        : null,
                    child: review.userImageUrl == null 
                        ? Text(
                            review.userName.isNotEmpty ? review.userName[0].toUpperCase() : 'U',
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.userName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          review.rating.toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  // Nút tùy chọn cho chủ sở hữu
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      final currentUser = auth.user;
                      if (currentUser != null && currentUser.email.toLowerCase() == review.userId.toLowerCase()) {
                        return PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showAddReviewSheet(context, review.destinationId, review: review);
                            } else if (value == 'delete') {
                              _confirmDeleteReview(context, review.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  SizedBox(width: 8),
                                  Text('Sửa'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, size: 20, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Xóa', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                review.comment,
                style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHighlightDetail(BuildContext context, String highlight, String destinationName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _HighlightDetailSheet(
        highlight: highlight,
        destinationName: destinationName,
      ),
    );
  }

  /// Section Lịch sử với AI và Timeline
  Widget _buildHistorySection(BuildContext context, Destination destination) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.menu_book_rounded, color: Colors.amber, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Lịch sử & Di tích',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
              // Nút AI kể chuyện
              GestureDetector(
                onTap: () => _showAIHistoryStory(context, destination.name),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF82),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.smart_toy_rounded, color: Colors.white, size: 13),
                      SizedBox(width: 4),
                      Text(
                        'AI kể chuyện',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Năm thành lập + Nhân vật lịch sử
          if (destination.yearEstablished != null || destination.historicalFigure != null) ...[
            Row(
              children: [
                if (destination.yearEstablished != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.amber),
                        const SizedBox(width: 5),
                        Text(
                          'Năm ${destination.yearEstablished}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (destination.historicalFigure != null)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_rounded, size: 12, color: Colors.amber),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              destination.historicalFigure!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Mô tả lịch sử
          if (destination.historicalInfo != null && destination.historicalInfo!.isNotEmpty) ...[
            Text(
              destination.historicalInfo!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.7,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Timeline
          if (destination.historicalEvents.isNotEmpty) ...[
            const Divider(height: 1),
            const SizedBox(height: 14),
            const Text(
              '📅 Dòng thời gian',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            _buildTimeline(destination.historicalEvents),
          ],

          // Nếu không có data lịch sử, hiện gợi ý dùng AI
          if (destination.historicalInfo == null && destination.historicalEvents.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.history_edu_rounded, size: 36, color: Colors.amber.withValues(alpha: 0.5)),
                  const SizedBox(height: 8),
                  Text(
                    'Nhấn "AI kể chuyện" để khám phá lịch sử',
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Widget Timeline dòng thời gian
  Widget _buildTimeline(List<HistoricalEvent> events) {
    return Column(
      children: events.asMap().entries.map((entry) {
        final index = entry.key;
        final event = entry.value;
        final isLast = index == events.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline line + dot
              SizedBox(
                width: 30,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: index == 0 ? Colors.amber : const Color(0xFF4CAF82),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: (index == 0 ? Colors.amber : const Color(0xFF4CAF82))
                                .withValues(alpha: 0.3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: const Color(0xFF4CAF82).withValues(alpha: 0.3),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Content
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              event.year > 0 ? '${event.year}' : '•',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              event.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A202C),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (event.description != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          event.description!,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// Hiện bottom sheet AI kể chuyện lịch sử
  void _showAIHistoryStory(BuildContext context, String destinationName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AIHistoryStorySheet(destinationName: destinationName),
    );
  }

  void _showAddReviewSheet(BuildContext context, String destinationId, {Review? review}) {
    double selectedRating = review?.rating ?? 5.0;
    final TextEditingController commentController = TextEditingController(text: review?.comment ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review != null ? 'Chỉnh sửa đánh giá' : 'Viết đánh giá của bạn',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text('Bạn đánh giá bao nhiêu sao?', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < selectedRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 40,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedRating = index + 1.0;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: commentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Chia sẻ trải nghiệm của bạn...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF388E5E),
                      ),
                      onPressed: () async {
                        if (commentController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Vui lòng nhập bình luận')),
                          );
                          return;
                        }

                        final authProvider = context.read<AuthProvider>();
                        final user = authProvider.user;

                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Vui lòng đăng nhập để đánh giá')),
                          );
                          return;
                        }

                        if (review != null) {
                          // Cập nhật
                          await context.read<ReviewProvider>().updateReview(
                                review.id,
                                selectedRating,
                                commentController.text.trim(),
                              );
                        } else {
                          // Thêm mới
                          final newReview = Review(
                            id: '',
                            destinationId: destinationId,
                            userId: user.email,
                            userName: user.displayName,
                            userImageUrl: user.avatarUrl,
                            rating: selectedRating,
                            comment: commentController.text.trim(),
                            createdAt: DateTime.now(),
                          );
                          await context.read<ReviewProvider>().addReview(newReview);
                        }

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(review != null ? 'Đã cập nhật đánh giá' : 'Đã thêm đánh giá')),
                          );
                        }
                      },
                      child: Text(review != null ? 'Cập nhật' : 'Gửi đánh giá'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteReview(BuildContext context, String reviewId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa đánh giá'),
        content: const Text('Bạn có chắc chắn muốn xóa đánh giá này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<ReviewProvider>().deleteReview(reviewId);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã xóa đánh giá')),
                );
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showOptionsDialog(Review review) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Sửa đánh giá'),
            onTap: () {
              Navigator.pop(context);
              _showAddReviewSheet(context, review.destinationId, review: review);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Xóa đánh giá', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _confirmDeleteReview(context, review.id);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAudioPlayerCard(Destination destination) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF388E5E).withValues(alpha: 0.05),
            const Color(0xFF388E5E).withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF388E5E).withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Play/Stop Button
              GestureDetector(
                onTap: () {
                  if (_isTtsPlaying) {
                    _stopSpeak();
                  } else {
                    _speak(destination.description);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF388E5E),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF388E5E).withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isTtsPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Text Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isTtsPlaying ? 'Đang đọc giới thiệu...' : '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF388E5E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isTtsPlaying ? 'Chạm để dừng phát' : '',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // Speed control Chip & Voice Selector
              _buildVoiceSelectorChip(),
              const SizedBox(width: 8),
              _buildSpeedSelectorChip(),
            ],
          ),
          if (_isTtsPlaying) ...[
            const SizedBox(height: 12),
            const Divider(color: Color(0x1F0D9488), height: 1),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _VoiceWaveVisualizer(),
                SizedBox(width: 10),
                Text(
                  'Giọng nói trí tuệ nhân tạo',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF388E5E),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVoiceSelectorChip() {
    return PopupMenuButton<bool>(
      onSelected: (bool isFemale) async {
        await _ttsService.setGender(isFemale);
        setState(() {}); // Rebuild to update UI
        if (_isTtsPlaying) {
          // Restart with new voice
          _speak(widget.destination.description);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF388E5E).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _ttsService.isFemale ? Icons.face_3 : Icons.face,
              size: 14,
              color: const Color(0xFF388E5E),
            ),
            const SizedBox(width: 4),
            Text(
              _ttsService.isFemale ? "Giọng Nữ" : "Giọng Nam",
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF388E5E),
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: true,
          child: Row(
            children: [
              Icon(Icons.face_3, size: 20, color: Color(0xFF388E5E)),
              SizedBox(width: 8),
              Text('Giọng Nữ (Mặc định)'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: false,
          child: Row(
            children: [
              Icon(Icons.face, size: 20, color: Color(0xFF388E5E)),
              SizedBox(width: 8),
              Text('Giọng Nam'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpeedSelectorChip() {
    String speedLabel = "1.0x";
    final rate = _ttsService.speechRate;
    if (rate == 0.4) {
      speedLabel = "0.8x";
    } else if (rate == 0.6) {
      speedLabel = "1.2x";
    }

    return PopupMenuButton<double>(
      onSelected: (double newRate) async {
        await _ttsService.setSpeechRate(newRate);
        setState(() {});
        if (_isTtsPlaying) {
          // Restart with new speed
          _speak(widget.destination.description);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF388E5E).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.speed, size: 14, color: Color(0xFF388E5E)),
            const SizedBox(width: 4),
            Text(
              speedLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF388E5E),
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 0.4,
          child: Text('Tốc độ chậm (0.8x)'),
        ),
        const PopupMenuItem(
          value: 0.5,
          child: Text('Tốc độ chuẩn (1.0x)'),
        ),
        const PopupMenuItem(
          value: 0.6,
          child: Text('Tốc độ nhanh (1.2x)'),
        ),
      ],
    );
  }
}

class _VoiceWaveVisualizer extends StatefulWidget {
  const _VoiceWaveVisualizer();

  @override
  State<_VoiceWaveVisualizer> createState() => _VoiceWaveVisualizerState();
}

class _VoiceWaveVisualizerState extends State<_VoiceWaveVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(7, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            double value = (index % 2 == 0) 
                ? _controller.value 
                : 1.0 - _controller.value;
            // Adjust delays per bar using sine function
            double scale = 0.3 + 0.7 * (value + (index * 0.15) % 1.0);
            if (scale > 1.0) scale = 2.0 - scale;
            double height = 4.0 + (scale * 16.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.0),
              width: 3.0,
              height: height,
              decoration: BoxDecoration(
                color: const Color(0xFF388E5E),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        );
      }),
    );
  }
}


/// Bottom sheet hiển thị chi tiết điểm nổi bật bằng AI
class _HighlightDetailSheet extends StatefulWidget {
  final String highlight;
  final String destinationName;

  const _HighlightDetailSheet({
    required this.highlight,
    required this.destinationName,
  });

  @override
  State<_HighlightDetailSheet> createState() => _HighlightDetailSheetState();
}

class _HighlightDetailSheetState extends State<_HighlightDetailSheet> {
  final AIService _aiService = AIService();
  String _content = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final prompt =
        'Hãy mô tả chi tiết về "${widget.highlight}" tại ${widget.destinationName}, Thái Nguyên. '
        'Viết khoảng 3-5 câu, sinh động, hấp dẫn, giúp du khách hiểu rõ điểm nổi bật này. '
        'Có thể thêm thông tin lịch sử, ý nghĩa văn hóa, hoặc trải nghiệm du khách.';

    try {
      final response = await _aiService.sendMessage(prompt);
      if (mounted) {
        setState(() {
          _content = response;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _content = 'Không thể tải thông tin. Vui lòng thử lại.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF82).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded,
                      color: Color(0xFF4CAF82), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.highlight,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.destinationName,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge AI
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF82).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.smart_toy_rounded, size: 12, color: Color(0xFF4CAF82)),
                      SizedBox(width: 4),
                      Text(
                        'AI',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4CAF82),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey[100], height: 1),
          const SizedBox(height: 16),

          // Nội dung
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Color(0xFF4CAF82)),
                          SizedBox(height: 16),
                          Text(
                            'AI đang phân tích...',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : Text(
                      _content,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.7,
                        color: Color(0xFF2D3748),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Bottom sheet AI kể chuyện lịch sử
class _AIHistoryStorySheet extends StatefulWidget {
  final String destinationName;

  const _AIHistoryStorySheet({required this.destinationName});

  @override
  State<_AIHistoryStorySheet> createState() => _AIHistoryStorySheetState();
}

class _AIHistoryStorySheetState extends State<_AIHistoryStorySheet> {
  final AIService _aiService = AIService();
  final TtsService _ttsService = TtsService();
  String _content = '';
  bool _isLoading = true;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _toggleSpeak() async {
    if (_isSpeaking) {
      await _ttsService.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await _ttsService.speak(_content);
      // Ước tính thời gian đọc xong (khoảng 150 từ/phút)
      final words = _content.split(' ').length;
      final duration = Duration(seconds: (words / 2.5).ceil());
      Future.delayed(duration, () {
        if (mounted) setState(() => _isSpeaking = false);
      });
    }
  }

  Future<void> _loadHistory() async {
    final prompt =
        'Hãy kể chi tiết về lịch sử của "${widget.destinationName}" tại Thái Nguyên. '
        'Bao gồm: bối cảnh lịch sử, năm hình thành, các sự kiện quan trọng, '
        'nhân vật lịch sử liên quan, ý nghĩa văn hóa-lịch sử, và hiện trạng ngày nay. '
        'Viết sinh động, hấp dẫn như một câu chuyện lịch sử. Khoảng 200-300 từ.';

    try {
      final response = await _aiService.sendMessage(prompt);
      if (mounted) setState(() { _content = response; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _content = 'Không thể tải thông tin.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.history_edu_rounded, color: Colors.amber, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Câu chuyện lịch sử',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1A202C)),
                      ),
                      Text(
                        widget.destinationName,
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF82).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.smart_toy_rounded, size: 12, color: Color(0xFF4CAF82)),
                      SizedBox(width: 4),
                      Text('AI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF4CAF82))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey[100], height: 1),
          const SizedBox(height: 16),
          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Color(0xFF4CAF82)),
                          SizedBox(height: 16),
                          Text('AI đang tìm hiểu lịch sử...', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nút nghe
                        GestureDetector(
                          onTap: _toggleSpeak,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: _isSpeaking
                                  ? Colors.red.withValues(alpha: 0.1)
                                  : const Color(0xFF4CAF82).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _isSpeaking
                                    ? Colors.red.withValues(alpha: 0.3)
                                    : const Color(0xFF4CAF82).withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                                  color: _isSpeaking ? Colors.red : const Color(0xFF4CAF82),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isSpeaking ? 'Dừng đọc' : '🔊 Nghe AI kể chuyện',
                                  style: TextStyle(
                                    color: _isSpeaking ? Colors.red : const Color(0xFF4CAF82),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Nội dung text
                        Text(
                          _content,
                          style: const TextStyle(fontSize: 15, height: 1.75, color: Color(0xFF2D3748)),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
