import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/block_shape.dart';
import '../models/board_model.dart';
import '../services/api_service.dart';
import 'sound_manager.dart';

/// Main game controller using ChangeNotifier for state management.
class GameController extends ChangeNotifier {
  final BoardModel board = BoardModel();
  final SoundManager _soundManager = SoundManager();

  List<BlockShape?> availableBlocks = [];
  int score = 0;
  int highScore = 0;
  bool isGameOver = false;
  int combo = 0;

  // Tracking stats for backend
  int? playerId;
  int totalLinesCleared = 0;
  int totalBlocksPlaced = 0;

  // For hover preview
  int? hoverRow;
  int? hoverCol;
  BlockShape? hoverBlock;
  bool hoverValid = false;

  // Preview: which rows/cols will be cleared if block is placed
  Set<int> previewClearRows = {};
  Set<int> previewClearCols = {};

  // Selected block index (for tap-to-place)
  int? selectedBlockIndex;

  // Animation state
  int lastScoreGain = 0;
  bool showScorePopup = false;

  // Board GlobalKey for position calculation
  final GlobalKey boardGridKey = GlobalKey();

  // Actual cell size from board layout (set by GameBoard)
  double boardCellSize = 45.0;

  GameController() {
    _loadHighScore();
    _loadPlayerId();
    startNewGame();
  }

  Future<void> _loadHighScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      highScore = prefs.getInt('highScore') ?? 0;
      notifyListeners();
    } catch (e) {
      // Ignore errors
    }
  }

  Future<void> _saveHighScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('highScore', highScore);
    } catch (e) {
      // Ignore errors
    }
  }

  Future<void> _loadPlayerId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      playerId = prefs.getInt('playerId');
    } catch (e) {
      // Ignore
    }
  }

  /// Register with the backend. Returns error string or null on success.
  Future<String?> registerPlayer(String nickname, String password) async {
    final result = await ApiService.register(nickname, password);
    if (result == null) return 'Không kết nối được server';
    if (result['error'] != null) return result['error'] as String;

    playerId = (result['id'] as num).toInt();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('playerId', playerId!);
      await prefs.setString('nickname', nickname);
    } catch (e) {
      // Ignore
    }
    notifyListeners();
    return null; // success
  }

  /// Login with the backend. Returns error string or null on success.
  Future<String?> loginPlayer(String nickname, String password) async {
    final result = await ApiService.login(nickname, password);
    if (result == null) return 'Không kết nối được server';
    if (result['error'] != null) return result['error'] as String;

    playerId = (result['id'] as num).toInt();
    final serverHighScore = (result['highScore'] as num?)?.toInt() ?? 0;
    // Sync high score: take max of local and server
    if (serverHighScore > highScore) {
      highScore = serverHighScore;
      _saveHighScore();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('playerId', playerId!);
      await prefs.setString('nickname', nickname);
    } catch (e) {
      // Ignore
    }
    notifyListeners();
    return null; // success
  }

  /// Get saved nickname.
  Future<String?> getSavedNickname() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('nickname');
    } catch (e) {
      return null;
    }
  }

  /// Logout - clear playerId.
  Future<void> logout() async {
    playerId = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('playerId');
      await prefs.remove('nickname');
    } catch (e) {
      // Ignore
    }
    notifyListeners();
  }

  void startNewGame() {
    board.reset();
    score = 0;
    combo = 0;
    isGameOver = false;
    showScorePopup = false;
    lastScoreGain = 0;
    selectedBlockIndex = null;
    totalLinesCleared = 0;
    totalBlocksPlaced = 0;
    _generateNewBlocks();
    notifyListeners();
  }

  /// Generate new blocks - only shapes that can be placed on current board.
  void _generateNewBlocks() {
    List<BlockShape> validShapes = BlockShape.allShapes
        .where((shape) => board.canPlaceBlock(shape))
        .toList();

    if (validShapes.isEmpty) {
      availableBlocks = [];
      _triggerGameOver();
      return;
    }

    validShapes.shuffle(BlockShape.random);
    int count = validShapes.length < 3 ? validShapes.length : 3;
    availableBlocks = List<BlockShape?>.from(validShapes.take(count));
  }

  /// Select a block from the picker (for tap-to-place mode).
  void selectBlock(int index) {
    if (isGameOver) return;
    if (index < 0 || index >= availableBlocks.length) return;
    if (availableBlocks[index] == null) return;

    if (selectedBlockIndex == index) {
      // Deselect if tapping same block
      selectedBlockIndex = null;
    } else {
      selectedBlockIndex = index;
    }
    notifyListeners();
  }

  /// Tap on a cell to place the selected block.
  void tapCell(int row, int col) {
    if (isGameOver) return;
    if (selectedBlockIndex == null) return;

    final block = availableBlocks[selectedBlockIndex!];
    if (block == null) return;

    // Center the block on the tapped cell
    int targetRow = row - (block.rows ~/ 2);
    int targetCol = col - (block.cols ~/ 2);

    _placeBlock(selectedBlockIndex!, block, targetRow, targetCol);
  }

  /// Update hover position while dragging or moving mouse.
  void updateHover(BlockShape block, int row, int col) {
    hoverRow = row;
    hoverCol = col;
    hoverBlock = block;
    hoverValid = board.canPlace(block, row, col);

    // Calculate which rows/cols would be cleared if placed here
    previewClearRows = {};
    previewClearCols = {};
    if (hoverValid) {
      // Simulate placing the block temporarily
      for (int r = 0; r < block.rows; r++) {
        for (int c = 0; c < block.cols; c++) {
          if (block.shape[r][c]) {
            board.grid[row + r][col + c] = 1;
          }
        }
      }

      // Check which rows/cols become full
      previewClearRows = board.getFullRows().toSet();
      previewClearCols = board.getFullCols().toSet();

      // Undo the simulated placement
      for (int r = 0; r < block.rows; r++) {
        for (int c = 0; c < block.cols; c++) {
          if (block.shape[r][c]) {
            board.grid[row + r][col + c] = 0;
          }
        }
      }
    }

    notifyListeners();
  }

  /// Clear hover state.
  void clearHover() {
    hoverRow = null;
    hoverCol = null;
    hoverBlock = null;
    hoverValid = false;
    previewClearRows = {};
    previewClearCols = {};
    notifyListeners();
  }

  /// Place a block at the given position (from drag drop or tap).
  void placeBlockAt(int blockIndex, int row, int col) {
    if (isGameOver) return;
    if (blockIndex < 0 || blockIndex >= availableBlocks.length) return;
    final block = availableBlocks[blockIndex];
    if (block == null) return;

    _placeBlock(blockIndex, block, row, col);
  }

  /// Place block at position using global coordinates.
  void placeBlockAtGlobalPosition(int blockIndex, Offset globalPos) {
    if (isGameOver) return;
    if (blockIndex < 0 || blockIndex >= availableBlocks.length) return;
    final block = availableBlocks[blockIndex];
    if (block == null) return;

    final cellPos = _globalToCell(globalPos);
    if (cellPos == null) return;

    // Center block on the pointer
    int targetRow = cellPos.$1 - (block.rows ~/ 2);
    int targetCol = cellPos.$2 - (block.cols ~/ 2);

    _placeBlock(blockIndex, block, targetRow, targetCol);
  }

  /// Convert global position to grid cell (row, col).
  (int, int)? _globalToCell(Offset globalPos) {
    final RenderBox? gridBox =
        boardGridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return null;

    final localPos = gridBox.globalToLocal(globalPos);
    final size = gridBox.size;
    final cellSize = size.width / BoardModel.boardSize;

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

  /// Internal method to place a block.
  void _placeBlock(int blockIndex, BlockShape block, int row, int col) {
    if (!board.canPlace(block, row, col)) return;

    // Place on board
    board.placeBlock(block, row, col);
    availableBlocks[blockIndex] = null;
    selectedBlockIndex = null;
    totalBlocksPlaced++;

    // Score for placing
    int placementScore = block.cellCount;
    score += placementScore;
    _soundManager.playPlace();

    // Check and clear completed lines
    int lineScore = _checkAndClearLines();
    int totalGain = placementScore + lineScore;

    if (lineScore > 0) {
      lastScoreGain = totalGain;
      showScorePopup = true;
      _scheduleHidePopup();
    }

    // Check if we need new blocks
    bool allUsed = availableBlocks.every((b) => b == null);
    if (allUsed) {
      _generateNewBlocks();
    }

    // Check if remaining blocks can still be placed
    if (!isGameOver) {
      List<BlockShape?> remaining = availableBlocks
          .where((b) => b != null)
          .toList();
      if (remaining.isNotEmpty && !board.canPlaceAny(remaining)) {
        _triggerGameOver();
      }
    }

    // Update high score
    if (score > highScore) {
      highScore = score;
      _saveHighScore();
    }

    clearHover();
    notifyListeners();
  }

  /// Check for completed lines and clear them. Returns bonus score.
  int _checkAndClearLines() {
    List<int> fullRows = board.getFullRows();
    List<int> fullCols = board.getFullCols();

    if (fullRows.isEmpty && fullCols.isEmpty) {
      combo = 0;
      return 0;
    }

    int lineCount = fullRows.length + fullCols.length;
    combo++;

    // Clear the lines (NO gravity in Wood Block Puzzle)
    board.clearLines(fullRows, fullCols);
    totalLinesCleared += lineCount;

    // Score: 10 per line + combo bonus
    int lineScore = 10 * lineCount;
    int comboBonus = combo > 1 ? (combo * 5) : 0;
    int totalGain = lineScore + comboBonus;
    score += totalGain;

    if (lineCount > 1 || combo > 1) {
      _soundManager.playCombo();
    } else {
      _soundManager.playClear();
    }

    return totalGain;
  }

  void _triggerGameOver() {
    isGameOver = true;
    if (score > highScore) {
      highScore = score;
      _saveHighScore();
    }
    _soundManager.playGameOver();

    // Send score to backend
    if (playerId != null) {
      ApiService.submitScore(
        playerId: playerId!,
        score: score,
        linesCleared: totalLinesCleared,
        blocksPlaced: totalBlocksPlaced,
      );
    }
  }

  void _scheduleHidePopup() {
    Future.delayed(const Duration(milliseconds: 1200), () {
      showScorePopup = false;
      notifyListeners();
    });
  }

  /// Check if a specific block can be placed anywhere.
  bool canBlockBePlaced(BlockShape block) {
    return board.canPlaceBlock(block);
  }

  @override
  void dispose() {
    _soundManager.dispose();
    super.dispose();
  }
}
