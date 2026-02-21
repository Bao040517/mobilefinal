import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

/// Leaderboard screen showing top players and rankings.
class LeaderboardScreen extends StatefulWidget {
  final int? currentPlayerId;
  const LeaderboardScreen({super.key, this.currentPlayerId});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> _leaderboard = [];
  Map<String, dynamic>? _overview;
  Map<String, dynamic>? _playerStats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final results = await Future.wait([
      ApiService.getLeaderboard(limit: 50),
      ApiService.getOverviewStats(),
      if (widget.currentPlayerId != null)
        ApiService.getPlayerStats(widget.currentPlayerId!),
    ]);

    setState(() {
      _leaderboard = results[0] as List<Map<String, dynamic>>;
      _overview = results[1] as Map<String, dynamic>?;
      if (results.length > 2) {
        _playerStats = results[2] as Map<String, dynamic>?;
      }
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppTheme.textPrimary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        '🏆 BẢNG XẾP HẠNG',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.textAccent,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Overview stats
              if (_overview != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: AppTheme.woodPanelDecoration,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(
                          'Người chơi',
                          '${_overview!['totalPlayers'] ?? 0}',
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          color: AppTheme.dividerColor,
                        ),
                        _buildStatItem(
                          'Tổng lượt',
                          '${_overview!['totalGames'] ?? 0}',
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 8),

              // Your stats
              if (_playerStats != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5D4037), Color(0xFF4E342E)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.textAccent, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(
                          'Hạng',
                          '#${_playerStats!['rank'] ?? '-'}',
                        ),
                        _buildStatItem(
                          'Kỷ lục',
                          '${_playerStats!['bestScore'] ?? 0}',
                        ),
                        _buildStatItem(
                          'Trung bình',
                          '${(_playerStats!['avgScore'] as num?)?.toStringAsFixed(0) ?? 0}',
                        ),
                        _buildStatItem(
                          'Lượt chơi',
                          '${_playerStats!['totalGames'] ?? 0}',
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // Leaderboard list
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.textAccent,
                        ),
                      )
                    : _leaderboard.isEmpty
                    ? const Center(
                        child: Text(
                          'Chưa có dữ liệu',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _leaderboard.length,
                          itemBuilder: (context, index) {
                            return _buildLeaderboardRow(
                              _leaderboard[index],
                              index,
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildLeaderboardRow(Map<String, dynamic> entry, int index) {
    final rank = entry['rank'] ?? (index + 1);
    final isCurrentPlayer =
        widget.currentPlayerId != null &&
        entry['playerId'] == widget.currentPlayerId;

    // Medal icons for top 3
    String rankDisplay;
    Color rankColor;
    if (rank == 1) {
      rankDisplay = '🥇';
      rankColor = const Color(0xFFFFD700);
    } else if (rank == 2) {
      rankDisplay = '🥈';
      rankColor = const Color(0xFFC0C0C0);
    } else if (rank == 3) {
      rankDisplay = '🥉';
      rankColor = const Color(0xFFCD7F32);
    } else {
      rankDisplay = '#$rank';
      rankColor = AppTheme.textSecondary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentPlayer
            ? AppTheme.textAccent.withValues(alpha: 0.15)
            : AppTheme.backgroundMedium,
        borderRadius: BorderRadius.circular(10),
        border: isCurrentPlayer
            ? Border.all(color: AppTheme.textAccent, width: 1)
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: rank <= 3
                ? Text(
                    rankDisplay,
                    style: const TextStyle(fontSize: 22),
                    textAlign: TextAlign.center,
                  )
                : Text(
                    rankDisplay,
                    style: TextStyle(
                      color: rankColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['nickname'] ?? 'Unknown',
                  style: TextStyle(
                    color: isCurrentPlayer
                        ? AppTheme.textAccent
                        : AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${entry['totalGames'] ?? 0} lượt chơi',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${entry['bestScore'] ?? 0}',
            style: const TextStyle(
              color: AppTheme.textAccent,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
