package com.blockgame.service;

import com.blockgame.dto.LoginRequest;
import com.blockgame.dto.RegisterRequest;
import com.blockgame.dto.PlayerStatsResponse;
import com.blockgame.entity.Player;
import com.blockgame.repository.GameSessionRepository;
import com.blockgame.repository.PlayerRepository;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;

@Service
public class PlayerService {

    private final PlayerRepository playerRepo;
    private final GameSessionRepository sessionRepo;

    public PlayerService(PlayerRepository playerRepo, GameSessionRepository sessionRepo) {
        this.playerRepo = playerRepo;
        this.sessionRepo = sessionRepo;
    }

    /**
     * Register a new player with nickname + password.
     */
    public Player register(RegisterRequest request) {
        if (playerRepo.existsByNickname(request.getNickname())) {
            throw new RuntimeException("Nickname đã tồn tại");
        }

        Player player = new Player();
        player.setNickname(request.getNickname());
        player.setPassword(request.getPassword());
        player.setHighScore(0);
        return playerRepo.save(player);
    }

    /**
     * Login with nickname + password.
     */
    public Player login(LoginRequest request) {
        Player player = playerRepo.findByNickname(request.getNickname())
                .orElseThrow(() -> new RuntimeException("Nickname không tồn tại"));

        if (!player.getPassword().equals(request.getPassword())) {
            throw new RuntimeException("Mật khẩu sai");
        }

        player.setLastPlayedAt(LocalDateTime.now());
        return playerRepo.save(player);
    }

    /**
     * Update high score if new score is higher.
     * Returns true if high score was updated.
     */
    public boolean updateHighScore(Long playerId, int newScore) {
        Player player = playerRepo.findById(playerId)
                .orElseThrow(() -> new RuntimeException("Player not found"));

        if (newScore > player.getHighScore()) {
            player.setHighScore(newScore);
            player.setLastPlayedAt(LocalDateTime.now());
            playerRepo.save(player);
            return true;
        }
        return false;
    }

    /**
     * Get player stats: total games, best score, avg score, rank.
     */
    public PlayerStatsResponse getPlayerStats(Long playerId) {
        Player player = playerRepo.findById(playerId)
                .orElseThrow(() -> new RuntimeException("Player not found"));

        PlayerStatsResponse stats = new PlayerStatsResponse();
        stats.setPlayerId(player.getId());
        stats.setNickname(player.getNickname());
        stats.setHighScore(player.getHighScore());
        stats.setTotalGames(sessionRepo.countByPlayerId(playerId));
        stats.setBestScore(sessionRepo.findBestScoreByPlayerId(playerId));
        stats.setAvgScore(sessionRepo.findAvgScoreByPlayerId(playerId));
        stats.setRank(sessionRepo.findPlayerRank(playerId));
        return stats;
    }
}
