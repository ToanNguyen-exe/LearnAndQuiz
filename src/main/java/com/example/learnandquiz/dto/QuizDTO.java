package com.example.learnandquiz.dto;

import jakarta.validation.constraints.*;
import lombok.*;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class QuizDTO {

    private Long id;

    @NotBlank(message = "Tiêu đề không được để trống")
    @Size(max = 200)
    private String title;

    private String description;

    @NotNull
    private Long categoryId;

    @Min(value = 1, message = "Thời gian tối thiểu 1 phút")
    private Integer timeLimit;

    private String difficulty;
    private String status;
}
