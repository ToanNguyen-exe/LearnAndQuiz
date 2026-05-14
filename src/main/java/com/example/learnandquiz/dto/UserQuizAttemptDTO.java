package com.example.learnandquiz.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserQuizAttemptDTO {
    private Long quizId;
    private String quizTitle;
    private long attemptCount;
    private double avgScore;
    private BigDecimal maxScore;
    private BigDecimal minScore;
}
