package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.Material;
import java.io.InputStream;

public interface DocumentTextExtractorService {
    String extractText(InputStream inputStream, Material.Type type) throws Exception;
    String extractTextFromGoogleDocs(String fileId);
}
