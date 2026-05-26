package com.example.learnandquiz.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "quizzes")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Quiz {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "material_id")
    private Material material;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "created_by")
    private User createdBy;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "time_limit")
    @Builder.Default
    private Integer timeLimit = 30;

    @Enumerated(EnumType.STRING)
    @Column(columnDefinition = "ENUM('easy','medium','hard') DEFAULT 'medium'")
    @Builder.Default
    private Difficulty difficulty = Difficulty.medium;

    @Enumerated(EnumType.STRING)
    @Column(columnDefinition = "ENUM('draft','published') DEFAULT 'draft'")
    @Builder.Default
    private Status status = Status.draft;

    @Enumerated(EnumType.STRING)
    @Column(name = "activity_type", columnDefinition = "ENUM('practice','exercise','quiz') DEFAULT 'quiz'")
    @Builder.Default
    private ActivityType activityType = ActivityType.quiz;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "sort_order")
    @Builder.Default
    private Integer sortOrder = 0;

    @OneToMany(mappedBy = "quiz", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Question> questions;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    public enum Difficulty { easy, medium, hard }
    public enum Status { draft, published }
    public enum ActivityType { practice, exercise, quiz }
}
