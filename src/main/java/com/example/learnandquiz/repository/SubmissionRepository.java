package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Submission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface SubmissionRepository extends JpaRepository<Submission, Long> {
    Optional<Submission> findByUserIdAndMaterialId(Long userId, Long materialId);
    List<Submission> findByMaterialId(Long materialId);
    List<Submission> findAllByOrderBySubmittedAtDesc();
}
