package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.service.DocumentTextExtractorService;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.poi.xwpf.extractor.XWPFWordExtractor;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.springframework.stereotype.Service;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.stream.Collectors;

@Service
public class DocumentTextExtractorServiceImpl implements DocumentTextExtractorService {

    @Override
    public String extractText(InputStream inputStream, Material.Type type) throws Exception {
        if (type == null) return "";
        return switch (type) {
            case pdf -> extractPdfText(inputStream);
            case office -> extractDocxText(inputStream);
            case text -> extractPlainText(inputStream);
            default -> "";
        };
    }

    @Override
    public String extractTextFromGoogleDocs(String fileId) {
        return "";
    }

    private String extractPdfText(InputStream inputStream) throws Exception {
        try (PDDocument document = PDDocument.load(inputStream)) {
            PDFTextStripper stripper = new PDFTextStripper();
            return normalizeText(stripper.getText(document));
        }
    }

    private String extractDocxText(InputStream inputStream) throws Exception {
        try (XWPFDocument document = new XWPFDocument(inputStream);
             XWPFWordExtractor extractor = new XWPFWordExtractor(document)) {
            return normalizeText(extractor.getText());
        }
    }

    private String extractPlainText(InputStream inputStream) {
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(inputStream, StandardCharsets.UTF_8))) {
            return normalizeText(reader.lines().collect(Collectors.joining("\n")));
        } catch (Exception e) {
            return "";
        }
    }

    private String normalizeText(String text) {
        if (text == null) return "";
        return text.replace("\r\n", "\n")
                .replace("\r", "\n")
                .replaceAll("[ \t]+", " ")
                .replaceAll("\n{3,}", "\n\n")
                .trim();
    }
}
