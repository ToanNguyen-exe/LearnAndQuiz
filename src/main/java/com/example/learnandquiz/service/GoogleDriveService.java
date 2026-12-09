package com.example.learnandquiz.service;

import com.example.learnandquiz.dto.DriveFileResponse;
import org.springframework.web.multipart.MultipartFile;

public interface GoogleDriveService {
    DriveFileResponse uploadFile(MultipartFile file) throws Exception;
    String getFileContent(String fileId, String mimeType);
}
