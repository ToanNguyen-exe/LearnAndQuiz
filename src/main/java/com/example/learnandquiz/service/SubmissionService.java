package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.Submission;

import java.util.List;
import java.util.Optional;

public interface SubmissionService {
    Submission submit(Long materialId, Long userId, String submissionUrl);
    Optional<Submission> findByUserAndMaterial(Long userId, Long materialId);
    List<Submission> findByMaterial(Long materialId);
    List<Submission> findAll();
    Submission evaluate(Long submissionId, String feedback);
}
