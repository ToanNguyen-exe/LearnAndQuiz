package com.example.learnandquiz.controller;

import com.example.learnandquiz.dto.CommentRequest;
import com.example.learnandquiz.dto.CommentResponse;
import com.example.learnandquiz.entity.Comment;
import com.example.learnandquiz.service.CommentService;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.service.UserService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import jakarta.validation.Valid;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api")
public class CommentController {

    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private final CommentService commentService;
    private final UserService userService;

    public CommentController(CommentService commentService, UserService userService) {
        this.commentService = commentService;
        this.userService = userService;
    }

    @GetMapping("/materials/{materialId}/comments")
    public ResponseEntity<List<CommentResponse>> getComments(@PathVariable Long materialId) {
        List<Comment> comments = commentService.getCommentsByMaterialIdWithUser(materialId);
        List<CommentResponse> responses = comments.stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
        return ResponseEntity.ok(responses);
    }

    @PostMapping("/comments")
    public ResponseEntity<CommentResponse> createComment(@Valid @RequestBody CommentRequest request,
                                                          @AuthenticationPrincipal UserDetails userDetails) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        Comment comment = commentService.saveComment(request.getMaterialId(),
                request.getContent(),
                currentUser.getId());
        return ResponseEntity.ok(convertToResponse(comment));
    }

    @DeleteMapping("/comments/{commentId}")
    public ResponseEntity<Void> deleteComment(@PathVariable Long commentId,
                                               @AuthenticationPrincipal UserDetails userDetails) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        commentService.deleteComment(commentId, currentUser.getId());
        return ResponseEntity.noContent().build();
    }

    private CommentResponse convertToResponse(Comment comment) {
        return CommentResponse.builder()
                .id(comment.getId())
                .content(comment.getContent())
                .createdAt(comment.getCreatedAt())
                .formattedCreatedAt(comment.getCreatedAt().format(FORMATTER))
                .materialId(comment.getMaterial().getId())
                .userId(comment.getUser().getId())
                .username(comment.getUser().getUsername())
                .build();
    }
}