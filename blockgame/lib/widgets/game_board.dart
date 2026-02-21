import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../models/block_shape.dart';
import '../models/board_model.dart';
import '../theme/app_theme.dart';
import '../theme/wood_painter.dart';

/// The main 8x8 game board widget.
/// Shows shadow preview while dragging a block over the board.
class GameBoard extends StatelessWidget {
  const GameBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, game, child) {
        return Container(
          decoration: AppTheme.boardDecoration,
          padding: const EdgeInsets.all(6),
          child: AspectRatio(
            aspectRatio: 1.0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellSize = constraints.maxWidth / BoardModel.boardSize;
                game.boardCellSize = cellSize;
                // DragTarget wraps the grid for hover preview ONLY
                // Actual placement is done via Draggable.onDragEnd
                return DragTarget<Map<String, dynamic>>(
                  onWillAcceptWithDetails: (_) => true,
                  onMove: (details) {
                    // Calculate hover position from pointer
                    final block = details.data['block'] as BlockShape?;
                    if (block == null) return;

                    final pos = _globalToCell(
                      game.boardGridKey,
                      details.offset,
                      cellSize,
                    );
                    if (pos == null) return;

                    int targetRow = pos.$1 - (block.rows ~/ 2);
                    int targetCol = pos.$2 - (block.cols ~/ 2);
                    game.updateHover(block, targetRow, targetCol);
                  },
                  onLeave: (_) {
                    game.clearHover();
                  },
                  onAcceptWithDetails: (_) {
                    // Do nothing - placement handled by Draggable.onDragEnd
                    game.clearHover();
                  },
                  builder: (context, candidateData, rejectedData) {
                    return Stack(
                      children: [
                        // The grid
                        Column(
                          key: game.boardGridKey,
                          children: List.generate(BoardModel.boardSize, (row) {
                            return Row(
                              children: List.generate(BoardModel.boardSize, (
                                col,
                              ) {
                                return _buildCell(
                                  context,
                                  game,
                                  row,
                                  col,
                                  cellSize,
                                );
                              }),
                            );
                          }),
                        ),
                        // Score popup
                        if (game.showScorePopup && game.lastScoreGain > 0)
                          Center(
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey('popup_${game.score}'),
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 800),
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: (1.0 - value * 0.8).clamp(0.0, 1.0),
                                  child: Transform.translate(
                                    offset: Offset(0, -60 * value),
                                    child: Transform.scale(
                                      scale: 1.0 + value * 0.3,
                                      child: Text(
                                        '+${game.lastScoreGain}',
                                        style: TextStyle(
                                          color: AppTheme.textAccent,
                                          fontSize: 40,
                                          fontWeight: FontWeight.bold,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.8,
                                              ),
                                              offset: const Offset(2, 2),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// Convert global position to grid cell.
  static (int, int)? _globalToCell(
    GlobalKey gridKey,
    Offset globalPos,
    double cellSize,
  ) {
    final RenderBox? gridBox =
        gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return null;

    final localPos = gridBox.globalToLocal(globalPos);
    int col = (localPos.dx / cellSize).floor();
    int row = (localPos.dy / cellSize).floor();

    if (row < 0 ||
        row >= BoardModel.boardSize ||
        col < 0 ||
        col >= BoardModel.boardSize) {
      return null;
    }
    return (row, col);
  }

  Widget _buildCell(
    BuildContext context,
    GameController game,
    int row,
    int col,
    double cellSize,
  ) {
    final isFilled = game.board.grid[row][col] != 0;

    // Check hover/shadow preview
    bool isPreviewCell = false;
    bool isPreviewValid = false;

    if (game.hoverBlock != null &&
        game.hoverRow != null &&
        game.hoverCol != null) {
      final block = game.hoverBlock!;
      final hRow = game.hoverRow!;
      final hCol = game.hoverCol!;
      int relRow = row - hRow;
      int relCol = col - hCol;
      if (relRow >= 0 &&
          relRow < block.rows &&
          relCol >= 0 &&
          relCol < block.cols &&
          block.shape[relRow][relCol]) {
        isPreviewCell = true;
        isPreviewValid = game.hoverValid;
      }
    }

    // Check if this cell is in a row/col that will be cleared
    final isClearPreview =
        game.previewClearRows.contains(row) ||
        game.previewClearCols.contains(col);

    Color cellColor;
    if (isFilled) {
      cellColor = Color(game.board.colorGrid[row][col]);
    } else if (isPreviewCell) {
      cellColor = isPreviewValid ? AppTheme.hoverValid : AppTheme.hoverInvalid;
    } else {
      cellColor = (row + col) % 2 == 0
          ? AppTheme.cellEmpty
          : AppTheme.cellEmptyLight;
    }

    return GestureDetector(
      onTap: () => game.tapCell(row, col),
      child: MouseRegion(
        onHover: (_) {
          // Show preview for selected block (tap mode)
          if (game.selectedBlockIndex != null) {
            final block = game.availableBlocks[game.selectedBlockIndex!];
            if (block != null) {
              int targetRow = row - (block.rows ~/ 2);
              int targetCol = col - (block.cols ~/ 2);
              game.updateHover(block, targetRow, targetCol);
            }
          }
        },
        onExit: (_) {
          if (game.selectedBlockIndex != null) {
            game.clearHover();
          }
        },
        child: SizedBox(
          width: cellSize,
          height: cellSize,
          child: Container(
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: (isClearPreview && game.hoverBlock != null)
                  ? game.hoverBlock!.color
                  : isFilled
                  ? null
                  : cellColor,
              boxShadow: (isClearPreview && game.hoverBlock != null) || isFilled
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        offset: const Offset(1, 1),
                        blurRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: (isClearPreview && game.hoverBlock != null)
                // Clear preview: paint entire cell solid with block color
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: CustomPaint(
                      size: Size(cellSize, cellSize),
                      painter: WoodPainter(
                        baseColor: game.hoverBlock!.color,
                        seed: row * BoardModel.boardSize + col,
                      ),
                    ),
                  )
                : isFilled
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: CustomPaint(
                      size: Size(cellSize, cellSize),
                      painter: WoodPainter(
                        baseColor: cellColor,
                        seed: row * BoardModel.boardSize + col,
                      ),
                    ),
                  )
                : isPreviewCell
                ? Container(
                    decoration: BoxDecoration(
                      color: cellColor,
                      borderRadius: BorderRadius.circular(3),
                      border: isPreviewValid
                          ? Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            )
                          : null,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
