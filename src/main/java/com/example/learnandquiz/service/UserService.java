package com.example.learnandquiz.service;

import com.example.learnandquiz.dto.UserDTO;
import com.example.learnandquiz.entity.User;
import org.springframework.security.core.userdetails.UserDetailsService;

import java.util.List;

public interface UserService extends UserDetailsService {
    User register(UserDTO dto);
    User findByUsername(String username);
    User findById(Long userId);
    List<User> findAll();
    void toggleActive(Long userId);
    void deleteUser(Long userId);
    boolean existsByUsername(String username);
    boolean existsByEmail(String email);
    String createPasswordResetToken(String email);
    User validatePasswordResetToken(String token);
    void resetPassword(String token, String newPassword);
    User updateProfile(Long userId, String fullName, String email, String currentPassword);
    User updateAvatar(Long userId, String avatarUrl);
    User updateBackground(Long userId, String backgroundUrl);
    void changePassword(Long userId, String currentPassword, String newPassword);
}
