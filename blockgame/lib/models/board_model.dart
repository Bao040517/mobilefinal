import 'block_shape.dart';

/// Represents the game board (8x8 grid).
class BoardModel {
  static const int boardSize = 8;

  /// Grid data: 0 = empty, >0 = occupied.
  final List<List<int>> grid;

  /// Color values stored for each placed block cell.
  final List<List<int>> colorGrid;

  BoardModel()
    : grid = List.generate(boardSize, (_) => List.filled(boardSize, 0)),
      colorGrid = List.generate(boardSize, (_) => List.filled(boardSize, 0));

  /// Reset the board.
  void reset() {
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        grid[r][c] = 0;
        colorGrid[r][c] = 0;
      }
    }
  }

  /// Check if block can be placed at the given position.
  bool canPlace(BlockShape block, int row, int col) {
    for (int r = 0; r < block.rows; r++) {
      for (int c = 0; c < block.cols; c++) {
        if (block.shape[r][c]) {
          int newRow = row + r;
          int newCol = col + c;
          if (newRow < 0 ||
              newRow >= boardSize ||
              newCol < 0 ||
              newCol >= boardSize) {
            return false;
          }
          if (grid[newRow][newCol] != 0) {
            return false;
          }
        }
      }
    }
    return true;
  }

  /// Place block on the board. Returns true if successful.
  bool placeBlock(BlockShape block, int row, int col) {
    if (!canPlace(block, row, col)) return false;

    for (int r = 0; r < block.rows; r++) {
      for (int c = 0; c < block.cols; c++) {
        if (block.shape[r][c]) {
          grid[row + r][col + c] = 1;
          colorGrid[row + r][col + c] = block.color.toARGB32();
        }
      }
    }
    return true;
  }

  /// Get list of full row indices.
  List<int> getFullRows() {
    List<int> fullRows = [];
    for (int r = 0; r < boardSize; r++) {
      bool full = true;
      for (int c = 0; c < boardSize; c++) {
        if (grid[r][c] == 0) {
          full = false;
          break;
        }
      }
      if (full) fullRows.add(r);
    }
    return fullRows;
  }

  /// Get list of full column indices.
  List<int> getFullCols() {
    List<int> fullCols = [];
    for (int c = 0; c < boardSize; c++) {
      bool full = true;
      for (int r = 0; r < boardSize; r++) {
        if (grid[r][c] == 0) {
          full = false;
          break;
        }
      }
      if (full) fullCols.add(c);
    }
    return fullCols;
  }

  /// Clear specified rows and columns. Returns total cells cleared.
  /// NO GRAVITY - blocks stay in place (standard Wood Block Puzzle).
  int clearLines(List<int> rows, List<int> cols) {
    int cleared = 0;
    Set<String> cellsToClear = {};

    for (int r in rows) {
      for (int c = 0; c < boardSize; c++) {
        cellsToClear.add('$r,$c');
      }
    }
    for (int c in cols) {
      for (int r = 0; r < boardSize; r++) {
        cellsToClear.add('$r,$c');
      }
    }

    for (var key in cellsToClear) {
      var parts = key.split(',');
      int r = int.parse(parts[0]);
      int c = int.parse(parts[1]);
      if (grid[r][c] != 0) cleared++;
      grid[r][c] = 0;
      colorGrid[r][c] = 0;
    }

    return cleared;
  }

  /// Check if any of the given blocks can be placed anywhere on the board.
  bool canPlaceAny(List<BlockShape?> blocks) {
    for (var block in blocks) {
      if (block == null) continue;
      if (canPlaceBlock(block)) return true;
    }
    return false;
  }

  /// Check if a specific block can be placed anywhere on the board.
  bool canPlaceBlock(BlockShape block) {
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (canPlace(block, r, c)) return true;
      }
    }
    return false;
  }
}
