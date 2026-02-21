package com.blockgame.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public class ScoreSubmitRequest {
    @NotNull
    private Long playerId;

    @NotNull
    @Min(0)
    private Integer score;

    private Integer linesCleared;
    private Integer blocksPlaced;
    private Integer durationSeconds;

    public Long getPlayerId() {
        return playerId;
    }

    public void setPlayerId(Long playerId) {
        this.playerId = playerId;
    }

    public Integer getScore() {
        return score;
    }

    public void setScore(Integer score) {
        this.score = score;
    }

    public Integer getLinesCleared() {
        return linesCleared;
    }

    public void setLinesCleared(Integer linesCleared) {
        this.linesCleared = linesCleared;
    }

    public Integer getBlocksPlaced() {
        return blocksPlaced;
    }

    public void setBlocksPlaced(Integer blocksPlaced) {
        this.blocksPlaced = blocksPlaced;
    }

    public Integer getDurationSeconds() {
        return durationSeconds;
    }

    public void setDurationSeconds(Integer durationSeconds) {
        this.durationSeconds = durationSeconds;
    }
}
