package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.MaterialLock;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.repository.CommentRepository;
import com.example.learnandquiz.repository.MaterialLockRepository;
import com.example.learnandquiz.repository.MaterialRepository;
import com.example.learnandquiz.repository.QuizRepository;
import com.example.learnandquiz.repository.UserRepository;
import com.example.learnandquiz.service.GoogleDriveService;
import com.example.learnandquiz.service.MaterialService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional
public class MaterialServiceImpl implements MaterialService {

    private final MaterialRepository materialRepository;
    private final MaterialLockRepository materialLockRepository;
    private final QuizRepository quizRepository;
    private final CommentRepository commentRepository;
    private final UserRepository userRepository;
    private final com.example.learnandquiz.service.GoogleDriveService googleDriveService;
    private final com.example.learnandquiz.service.DocumentTextExtractorService textExtractorService;

    public MaterialServiceImpl(MaterialRepository materialRepository,
                               MaterialLockRepository materialLockRepository,
                               QuizRepository quizRepository,
                               CommentRepository commentRepository,
                               UserRepository userRepository,
                               com.example.learnandquiz.service.GoogleDriveService googleDriveService,
                               com.example.learnandquiz.service.DocumentTextExtractorService textExtractorService) {
        this.materialRepository = materialRepository;
        this.materialLockRepository = materialLockRepository;
        this.quizRepository = quizRepository;
        this.commentRepository = commentRepository;
        this.userRepository = userRepository;
        this.googleDriveService = googleDriveService;
        this.textExtractorService = textExtractorService;
    }

    @Override
    public List<Material> findByCategoryId(Long categoryId) {
        return materialRepository.findByCategoryIdOrderBySortOrderAscCreatedAtAsc(categoryId);
    }

    @Override
    public List<Material> findAll() {
        return materialRepository.findAllByOrderByCategoryIdAscSortOrderAscCreatedAtAsc();
    }

    @Override
    public List<Material> findVisibleByCategoryId(Long categoryId, Long userId) {
        return filterLocked(findByCategoryId(categoryId), userId);
    }

    @Override
    public List<Material> search(String keyword) {
        if (keyword == null || keyword.isBlank()) return findAll();
        return materialRepository.findByTitleContainingIgnoreCaseOrderByCreatedAtDesc(keyword.trim());
    }

    @Override
    public List<Material> searchVisible(String keyword, Long userId) {
        return filterLocked(search(keyword), userId);
    }

    @Override
    public List<Material> searchInCategory(Long categoryId, String keyword) {
        if (keyword == null || keyword.isBlank()) return findByCategoryId(categoryId);
        return materialRepository.findByCategoryIdAndTitleContainingIgnoreCase(categoryId, keyword.trim());
    }

    @Override
    public List<Material> searchVisibleInCategory(Long categoryId, String keyword, Long userId) {
        return filterLocked(searchInCategory(categoryId, keyword), userId);
    }

    @Override
    public Material findById(Long id) {
        return materialRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học với id: " + id));
    }

    @Override
    public Material findVisibleById(Long id, Long userId) {
        Material material = findById(id);
        if (isLockedForUser(id, userId)) {
            throw new IllegalArgumentException("Bạn không có quyền truy cập bài học này");
        }
        return material;
    }

    @Override
    public boolean isLockedForUser(Long materialId, Long userId) {
        return materialLockRepository.existsByUserIdAndMaterialId(userId, materialId);
    }

    @Override
    public void lockForUser(Long materialId, Long userId) {
        if (isLockedForUser(materialId, userId)) return;
        Material material = findById(materialId);
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy user"));
        materialLockRepository.save(MaterialLock.builder()
                .user(user)
                .material(material)
                .build());
    }

    @Override
    public void unlockForUser(Long materialId, Long userId) {
        materialLockRepository.deleteByUserIdAndMaterialId(userId, materialId);
    }

    @Override
    public Set<Long> getLockedMaterialIds(Long userId) {
        return materialLockRepository.findByUserId(userId).stream()
                .map(lock -> lock.getMaterial().getId())
                .collect(Collectors.toSet());
    }

    private List<Material> filterLocked(List<Material> materials, Long userId) {
        Set<Long> lockedIds = getLockedMaterialIds(userId);
        return materials.stream()
                .filter(material -> !lockedIds.contains(material.getId()))
                .collect(Collectors.toList());
    }

    @Override
    public Material create(Material material) {
        return materialRepository.save(material);
    }

    @Override
    public Material update(Long id, Material updated) {
        Material existing = findById(id);
        existing.setTitle(updated.getTitle());
        existing.setDescription(updated.getDescription());
        existing.setType(updated.getType());
        existing.setFileUrl(updated.getFileUrl());
        existing.setPreviewUrl(updated.getPreviewUrl());
        existing.setDriveFileId(updated.getDriveFileId());
        existing.setFileSize(updated.getFileSize());
        existing.setThumbnailUrl(updated.getThumbnailUrl());
        existing.setCodeSnippet(updated.getCodeSnippet());
        existing.setCategory(updated.getCategory());
        return materialRepository.save(existing);
    }

    @Override
    public void delete(Long id) {
        quizRepository.deleteByMaterialId(id);
        commentRepository.deleteByMaterialId(id);
        materialLockRepository.deleteByMaterialId(id);
        materialRepository.deleteById(id);
    }

    @Override
    public void updateSortOrder(Long materialId, Integer sortOrder) {
        Material material = findById(materialId);
        material.setSortOrder(sortOrder);
        materialRepository.save(material);
    }

    @Override
    public void extractAndSaveContent(Long materialId) {
        Material material = findById(materialId);
        if (material.getDriveFileId() != null && !material.getDriveFileId().isBlank()) {
            try {
                // Determine mimeType loosely or just call extract
                String content = googleDriveService.getFileContent(material.getDriveFileId(), getMimeTypeFromMaterial(material));
                if (content != null && !content.isBlank()) {
                    material.setContent(content);
                    materialRepository.save(material);
                }
            } catch (Exception e) {
                // Ignore errors during background extraction
            }
        }
    }

    private String getMimeTypeFromMaterial(Material material) {
        if (material.getType() == Material.Type.pdf) return "application/pdf";
        if (material.getType() == Material.Type.office) return "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
        if (material.getType() == Material.Type.text) return "text/plain";
        return null;
    }
}