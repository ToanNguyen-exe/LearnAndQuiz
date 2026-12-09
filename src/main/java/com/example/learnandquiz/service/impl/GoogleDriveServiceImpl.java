package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.dto.DriveFileResponse;
import com.example.learnandquiz.service.DocumentTextExtractorService;
import com.example.learnandquiz.service.GoogleDriveService;
import com.google.api.client.auth.oauth2.Credential;
import com.google.api.client.extensions.java6.auth.oauth2.AuthorizationCodeInstalledApp;
import com.google.api.client.extensions.jetty.auth.oauth2.LocalServerReceiver;
import com.google.api.client.googleapis.auth.oauth2.GoogleAuthorizationCodeFlow;
import com.google.api.client.googleapis.auth.oauth2.GoogleClientSecrets;
import com.google.api.client.googleapis.json.GoogleJsonResponseException;
import com.google.api.client.googleapis.javanet.GoogleNetHttpTransport;
import com.google.api.client.http.AbstractInputStreamContent;
import com.google.api.client.http.ByteArrayContent;
import com.google.api.client.http.javanet.NetHttpTransport;
import com.google.api.client.json.JsonFactory;
import com.google.api.client.json.gson.GsonFactory;
import com.google.api.client.util.store.FileDataStoreFactory;
import com.google.api.services.drive.Drive;
import com.google.api.services.drive.DriveScopes;
import com.google.api.services.drive.model.File;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.security.GeneralSecurityException;
import java.util.Collections;
import java.util.List;

@Service
public class GoogleDriveServiceImpl implements GoogleDriveService {

    private static final String APPLICATION_NAME = "LearnAndQuiz";
    private static final JsonFactory JSON_FACTORY = GsonFactory.getDefaultInstance();
    private static final List<String> SCOPES = Collections.singletonList(DriveScopes.DRIVE_FILE);
    private static final String CREDENTIALS_FILE_PATH = "/credentials.json";

    @Value("${google.drive.tokens-directory:tokens}")
    private String tokensDirectoryPath;

    @Value("${google.drive.folder-id:}")
    private String folderId;

    @Autowired(required = false)
    private DocumentTextExtractorService textExtractorService;

    @Override
    public DriveFileResponse uploadFile(MultipartFile multipartFile) throws Exception {
        try {
            Drive drive = buildDriveService();

            File fileMetadata = new File();
            fileMetadata.setName(multipartFile.getOriginalFilename());
            if (folderId != null && !folderId.isBlank()) {
                fileMetadata.setParents(Collections.singletonList(folderId));
            }

            AbstractInputStreamContent mediaContent = new ByteArrayContent(
                    multipartFile.getContentType(),
                    multipartFile.getBytes()
            );

            File uploadedFile = drive.files().create(fileMetadata, mediaContent)
                    .setFields("id,name,size,webViewLink,webContentLink,mimeType")
                    .execute();

            try {
                drive.permissions().create(uploadedFile.getId(), new com.google.api.services.drive.model.Permission()
                                .setType("anyone")
                                .setRole("reader"))
                        .execute();
            } catch (GoogleJsonResponseException e) {
                if (e.getStatusCode() != 403) {
                    throw e;
                }
            }

            String fileUrl = "https://drive.google.com/uc?export=download&id=" + uploadedFile.getId();
            String previewUrl;
            if (uploadedFile.getMimeType() != null && (uploadedFile.getMimeType().contains("word") ||
                uploadedFile.getMimeType().contains("officedocument") ||
                uploadedFile.getMimeType().contains("excel") ||
                uploadedFile.getMimeType().contains("powerpoint"))) {
                previewUrl = "https://docs.google.com/gview?url=" + java.net.URLEncoder.encode(fileUrl, java.nio.charset.StandardCharsets.UTF_8) + "&embedded=true";
            } else {
                previewUrl = "https://drive.google.com/file/d/" + uploadedFile.getId() + "/preview";
            }

            return DriveFileResponse.builder()
                    .fileId(uploadedFile.getId())
                    .fileName(uploadedFile.getName())
                    .fileUrl(fileUrl)
                    .previewUrl(previewUrl)
                    .fileSize(uploadedFile.getSize())
                    .build();
        } catch (GoogleJsonResponseException e) {
            throw new IllegalStateException("Google Drive API lỗi " + e.getStatusCode() + ": " + e.getDetails().getMessage(), e);
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("Không thể upload file lên Google Drive: " + e.getMessage(), e);
        }
    }

    private Drive buildDriveService() throws GeneralSecurityException, IOException {
        NetHttpTransport httpTransport = GoogleNetHttpTransport.newTrustedTransport();
        return new Drive.Builder(httpTransport, JSON_FACTORY, getCredentials(httpTransport))
                .setApplicationName(APPLICATION_NAME)
                .build();
    }

    private Credential getCredentials(NetHttpTransport httpTransport) throws IOException {
        InputStream inputStream = GoogleDriveServiceImpl.class.getResourceAsStream(CREDENTIALS_FILE_PATH);
        if (inputStream == null) {
            throw new IllegalStateException("Không tìm thấy credentials.json trong resources");
        }

        GoogleClientSecrets clientSecrets = GoogleClientSecrets.load(JSON_FACTORY, new java.io.InputStreamReader(inputStream));
        GoogleAuthorizationCodeFlow flow = new GoogleAuthorizationCodeFlow.Builder(
                httpTransport,
                JSON_FACTORY,
                clientSecrets,
                SCOPES
        )
                .setDataStoreFactory(new FileDataStoreFactory(new java.io.File(tokensDirectoryPath)))
                .setAccessType("offline")
                .build();

        LocalServerReceiver receiver = new LocalServerReceiver.Builder()
                .setPort(8888)
                .build();

        return new AuthorizationCodeInstalledApp(flow, receiver).authorize("user");
    }

    @Override
    public String getFileContent(String fileId, String mimeType) {
        if (textExtractorService == null) {
            return "";
        }
        try (InputStream stream = getFileStream(fileId)) {
            com.example.learnandquiz.entity.Material.Type type = getMaterialTypeFromMimeType(mimeType);
            return type == null ? "" : textExtractorService.extractText(stream, type);
        } catch (Exception e) {
            throw new IllegalStateException("Không thể trích xuất nội dung file từ Google Drive: " + e.getMessage(), e);
        }
    }

    private InputStream getFileStream(String fileId) {
        try {
            Drive drive = buildDriveService();
            return drive.files().get(fileId).executeMediaAsInputStream();
        } catch (IOException | GeneralSecurityException e) {
            throw new IllegalStateException("Không thể tải file từ Google Drive: " + e.getMessage(), e);
        }
    }

    private com.example.learnandquiz.entity.Material.Type getMaterialTypeFromMimeType(String mimeType) {
        if (mimeType == null) {
            return null;
        }
        if (mimeType.contains("pdf")) {
            return com.example.learnandquiz.entity.Material.Type.pdf;
        }
        if (mimeType.contains("word") || mimeType.contains("officedocument")) {
            return com.example.learnandquiz.entity.Material.Type.office;
        }
        if (mimeType.contains("text")) {
            return com.example.learnandquiz.entity.Material.Type.text;
        }
        return null;
    }
}
