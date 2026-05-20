package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.Comment;

import java.util.List;

public interface CommentService {
    Comment saveComment(Long materialId, String content, Long userId);
    List<Comment> getCommentsByMaterialId(Long materialId);
    List<Comment> getCommentsByMaterialIdWithUser(Long materialId);
    void deleteComment(Long commentId, Long userId);
}