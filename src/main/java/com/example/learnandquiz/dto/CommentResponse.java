package com.example.learnandquiz.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class CommentResponse {
    private Long id;
    private String content;
    private LocalDateTime createdAt;
    private String formattedCreatedAt;
    private Long materialId;
    private Long userId;
    private String username;
}
