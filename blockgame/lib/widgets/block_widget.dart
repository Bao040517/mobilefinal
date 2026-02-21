import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../models/block_shape.dart';
import '../theme/app_theme.dart';
import '../theme/wood_painter.dart';

/// Widget for a draggable/tappable block piece in the picker area.
class BlockWidget extends StatelessWidget {
  final BlockShape? block;
  final int index;
  final double scaleFactor;
  final bool canPlace;

  const BlockWidget({
    super.key,
    required this.block,
    required this.index,
    this.scaleFactor = 1.0,
    this.canPlace = true,
  });

  @override
  Widget build(BuildContext context) {
    if (block == null) {
      return SizedBox(width: 80 * scaleFactor, height: 80 * scaleFactor);
    }

    final game = context.read<GameController>();
    final isSelected = game.selectedBlockIndex == index;

    final blockWidget = _buildBlockShape(block!, scaleFactor);

    if (!canPlace) {
      return Opacity(opacity: 0.4, child: blockWidget);
    }

    // Support BOTH tap-to-select AND drag
    // Calculate actual board cell size for accurate feedback
    double boardCellSize = 45.0; // fallback
    final gridBox =
        game.boardGridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox != null) {
      boardCellSize = gridBox.size.width / 8; // boardSize = 8
    }

    return GestureDetector(
      onTap: () => game.selectBlock(index),
      child: Draggable<Map<String, dynamic>>(
        data: {'block': block, 'index': index},
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: Transform.translate(
          offset: Offset(
            -(block!.cols * boardCellSize) / 2,
            -(block!.rows * boardCellSize) / 2,
          ),
          child: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: 0.7,
              child: _buildFeedbackShape(block!, boardCellSize),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.2, child: blockWidget),
        onDragEnd: (details) {
          // Use global position to place via controller
          game.placeBlockAtGlobalPosition(index, details.offset);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(isSelected ? 4 : 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: isSelected
                ? Border.all(color: AppTheme.textAccent, width: 2)
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.textAccent.withValues(alpha: 0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: blockWidget,
        ),
      ),
    );
  }

  static Widget _buildBlockShape(BlockShape block, double scale) {
    final cellSize = 28.0 * scale;
    return Container(
      padding: EdgeInsets.all(4 * scale),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(block.rows, (r) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(block.cols, (c) {
              if (block.shape[r][c]) {
                return _buildSingleCell(
                  cellSize,
                  block.color,
                  r * block.cols + c,
                );
              } else {
                return SizedBox(width: cellSize, height: cellSize);
              }
            }),
          );
        }),
      ),
    );
  }

  static Widget _buildSingleCell(double size, Color color, int seed) {
    return Container(
      width: size,
      height: size,
      margin: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            offset: const Offset(1, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CustomPaint(
          painter: WoodPainter(baseColor: color, seed: seed),
        ),
      ),
    );
  }

  /// Build block for drag feedback — matches board cell size exactly.
  /// No padding, margin=1 same as board cells.
  static Widget _buildFeedbackShape(BlockShape block, double cellSize) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(block.rows, (r) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(block.cols, (c) {
            if (block.shape[r][c]) {
              return SizedBox(
                width: cellSize,
                height: cellSize,
                child: Container(
                  margin: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        offset: const Offset(1, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: CustomPaint(
                      painter: WoodPainter(
                        baseColor: block.color,
                        seed: r * block.cols + c,
                      ),
                    ),
                  ),
                ),
              );
            } else {
              return SizedBox(width: cellSize, height: cellSize);
            }
          }),
        );
      }),
    );
  }
}
