import 'package:flutter/material.dart';

/// Bảng màu thống nhất cho toàn bộ app
/// Màu chủ đạo: Xanh lá chè nhẹ (Tea Green)
class AppColors {
  // Màu chính - Xanh lá chè
  static const Color primary = Color(0xFF4CAF82);        // Xanh lá chè chính
  static const Color primaryDark = Color(0xFF388E5E);    // Xanh lá chè đậm
  static const Color primaryLight = Color(0xFF80C9A0);   // Xanh lá chè nhạt
  static const Color primarySurface = Color(0xFFE8F5EE); // Nền xanh lá rất nhạt

  // Gradient
  static const List<Color> primaryGradient = [
    Color(0xFF4CAF82),
    Color(0xFF388E5E),
  ];

  // Text
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMedium = Color(0xFF475569);
  static const Color textLight = Color(0xFF94A3B8);

  // Background
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);

  // Accent
  static const Color accent = Color(0xFFFDD835);   // Vàng sao
  static const Color error = Color(0xFFE53935);    // Đỏ lỗi
  static const Color success = Color(0xFF4CAF82);  // Xanh thành công
}
