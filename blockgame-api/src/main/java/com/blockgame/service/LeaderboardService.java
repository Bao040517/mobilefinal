package com.blockgame.service;

import com.blockgame.dto.LeaderboardEntry;
import com.blockgame.dto.OverviewStatsResponse;
import com.blockgame.dto.ScoreSubmitRequest;
import com.blockgame.entity.GameSession;
import com.blockgame.entity.Player;
import com.blockgame.repository.GameSessionRepository;
import com.blockgame.repository.PlayerRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class LeaderboardService {

    private final GameSessionRepository sessionRepo;
    private final PlayerRepository playerRepo;
    private final PlayerService playerService;

    public LeaderboardService(GameSessionRepository sessionRepo,
            PlayerRepository playerRepo,
            PlayerService playerService) {
        this.sessionRepo = sessionRepo;
        this.playerRepo = playerRepo;
        this.playerService = playerService;
    }

    /**
     * Submit a new score after game over.
     * Also updates player's high score if this is a new record.
     */
    public GameSession submitScore(ScoreSubmitRequest request) {
        Player player = playerRepo.findById(request.getPlayerId())
                .orElseThrow(() -> new RuntimeException("Player not found"));

        player.setLastPlayedAt(LocalDateTime.now());
        playerRepo.save(player);

        // Update high score on player record
        playerService.updateHighScore(request.getPlayerId(), request.getScore());

        GameSession session = new GameSession();
        session.setPlayer(player);
        session.setScore(request.getScore());
        session.setLinesCleared(request.getLinesCleared());
        session.setBlocksPlaced(request.getBlocksPlaced());
        session.setDurationSeconds(request.getDurationSeconds());
        return sessionRepo.save(session);
    }

    /**
     * Get top N leaderboard entries (by player high score).
     */
    public List<LeaderboardEntry> getLeaderboard(int limit) {
        List<Object[]> rows = sessionRepo.findLeaderboard(limit);
        List<LeaderboardEntry> entries = new ArrayList<>();

        int rank = 1;
        for (Object[] row : rows) {
            Long playerId = ((Number) row[0]).longValue();
            String nickname = (String) row[1];
            Integer bestScore = ((Number) row[2]).intValue();
            Long totalGames = ((Number) row[3]).longValue();
            entries.add(new LeaderboardEntry(playerId, nickname, bestScore, totalGames, rank++));
        }
        return entries;
    }

    /**
     * Get rank of a specific player.
     */
    public Long getPlayerRank(Long playerId) {
        return sessionRepo.findPlayerRank(playerId);
    }

    /**
     * Get overview stats: total players, total games.
     */
    public OverviewStatsResponse getOverviewStats() {
        long totalPlayers = playerRepo.count();
        long totalGames = sessionRepo.count();
        return new OverviewStatsResponse(totalPlayers, totalGames);
    }
}
