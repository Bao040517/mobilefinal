import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/game_board.dart';
import '../widgets/block_widget.dart';
import '../widgets/score_board.dart';
import '../widgets/game_over_dialog.dart';
import 'leaderboard_screen.dart';
import 'login_screen.dart';

/// Main game screen combining all game elements.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  bool _gameOverShown = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Consumer<GameController>(
            builder: (context, game, child) {
              // Show game over dialog
              if (game.isGameOver && !_gameOverShown) {
                _gameOverShown = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _showGameOverDialog(context, game);
                });
              }

              return Column(
                children: [
                  const SizedBox(height: 12),
                  // Header with title and controls
                  _buildHeader(context, game),
                  const SizedBox(height: 12),
                  // Score board
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const ScoreBoard(),
                  ),
                  const SizedBox(height: 16),
                  // Game board - takes all remaining space
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: const GameBoard(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Block picker - FIXED height
                  _buildBlockPicker(game),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, GameController game) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Player info: name + high score
          Expanded(
            child: FutureBuilder<String?>(
              future: game.getSavedNickname(),
              builder: (context, snapshot) {
                final nickname = snapshot.data ?? 'Player';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '👤 $nickname',
                      style: const TextStyle(
                        color: AppTheme.textAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '🏆 Kỷ lục: ${game.highScore}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Controls
          Row(
            children: [
              // Logout button
              _buildIconButton(
                icon: Icons.logout_rounded,
                onPressed: () async {
                  await game.logout();
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
                tooltip: 'Đăng xuất',
              ),
              // Leaderboard button
              _buildIconButton(
                icon: Icons.emoji_events_rounded,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          LeaderboardScreen(currentPlayerId: game.playerId),
                    ),
                  );
                },
                tooltip: 'Bảng xếp hạng',
              ),
              // Restart button
              _buildIconButton(
                icon: Icons.refresh_rounded,
                onPressed: () {
                  _gameOverShown = false;
                  game.startNewGame();
                },
                tooltip: 'Chơi lại',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: AppTheme.buttonColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: AppTheme.textPrimary, size: 22),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBlockPicker(GameController game) {
    return SizedBox(
      height: 110,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: AppTheme.woodPanelDecoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(3, (index) {
            final block = index < game.availableBlocks.length
                ? game.availableBlocks[index]
                : null;
            final canPlace = block != null && game.canBlockBePlaced(block);
            return Expanded(
              child: Center(
                child: BlockWidget(
                  block: block,
                  index: index,
                  scaleFactor: 0.65,
                  canPlace: canPlace,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  void _showGameOverDialog(BuildContext context, GameController game) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) {
        return GameOverDialog(
          score: game.score,
          highScore: game.highScore,
          isNewHighScore: game.score >= game.highScore && game.score > 0,
          onRestart: () {
            Navigator.of(context).pop();
            _gameOverShown = false;
            game.startNewGame();
          },
        );
      },
    );
  }
}
