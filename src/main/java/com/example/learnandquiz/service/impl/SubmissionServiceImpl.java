package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.Submission;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.repository.SubmissionRepository;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.SubmissionService;
import com.example.learnandquiz.service.UserService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class SubmissionServiceImpl implements SubmissionService {

    private final SubmissionRepository submissionRepository;
    private final MaterialService materialService;
    private final UserService userService;

    public SubmissionServiceImpl(SubmissionRepository submissionRepository,
                                 MaterialService materialService,
                                 UserService userService) {
        this.submissionRepository = submissionRepository;
        this.materialService = materialService;
        this.userService = userService;
    }

    @Override
    @Transactional
    public Submission submit(Long materialId, Long userId, String submissionUrl) {
        Material material = materialService.findById(materialId);
        User user = userService.findById(userId);
        Submission submission = submissionRepository.findByUserIdAndMaterialId(userId, materialId)
                .orElseGet(() -> Submission.builder()
                        .material(material)
                        .user(user)
                        .build());
        submission.setSubmissionUrl(submissionUrl.trim());
        submission.setSubmittedAt(LocalDateTime.now());
        return submissionRepository.save(submission);
    }

    @Override
    public Optional<Submission> findByUserAndMaterial(Long userId, Long materialId) {
        return submissionRepository.findByUserIdAndMaterialId(userId, materialId);
    }

    @Override
    public List<Submission> findByMaterial(Long materialId) {
        return submissionRepository.findByMaterialId(materialId);
    }

    @Override
    public List<Submission> findAll() {
        return submissionRepository.findAllByOrderBySubmittedAtDesc();
    }

    @Override
    @Transactional
    public Submission evaluate(Long submissionId, String feedback) {
        Submission submission = submissionRepository.findById(submissionId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài nộp"));
        submission.setFeedback(feedback == null ? null : feedback.trim());
        submission.setGradedAt(LocalDateTime.now());
        return submissionRepository.save(submission);
    }
}
