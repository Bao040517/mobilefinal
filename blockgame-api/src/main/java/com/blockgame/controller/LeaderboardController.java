package com.blockgame.controller;

import com.blockgame.dto.LeaderboardEntry;
import com.blockgame.dto.OverviewStatsResponse;
import com.blockgame.dto.ScoreSubmitRequest;
import com.blockgame.entity.GameSession;
import com.blockgame.service.LeaderboardService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class LeaderboardController {

    private final LeaderboardService leaderboardService;

    public LeaderboardController(LeaderboardService leaderboardService) {
        this.leaderboardService = leaderboardService;
    }

    /**
     * POST /api/scores/submit - Nộp điểm sau game over.
     */
    @PostMapping("/scores/submit")
    public ResponseEntity<Map<String, Object>> submitScore(@Valid @RequestBody ScoreSubmitRequest request) {
        GameSession session = leaderboardService.submitScore(request);
        return ResponseEntity.ok(Map.of(
                "sessionId", session.getId(),
                "score", session.getScore(),
                "message", "Score submitted successfully"));
    }

    /**
     * GET /api/leaderboard/top?limit=50 - Top N người chơi.
     */
    @GetMapping("/leaderboard/top")
    public ResponseEntity<List<LeaderboardEntry>> getLeaderboard(
            @RequestParam(defaultValue = "50") int limit) {
        return ResponseEntity.ok(leaderboardService.getLeaderboard(limit));
    }

    /**
     * GET /api/leaderboard/rank/{playerId} - Xếp hạng.
     */
    @GetMapping("/leaderboard/rank/{playerId}")
    public ResponseEntity<Map<String, Object>> getPlayerRank(@PathVariable Long playerId) {
        Long rank = leaderboardService.getPlayerRank(playerId);
        return ResponseEntity.ok(Map.of("playerId", playerId, "rank", rank));
    }

    /**
     * GET /api/stats/overview - Tổng quan.
     */
    @GetMapping("/stats/overview")
    public ResponseEntity<OverviewStatsResponse> getOverview() {
        return ResponseEntity.ok(leaderboardService.getOverviewStats());
    }
}
