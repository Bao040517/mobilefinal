import 'package:flutter_test/flutter_test.dart';
import 'package:blockgame/models/board_model.dart';
import 'package:blockgame/models/block_shape.dart';

void main() {
  group('BoardModel Tests', () {
    late BoardModel board;

    setUp(() {
      board = BoardModel();
    });

    test('Board initializes with all empty cells', () {
      for (int r = 0; r < BoardModel.boardSize; r++) {
        for (int c = 0; c < BoardModel.boardSize; c++) {
          expect(board.grid[r][c], 0);
        }
      }
    });

    test('Can place a dot block on empty board', () {
      final dot = BlockShape.allShapes[0]; // Dot
      expect(board.canPlace(dot, 0, 0), true);
      expect(board.canPlace(dot, 7, 7), true);
    });

    test('Cannot place block outside board', () {
      final line3 = BlockShape.allShapes[2]; // Line3H
      expect(board.canPlace(line3, 0, 6), false); // Would go past col 8
    });

    test('Place block fills grid correctly', () {
      final dot = BlockShape.allShapes[0]; // Dot
      expect(board.placeBlock(dot, 3, 3), true);
      expect(board.grid[3][3], 1);
    });

    test('Cannot place block on occupied cell', () {
      final dot = BlockShape.allShapes[0];
      board.placeBlock(dot, 0, 0);
      expect(board.canPlace(dot, 0, 0), false);
    });

    test('Full row detection works', () {
      final dot = BlockShape.allShapes[0]; // Dot
      for (int c = 0; c < BoardModel.boardSize; c++) {
        board.placeBlock(dot, 0, c);
      }
      expect(board.getFullRows(), [0]);
    });

    test('Full column detection works', () {
      final dot = BlockShape.allShapes[0]; // Dot
      for (int r = 0; r < BoardModel.boardSize; r++) {
        board.placeBlock(dot, r, 0);
      }
      expect(board.getFullCols(), [0]);
    });

    test('Clear lines removes cells', () {
      final dot = BlockShape.allShapes[0]; // Dot
      for (int c = 0; c < BoardModel.boardSize; c++) {
        board.placeBlock(dot, 0, c);
      }
      board.clearLines([0], []);
      for (int c = 0; c < BoardModel.boardSize; c++) {
        expect(board.grid[0][c], 0);
      }
    });

    test('Reset clears entire board', () {
      final square = BlockShape.allShapes[7]; // Square2x2
      board.placeBlock(square, 0, 0);
      board.reset();
      for (int r = 0; r < BoardModel.boardSize; r++) {
        for (int c = 0; c < BoardModel.boardSize; c++) {
          expect(board.grid[r][c], 0);
        }
      }
    });
  });

  group('BlockShape Tests', () {
    test('All 18 shapes are defined', () {
      expect(BlockShape.allShapes.length, 18);
    });

    test('All blocks have max 4 cells', () {
      for (var shape in BlockShape.allShapes) {
        expect(shape.cellCount, lessThanOrEqualTo(4));
      }
    });

    test('Cell count is correct for Dot', () {
      expect(BlockShape.allShapes[0].cellCount, 1);
    });

    test('Cell count is correct for Square2x2', () {
      expect(BlockShape.allShapes[7].cellCount, 4);
    });

    test('Cell count is correct for L-shapes', () {
      // L_BottomLeft at index 8
      expect(BlockShape.allShapes[8].cellCount, 4);
    });
  });
}
