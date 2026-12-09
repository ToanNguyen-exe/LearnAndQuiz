package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Material;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MaterialRepository extends JpaRepository<Material, Long> {
    List<Material> findByCategoryIdOrderBySortOrderAscCreatedAtAsc(Long categoryId);
    List<Material> findAllByOrderByCategoryIdAscSortOrderAscCreatedAtAsc();
    List<Material> findByTitleContainingIgnoreCaseOrderByCreatedAtDesc(String keyword);
    List<Material> findByCategoryIdAndTitleContainingIgnoreCase(Long categoryId, String keyword);
}