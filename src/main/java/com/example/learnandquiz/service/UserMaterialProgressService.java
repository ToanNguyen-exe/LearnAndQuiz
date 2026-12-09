package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.entity.UserMaterialProgress;
import com.example.learnandquiz.repository.UserMaterialProgressRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserMaterialProgressService {

    private final UserMaterialProgressRepository userMaterialProgressRepository;

    public UserMaterialProgressService(UserMaterialProgressRepository userMaterialProgressRepository) {
        this.userMaterialProgressRepository = userMaterialProgressRepository;
    }

    @Transactional
    public boolean updateProgress(Long userId, String activityType, Long activityId, boolean completed) {
        UserMaterialProgress progress = userMaterialProgressRepository.findByUserIdAndActivityTypeAndActivityId(userId, activityType, activityId)
                .orElseGet(() -> {
                    User user = new User();
                    user.setId(userId);
                    return UserMaterialProgress.builder()
                            .user(user)
                            .activityType(activityType)
                            .activityId(activityId)
                            .isCompleted(false)
                            .build();
                });
        progress.setIsCompleted(completed);
        return userMaterialProgressRepository.save(progress).getIsCompleted();
    }

    public boolean isCompleted(Long userId, String activityType, Long activityId) {
        return userMaterialProgressRepository.findByUserIdAndActivityTypeAndActivityId(userId, activityType, activityId)
                .map(UserMaterialProgress::getIsCompleted)
                .orElse(false);
    }
}