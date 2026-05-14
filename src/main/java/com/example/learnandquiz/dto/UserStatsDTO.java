package com.example.learnandquiz.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserStatsDTO {
    private Long userId;
    private String username;
    private String fullName;
    private long attemptCount;
    private double avgScore;
    private BigDecimal maxScore;
    private BigDecimal minScore;
    private List<UserQuizAttemptDTO> quizAttempts;

    public UserStatsDTO(Long userId, String username, String fullName, long attemptCount,
                        double avgScore, BigDecimal maxScore, BigDecimal minScore) {
        this.userId = userId;
        this.username = username;
        this.fullName = fullName;
        this.attemptCount = attemptCount;
        this.avgScore = avgScore;
        this.maxScore = maxScore;
        this.minScore = minScore;
    }
}
