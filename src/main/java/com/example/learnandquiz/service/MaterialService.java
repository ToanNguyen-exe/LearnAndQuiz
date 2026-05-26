package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.Material;

import java.util.List;

public interface MaterialService {
    List<Material> findAll();
    List<Material> findByCategoryId(Long categoryId);
    List<Material> findVisibleByCategoryId(Long categoryId, Long userId);
    List<Material> search(String keyword);
    List<Material> searchVisible(String keyword, Long userId);
    List<Material> searchInCategory(Long categoryId, String keyword);
    List<Material> searchVisibleInCategory(Long categoryId, String keyword, Long userId);
    Material findById(Long id);
    Material findVisibleById(Long id, Long userId);
    boolean isLockedForUser(Long materialId, Long userId);
    void lockForUser(Long materialId, Long userId);
    void unlockForUser(Long materialId, Long userId);
    java.util.Set<Long> getLockedMaterialIds(Long userId);
    Material create(Material material);
    Material update(Long id, Material updated);
    void delete(Long id);
    void updateSortOrder(Long materialId, Integer sortOrder);
    void extractAndSaveContent(Long materialId);
}