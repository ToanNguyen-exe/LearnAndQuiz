package com.example.learnandquiz.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DriveFileResponse {
    private String fileId;
    private String fileName;
    private String fileUrl;
    private String previewUrl;
    private Long fileSize;
}
