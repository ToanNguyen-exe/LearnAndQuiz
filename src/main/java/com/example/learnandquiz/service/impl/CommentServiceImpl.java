package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.entity.Comment;
import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.repository.CommentRepository;
import com.example.learnandquiz.repository.MaterialRepository;
import com.example.learnandquiz.repository.UserRepository;
import com.example.learnandquiz.service.CommentService;
import java.util.List;
import com.example.learnandquiz.entity.Comment;
import com.example.learnandquiz.entity.Comment;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class CommentServiceImpl implements CommentService {

    @Autowired
    private CommentRepository commentRepository;

    @Autowired
    private MaterialRepository materialRepository;

    @Autowired
    private UserRepository userRepository;

    @Override
    public Comment saveComment(Long materialId, String content, Long userId) {
        if (content == null || content.trim().isEmpty()) {
            throw new IllegalArgumentException("Nội dung bình luận không được để trống");
        }
        if (content.length() > 2000) {
            throw new IllegalArgumentException("Nội dung bình luận không được vượt quá 2000 ký tự");
        }
        Material material = materialRepository.findById(materialId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bài học với id: " + materialId));
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy user"));
        Comment comment = Comment.builder()
                .material(material)
                .user(user)
                .content(content.trim())
                .build();
        return commentRepository.save(comment);
    }

    @Override
    public List<Comment> getCommentsByMaterialId(Long materialId) {
        return commentRepository.findByMaterialIdWithUserOrderByCreatedAtDesc(materialId);
    }

    @Override
    public List<Comment> getCommentsByMaterialIdWithUser(Long materialId) {
        return commentRepository.findByMaterialIdWithUserOrderByCreatedAtDesc(materialId);
    }

    @Override
    public void deleteComment(Long commentId, Long userId) {
        Comment comment = commentRepository.findById(commentId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy comment với id: " + commentId));
        User currentUser = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy user"));
        if (!currentUser.getRole().equals(User.Role.admin) && !comment.getUser().getId().equals(userId)) {
            throw new IllegalArgumentException("Bạn không có quyền xóa comment này");
        }
        commentRepository.delete(comment);
    }
}