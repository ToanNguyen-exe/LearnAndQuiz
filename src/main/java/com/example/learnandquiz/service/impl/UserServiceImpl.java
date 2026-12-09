package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.dto.UserDTO;
import com.example.learnandquiz.entity.User;          // ← THÊM DÒNG NÀY
import com.example.learnandquiz.repository.UserRepository;
import com.example.learnandquiz.service.UserService;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.List;
import java.util.UUID;
@Service
@Transactional
public class UserServiceImpl implements UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public UserServiceImpl(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        System.out.println("=== ĐANG TÌM USER: " + username + " ===");

        com.example.learnandquiz.entity.User user = userRepository.findByUsernameOrEmail(username, username)
                .orElseThrow(() -> {
                    System.out.println("=== KHÔNG TÌM THẤY USER: " + username + " ===");
                    return new UsernameNotFoundException("Không tìm thấy: " + username);
                });

        System.out.println("=== TÌM THẤY USER: " + user.getUsername() + " ===");
        System.out.println("=== IS_ACTIVE: " + user.getIsActive() + " ===");
        System.out.println("=== ROLE: " + user.getRole() + " ===");
        System.out.println("=== PASSWORD_HASH: " + user.getPasswordHash() + " ===");

        if (!user.getIsActive()) {
            throw new UsernameNotFoundException("Tài khoản đã bị vô hiệu hóa");
        }

        String roleName = "ROLE_" + user.getRole().name().toUpperCase();
        System.out.println("=== ROLE_NAME: " + roleName + " ===");

        return new org.springframework.security.core.userdetails.User(
                user.getUsername(),
                user.getPasswordHash(),
                Collections.singletonList(new SimpleGrantedAuthority(roleName))
        );
    }

    @Override
    public com.example.learnandquiz.entity.User register(UserDTO dto) {
        if (existsByUsername(dto.getUsername())) {
            throw new IllegalArgumentException("Tên đăng nhập đã tồn tại");
        }
        if (existsByEmail(dto.getEmail())) {
            throw new IllegalArgumentException("Email đã được sử dụng");
        }

        User user = User.builder()
                .username(dto.getUsername())
                .passwordHash(passwordEncoder.encode(dto.getPassword()))
                .email(dto.getEmail())
                .fullName(dto.getFullName())
                .role(User.Role.user)
                .isActive(true)
                .build();

        return userRepository.save(user);
    }

    @Override
    public com.example.learnandquiz.entity.User findByUsername(String username) {
        return userRepository.findByUsername(username)
                .orElseThrow(() -> new UsernameNotFoundException("Không tìm thấy: " + username));
    }

    @Override
    public User findById(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new UsernameNotFoundException("Không tìm thấy user: " + userId));
    }

    @Override
    public List<com.example.learnandquiz.entity.User> findAll() {
        return userRepository.findAll();
    }

    @Override
    public void toggleActive(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy user"));
        user.setIsActive(!user.getIsActive());
        userRepository.save(user);
    }

    @Override
    public void deleteUser(Long userId) {
        userRepository.deleteById(userId);
    }

    @Override
    public boolean existsByUsername(String username) {
        return userRepository.existsByUsername(username);
    }

    @Override
    public boolean existsByEmail(String email) {
        return userRepository.existsByEmail(email);
    }

    @Override
    public String createPasswordResetToken(String email) {
        return userRepository.findByEmail(email)
                .map(user -> {
                    String token = UUID.randomUUID().toString();
                    user.setResetToken(token);
                    user.setResetTokenExpiry(LocalDateTime.now().plusMinutes(30));
                    userRepository.save(user);
                    return "/auth/reset-password?token=" + token;
                })
                .orElse(null);
    }

    @Override
    public User validatePasswordResetToken(String token) {
        User user = userRepository.findByResetToken(token)
                .orElseThrow(() -> new IllegalArgumentException("Liên kết đặt lại mật khẩu không hợp lệ."));
        if (user.getResetTokenExpiry() == null || user.getResetTokenExpiry().isBefore(LocalDateTime.now())) {
            throw new IllegalArgumentException("Liên kết đặt lại mật khẩu đã hết hạn.");
        }
        return user;
    }

    @Override
    public void resetPassword(String token, String newPassword) {
        User user = validatePasswordResetToken(token);
        user.setPasswordHash(passwordEncoder.encode(newPassword));
        user.setResetToken(null);
        user.setResetTokenExpiry(null);
        userRepository.save(user);
    }

    @Override
    public User updateProfile(Long userId, String fullName, String email, String currentPassword) {
        User user = findById(userId);

        // Nếu thay đổi email, bắt buộc kiểm tra mật khẩu
        if (!user.getEmail().equals(email)) {
            if (currentPassword == null || !passwordEncoder.matches(currentPassword, user.getPasswordHash())) {
                throw new IllegalArgumentException("Mật khẩu hiện tại không chính xác để thực hiện đổi email");
            }
            if (existsByEmail(email)) {
                throw new IllegalArgumentException("Email đã được sử dụng");
            }
            user.setEmail(email);
        }

        user.setFullName(fullName);
        return userRepository.save(user);
    }

    @Override
    public void changePassword(Long userId, String currentPassword, String newPassword) {
        User user = findById(userId);
        if (!passwordEncoder.matches(currentPassword, user.getPasswordHash())) {
            throw new IllegalArgumentException("Mật khẩu hiện tại không chính xác");
        }
        user.setPasswordHash(passwordEncoder.encode(newPassword));
        userRepository.save(user);
    }

    @Override
    public User updateAvatar(Long userId, String avatarUrl) {
        User user = findById(userId);
        user.setAvatarUrl(avatarUrl);
        return userRepository.save(user);
    }

    @Override
    public User updateBackground(Long userId, String backgroundUrl) {
        User user = findById(userId);
        user.setBackgroundUrl(backgroundUrl);
        return userRepository.save(user);
    }
}
