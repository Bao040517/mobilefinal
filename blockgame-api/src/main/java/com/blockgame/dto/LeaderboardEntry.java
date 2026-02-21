package com.blockgame.dto;

public class LeaderboardEntry {
    private Long playerId;
    private String nickname;
    private Integer bestScore;
    private Long totalGames;
    private int rank;

    public LeaderboardEntry(Long playerId, String nickname, Integer bestScore, Long totalGames, int rank) {
        this.playerId = playerId;
        this.nickname = nickname;
        this.bestScore = bestScore;
        this.totalGames = totalGames;
        this.rank = rank;
    }

    public Long getPlayerId() {
        return playerId;
    }

    public String getNickname() {
        return nickname;
    }

    public Integer getBestScore() {
        return bestScore;
    }

    public Long getTotalGames() {
        return totalGames;
    }

    public int getRank() {
        return rank;
    }
}
