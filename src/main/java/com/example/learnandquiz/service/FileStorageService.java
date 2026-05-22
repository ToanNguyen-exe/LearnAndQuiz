package com.example.learnandquiz.service;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Service
public class FileStorageService {

    private static final String UPLOAD_DIR = "./uploads";
    private static final long MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
    private static final String[] ALLOWED_TYPES = {"image/jpeg", "image/png", "image/gif", "image/webp"};

    public String saveAvatar(MultipartFile file) throws IOException {
        return saveFile(file, "avatars");
    }

    public String saveBackground(MultipartFile file) throws IOException {
        return saveFile(file, "backgrounds");
    }

    private String saveFile(MultipartFile file, String folder) throws IOException {
        if (file.isEmpty()) {
            throw new IllegalArgumentException("File không được để trống");
        }

        if (file.getSize() > MAX_FILE_SIZE) {
            throw new IllegalArgumentException("File quá lớn. Tối đa 5MB");
        }

        String contentType = file.getContentType();
        if (!isAllowedType(contentType)) {
            throw new IllegalArgumentException("Chỉ hỗ trợ ảnh (JPEG, PNG, GIF, WebP)");
        }

        String fileName = UUID.randomUUID() + getFileExtension(file.getOriginalFilename());
        Path uploadPath = Paths.get(UPLOAD_DIR, folder);

        Files.createDirectories(uploadPath);

        Path filePath = uploadPath.resolve(fileName);
        Files.write(filePath, file.getBytes());

        return "/uploads/" + folder + "/" + fileName;
    }

    private boolean isAllowedType(String contentType) {
        if (contentType == null) return false;
        for (String type : ALLOWED_TYPES) {
            if (contentType.equals(type)) return true;
        }
        return false;
    }

    private String getFileExtension(String filename) {
        if (filename == null || !filename.contains(".")) {
            return ".jpg";
        }
        return filename.substring(filename.lastIndexOf("."));
    }
}
