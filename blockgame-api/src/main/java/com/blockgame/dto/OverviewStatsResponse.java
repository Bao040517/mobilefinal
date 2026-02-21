package com.blockgame.dto;

public class OverviewStatsResponse {
    private long totalPlayers;
    private long totalGames;

    public OverviewStatsResponse(long totalPlayers, long totalGames) {
        this.totalPlayers = totalPlayers;
        this.totalGames = totalGames;
    }

    public long getTotalPlayers() {
        return totalPlayers;
    }

    public long getTotalGames() {
        return totalGames;
    }
}
