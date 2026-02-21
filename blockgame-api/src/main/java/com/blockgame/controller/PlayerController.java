package com.blockgame.controller;

import com.blockgame.dto.LoginRequest;
import com.blockgame.dto.PlayerStatsResponse;
import com.blockgame.dto.RegisterRequest;
import com.blockgame.entity.Player;
import com.blockgame.service.PlayerService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/players")
public class PlayerController {

    private final PlayerService playerService;

    public PlayerController(PlayerService playerService) {
        this.playerService = playerService;
    }

    /**
     * POST /api/players/register — Đăng ký tài khoản mới.
     */
    @PostMapping("/register")
    public ResponseEntity<?> register(@Valid @RequestBody RegisterRequest request) {
        try {
            Player player = playerService.register(request);
            return ResponseEntity.ok(Map.of(
                    "id", player.getId(),
                    "nickname", player.getNickname(),
                    "highScore", player.getHighScore()));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    /**
     * POST /api/players/login — Đăng nhập.
     */
    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequest request) {
        try {
            Player player = playerService.login(request);
            return ResponseEntity.ok(Map.of(
                    "id", player.getId(),
                    "nickname", player.getNickname(),
                    "highScore", player.getHighScore()));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    /**
     * GET /api/players/{playerId}/stats — Thống kê cá nhân.
     */
    @GetMapping("/{playerId}/stats")
    public ResponseEntity<PlayerStatsResponse> getStats(@PathVariable Long playerId) {
        return ResponseEntity.ok(playerService.getPlayerStats(playerId));
    }
}
