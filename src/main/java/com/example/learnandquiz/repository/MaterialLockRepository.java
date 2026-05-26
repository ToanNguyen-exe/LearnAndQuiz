package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.MaterialLock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MaterialLockRepository extends JpaRepository<MaterialLock, Long> {
    boolean existsByUserIdAndMaterialId(Long userId, Long materialId);
    void deleteByUserIdAndMaterialId(Long userId, Long materialId);
    List<MaterialLock> findByUserId(Long userId);
    void deleteByMaterialId(Long materialId);
}
