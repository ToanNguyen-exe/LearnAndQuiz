package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.UserMaterialProgress;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserMaterialProgressRepository extends JpaRepository<UserMaterialProgress, Long> {
    Optional<UserMaterialProgress> findByUserIdAndActivityTypeAndActivityId(Long userId, String activityType, Long activityId);
    List<UserMaterialProgress> findByUserIdAndIsCompletedTrue(Long userId);
}