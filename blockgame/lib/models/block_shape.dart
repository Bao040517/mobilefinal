import 'dart:math';
import 'dart:ui';

/// Represents a block shape that can be placed on the board.
class BlockShape {
  final String name;
  final List<List<bool>> shape;
  final Color color;

  const BlockShape({
    required this.name,
    required this.shape,
    required this.color,
  });

  int get rows => shape.length;
  int get cols => shape.isEmpty ? 0 : shape[0].length;

  /// Count of filled cells in this block.
  int get cellCount {
    int count = 0;
    for (var row in shape) {
      for (var cell in row) {
        if (cell) count++;
      }
    }
    return count;
  }

  static final Random random = Random();

  /// All block shapes (max 4 cells each).
  static final List<BlockShape> allShapes = [
    // 1. Dot (1 cell)
    BlockShape(
      name: 'Dot',
      shape: [
        [true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 2. Line2H (2 cells)
    BlockShape(
      name: 'Line2H',
      shape: [
        [true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 3. Line3H (3 cells)
    BlockShape(
      name: 'Line3H',
      shape: [
        [true, true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 4. Line4H (4 cells)
    BlockShape(
      name: 'Line4H',
      shape: [
        [true, true, true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 5. Line2V (2 cells)
    BlockShape(
      name: 'Line2V',
      shape: [
        [true],
        [true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 6. Line3V (3 cells)
    BlockShape(
      name: 'Line3V',
      shape: [
        [true],
        [true],
        [true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 7. Line4V (4 cells)
    BlockShape(
      name: 'Line4V',
      shape: [
        [true],
        [true],
        [true],
        [true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 8. Square2x2 (4 cells)
    BlockShape(
      name: 'Square2x2',
      shape: [
        [true, true],
        [true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 9. L-shape bottom-left (4 cells)
    BlockShape(
      name: 'L_BottomLeft',
      shape: [
        [true, false],
        [true, false],
        [true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 10. L-shape bottom-right (4 cells)
    BlockShape(
      name: 'L_BottomRight',
      shape: [
        [false, true],
        [false, true],
        [true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 11. L-shape top-left (4 cells)
    BlockShape(
      name: 'L_TopLeft',
      shape: [
        [true, true],
        [true, false],
        [true, false],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 12. L-shape top-right (4 cells)
    BlockShape(
      name: 'L_TopRight',
      shape: [
        [true, true],
        [false, true],
        [false, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 13. T-shape down (4 cells)
    BlockShape(
      name: 'T_Down',
      shape: [
        [true, true, true],
        [false, true, false],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 14. T-shape up (4 cells)
    BlockShape(
      name: 'T_Up',
      shape: [
        [false, true, false],
        [true, true, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 15. S-shape (4 cells)
    BlockShape(
      name: 'S_Shape',
      shape: [
        [false, true],
        [true, true],
        [true, false],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 16. Z-shape (4 cells)
    BlockShape(
      name: 'Z_Shape',
      shape: [
        [true, false],
        [true, true],
        [false, true],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 17. Corner top-left (3 cells)
    BlockShape(
      name: 'Corner_TL',
      shape: [
        [true, true],
        [true, false],
      ],
      color: const Color(0xFFD4A574),
    ),
    // 18. Corner top-right (3 cells)
    BlockShape(
      name: 'Corner_TR',
      shape: [
        [true, true],
        [false, true],
      ],
      color: const Color(0xFFD4A574),
    ),
  ];
}
