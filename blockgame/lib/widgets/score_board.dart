import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';

/// Displays current score and high score.
class ScoreBoard extends StatelessWidget {
  const ScoreBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, game, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: AppTheme.woodPanelDecoration,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Current Score
              _buildScoreColumn(
                'ĐIỂM',
                game.score,
                AppTheme.textAccent,
                fontSize: 32,
              ),
              // Divider
              Container(
                width: 2,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.dividerColor,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              // High Score
              _buildScoreColumn(
                'KỶ LỤC',
                game.highScore,
                AppTheme.textSecondary,
                fontSize: 24,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScoreColumn(
    String label,
    int value,
    Color valueColor, {
    double fontSize = 24,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: value),
          duration: const Duration(milliseconds: 500),
          builder: (context, animatedValue, child) {
            return Text(
              animatedValue.toString(),
              style: TextStyle(
                color: valueColor,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    offset: const Offset(1, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
