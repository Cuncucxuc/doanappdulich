import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DestinationImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const DestinationImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSvg = imageUrl.toLowerCase().endsWith('.svg');

    if (imageUrl.startsWith('http')) {
      // Nếu là link mạng
      if (isSvg) {
        return SvgPicture.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          placeholderBuilder: (BuildContext context) => const Center(
            child: CircularProgressIndicator(color: Color(0xFF388E5E)),
          ),
          errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
        );
      }
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    } else {
      // Nếu là link Asset (ảnh trong máy)
      if (isSvg) {
        return SvgPicture.asset(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          placeholderBuilder: (BuildContext context) => const Center(
            child: CircularProgressIndicator(color: Color(0xFF388E5E)),
          ),
          errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
        );
      }
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    }
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
    );
  }
}

