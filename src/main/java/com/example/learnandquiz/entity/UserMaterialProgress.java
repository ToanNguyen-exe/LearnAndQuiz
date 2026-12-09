package com.example.learnandquiz.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "user_material_progress", uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "activity_type", "activity_id"}))
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class UserMaterialProgress {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "activity_type", nullable = false, length = 30)
    private String activityType;

    @Column(name = "activity_id", nullable = false)
    private Long activityId;

    @Column(name = "is_completed", nullable = false)
    @Builder.Default
    private Boolean isCompleted = false;

    @Column(name = "completed_at")
    private LocalDateTime completedAt;

    @PrePersist
    @PreUpdate
    protected void updateCompletedAt() {
        if (Boolean.TRUE.equals(isCompleted) && completedAt == null) {
            completedAt = LocalDateTime.now();
        }
        if (!Boolean.TRUE.equals(isCompleted)) {
            completedAt = null;
        }
    }
}