package com.blockgame.repository;

import com.blockgame.entity.GameSession;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface GameSessionRepository extends JpaRepository<GameSession, Long> {

    List<GameSession> findByPlayerIdOrderByPlayedAtDesc(Long playerId);

    @Query("SELECT gs FROM GameSession gs WHERE gs.player.id = :playerId ORDER BY gs.score DESC")
    List<GameSession> findTopScoresByPlayer(@Param("playerId") Long playerId);

    @Query(value = "SELECT p.id AS player_id, p.nickname, MAX(gs.score) AS best_score, " +
            "COUNT(gs.id) AS total_games " +
            "FROM players p JOIN game_sessions gs ON p.id = gs.player_id " +
            "GROUP BY p.id, p.nickname " +
            "ORDER BY best_score DESC LIMIT :limit", nativeQuery = true)
    List<Object[]> findLeaderboard(@Param("limit") int limit);

    @Query(value = "SELECT COUNT(*) + 1 FROM (" +
            "SELECT p2.id, MAX(gs2.score) AS best " +
            "FROM players p2 JOIN game_sessions gs2 ON p2.id = gs2.player_id " +
            "GROUP BY p2.id " +
            "HAVING MAX(gs2.score) > (SELECT COALESCE(MAX(gs3.score), 0) FROM game_sessions gs3 WHERE gs3.player_id = :playerId)"
            +
            ") AS ranked", nativeQuery = true)
    Long findPlayerRank(@Param("playerId") Long playerId);

    @Query("SELECT COUNT(gs) FROM GameSession gs WHERE gs.player.id = :playerId")
    Long countByPlayerId(@Param("playerId") Long playerId);

    @Query("SELECT COALESCE(MAX(gs.score), 0) FROM GameSession gs WHERE gs.player.id = :playerId")
    Integer findBestScoreByPlayerId(@Param("playerId") Long playerId);

    @Query("SELECT COALESCE(AVG(gs.score), 0) FROM GameSession gs WHERE gs.player.id = :playerId")
    Double findAvgScoreByPlayerId(@Param("playerId") Long playerId);
}
