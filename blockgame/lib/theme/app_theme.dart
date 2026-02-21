import 'package:flutter/material.dart';

/// App theme with wood-inspired colors and styling.
class AppTheme {
  // Background colors
  static const Color backgroundDark = Color(0xFF2C1810);
  static const Color backgroundMedium = Color(0xFF3E2723);
  static const Color backgroundLight = Color(0xFF5D4037);

  // Board colors
  static const Color boardBackground = Color(0xFF4E342E);
  static const Color cellEmpty = Color(0xFF6D4C41);
  static const Color cellEmptyLight = Color(0xFF795548);
  static const Color cellBorder = Color(0xFF3E2723);

  // Text colors
  static const Color textPrimary = Color(0xFFFFF8E1);
  static const Color textSecondary = Color(0xFFFFCC80);
  static const Color textAccent = Color(0xFFFFD54F);

  // UI colors
  static const Color buttonColor = Color(0xFF8D6E63);
  static const Color buttonHighlight = Color(0xFFA1887F);
  static const Color dialogBackground = Color(0xFF3E2723);
  static const Color dividerColor = Color(0xFF6D4C41);

  // Block colors (diverse palette)
  static const List<Color> blockColors = [
    Color(0xFFFFD700), // Vàng ánh kim
    Color(0xFF4FC3F7), // Xanh dương
    Color(0xFFFF8A65), // Cam
    Color(0xFFEF5350), // Đỏ san hô
    Color(0xFF81C784), // Xanh lá nhạt
    Color(0xFFBA68C8), // Tím lavender
    Color(0xFFF06292), // Hồng đậm
    Color(0xFF26A69A), // Ngọc lục bảo
    Color(0xFF42A5F5), // Xanh cobalt
    Color(0xFFFF7043), // Cam đậm
    Color(0xFF66BB6A), // Xanh lá đậm
    Color(0xFF7E57C2), // Tím đậm
  ];

  // Hover/preview colors
  static const Color hoverValid = Color(0x6600E676);
  static const Color hoverInvalid = Color(0x66FF5252);

  // Clearing animation color
  static const Color clearingColor = Color(0xCCFFFFFF);

  // Gradient for background
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3E2723), Color(0xFF2C1810), Color(0xFF1B0F0A)],
  );

  // Board gradient
  static const LinearGradient boardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5D4037), Color(0xFF4E342E)],
  );

  // Score panel gradient
  static const LinearGradient scorePanelGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5D4037), Color(0xFF4E342E), Color(0xFF3E2723)],
  );

  static BoxDecoration get woodPanelDecoration => BoxDecoration(
    gradient: scorePanelGradient,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFF6D4C41), width: 2),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.4),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration get boardDecoration => BoxDecoration(
    gradient: boardGradient,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: const Color(0xFF795548), width: 3),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.5),
        blurRadius: 12,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: const Color(0xFF8D6E63).withValues(alpha: 0.3),
        blurRadius: 4,
        offset: const Offset(0, -2),
      ),
    ],
  );
}
