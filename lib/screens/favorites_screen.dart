import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/favorite_provider.dart';
import '../providers/destination_provider.dart';
import '../providers/travel_post_provider.dart';
import 'destination_detail_screen.dart';
import '../widgets/destination_image.dart';
import '../models/destination.dart';
import '../models/travel_post.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 110,
        title: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Yêu thích',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lưu lại những địa điểm bạn yêu thích',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              _buildRightHeaderGraphic(),
            ],
          ),
        ),
        flexibleSpace: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/hinhhihih.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4CAF82), Color(0xFF388E5E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.3),
                      Colors.black.withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: const _CombinedFavoritesList(),
    );
  }

  Widget _buildRightHeaderGraphic() {
    return SizedBox(
      width: 70,
      height: 70,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.favorite_rounded,
            color: Color(0xFF80E8D9), // Beautiful mint-green heart
            size: 40,
          ),
          const Positioned(
            left: 6,
            top: 14,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFFDD835),
              size: 14,
            ),
          ),
          const Positioned(
            right: 4,
            top: 10,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFFDD835),
              size: 16,
            ),
          ),
          const Positioned(
            left: 2,
            bottom: 12,
            child: Icon(
              Icons.star_rounded,
              color: Color(0xFFFDD835),
              size: 12,
            ),
          ),
          const Positioned(
            right: 8,
            bottom: 10,
            child: Icon(
              Icons.star_rounded,
              color: Color(0xFFFDD835),
              size: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _CombinedFavoritesList extends StatelessWidget {
  const _CombinedFavoritesList();

  @override
  Widget build(BuildContext context) {
    return Consumer3<FavoriteProvider, DestinationProvider, TravelPostProvider>(
      builder: (context, favoriteProvider, destinationProvider, postProvider, child) {
        final allDestinations = destinationProvider.destinations;
        final favoriteDestinations = allDestinations
            .where((d) => favoriteProvider.isFavorite(d.id))
            .toList();

        final allPosts = postProvider.posts;
        final favoritePosts = allPosts
            .where((p) => favoriteProvider.isFavorite(p.id))
            .toList();

        final Set<String> addedDestinationIds = {};
        final List<Destination> uniqueDestinations = [];
        
        for (var dest in favoriteDestinations) {
          if (!addedDestinationIds.contains(dest.id)) {
            addedDestinationIds.add(dest.id);
            uniqueDestinations.add(dest);
          }
        }

        if (uniqueDestinations.isEmpty && favoritePosts.isEmpty) {
          return _buildEmptyState(context);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: uniqueDestinations.length + favoritePosts.length,
          itemBuilder: (context, index) {
            if (index < uniqueDestinations.length) {
              final dest = uniqueDestinations[index];
              return _buildDestinationCard(context, dest, index, favoriteProvider);
            } else {
              final postIndex = index - uniqueDestinations.length;
              final post = favoritePosts[postIndex];
              return _buildPostCard(context, post, index, favoriteProvider);
            }
          },
        );
      },
    );
  }

  Widget _buildDestinationCard(BuildContext context, Destination dest, int index, FavoriteProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DestinationDetailScreen(destination: dest),
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: DestinationImage(
                      imageUrl: dest.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4CAF82).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Địa điểm',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF4CAF82),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dest.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              dest.location,
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () {
                    provider.toggleFavorite(dest.id, FavoriteType.destination);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index * 50).ms)
        .slideX(begin: 0.05, end: 0, delay: (index * 50).ms);
  }

  Widget _buildPostCard(BuildContext context, TravelPost post, int index, FavoriteProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Chức năng xem chi tiết bài đăng đang phát triển')),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: post.imageUrls.isNotEmpty
                        ? Image.network(post.imageUrls[0], fit: BoxFit.cover)
                        : Container(color: Colors.grey[200], child: const Icon(Icons.image_not_supported)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Cộng đồng',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        post.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        post.userName,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy').format(post.createdAt),
                        style: TextStyle(color: Colors.grey[400], fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () {
                    provider.toggleFavorite(post.id, FavoriteType.post);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index * 50).ms)
        .slideX(begin: 0.05, end: 0, delay: (index * 50).ms);
  }

  Widget _buildEmptyIllustration(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 10,
            child: Container(
              width: 300,
              height: 120,
              color: Colors.transparent,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    left: 20,
                    bottom: -10,
                    child: Container(
                      width: 140,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2F1).withValues(alpha: 0.5),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(80),
                          topRight: Radius.circular(80),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 30,
                    bottom: -15,
                    child: Container(
                      width: 160,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB2DFDB).withValues(alpha: 0.4),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(90),
                          topRight: Radius.circular(90),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 60,
                    bottom: 10,
                    child: Icon(Icons.park_rounded, color: const Color(0xFF80CBC4).withValues(alpha: 0.8), size: 40),
                  ),
                  Positioned(
                    left: 90,
                    bottom: 5,
                    child: Icon(Icons.park_rounded, color: const Color(0xFF4DB6AC).withValues(alpha: 0.8), size: 48),
                  ),
                  Positioned(
                    right: 80,
                    bottom: 8,
                    child: Icon(Icons.park_rounded, color: const Color(0xFF80CBC4).withValues(alpha: 0.7), size: 36),
                  ),
                  Positioned(
                    left: 40,
                    top: 10,
                    child: Icon(Icons.cloud_queue_rounded, color: Colors.grey[300], size: 28),
                  ),
                  Positioned(
                    right: 50,
                    top: 20,
                    child: Icon(Icons.cloud_queue_rounded, color: Colors.grey[300], size: 24),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 10,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 2),
              curve: Curves.easeInOutSine,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, 8 * (value - 0.5)),
                  child: child,
                );
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF82).withValues(alpha: 0.08),
                      blurRadius: 20,
                      spreadRadius: 5,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFF80E8D9),
                  size: 96,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildEmptyIllustration(context),
            const SizedBox(height: 24),
            const Text(
              'Chưa có mục yêu thích nào',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Hãy khám phá và lưu lại những địa điểm\nbạn yêu thích nhé!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Hãy chuyển sang mục Khám phá để lưu địa điểm bạn yêu thích nhé!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF4CAF82), width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                backgroundColor: Colors.white,
              ),
              child: const Text(
                'Khám phá ngay',
                style: TextStyle(
                  color: Color(0xFF4CAF82),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
