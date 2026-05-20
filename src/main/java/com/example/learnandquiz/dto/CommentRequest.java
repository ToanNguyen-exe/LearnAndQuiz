package com.example.learnandquiz.dto;

import lombok.Data;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CommentRequest {
    @NotNull(message = "materialId không thể để trống")
    private Long materialId;

    @NotBlank(message = "Nội dung bình luận không được để trống")
    @Size(min = 1, max = 2000, message = "Nội dung bình luận phải từ 1 đến 2000 ký tự")
    private String content;
}
