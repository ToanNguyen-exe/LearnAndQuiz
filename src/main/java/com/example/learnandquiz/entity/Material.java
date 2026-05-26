package com.example.learnandquiz.entity;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "materials")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Material {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @NotBlank(message = "Tiêu đề không được để trống")
    @Size(max = 200, message = "Tiêu đề không được vượt quá 200 ký tự")
    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Size(max = 500, message = "URL ảnh đại diện không được vượt quá 500 ký tự")
    @Column(name = "thumbnail_url", length = 500)
    private String thumbnailUrl;

    @Enumerated(EnumType.STRING)
    @Column(columnDefinition = "ENUM('pdf','video','video_link','image','text','office','practice','exercise','other') DEFAULT 'other'")
    @Builder.Default
    private Type type = Type.other;

    @Size(max = 500, message = "Đường dẫn file không được vượt quá 500 ký tự")
    @Column(name = "file_url", length = 500)
    private String fileUrl;

    @Size(max = 500, message = "Đường dẫn preview không được vượt quá 500 ký tự")
    @Column(name = "preview_url", length = 500)
    private String previewUrl;

    @Size(max = 255, message = "ID Drive file không được vượt quá 255 ký tự")
    @Column(name = "drive_file_id", length = 255)
    private String driveFileId;

    @Column(name = "file_size")
    private Long fileSize;

    @Column(name = "code_snippet", columnDefinition = "LONGTEXT")
    private String codeSnippet;

    @Column(name = "content", columnDefinition = "LONGTEXT")
    private String content;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "uploaded_by")
    private User uploadedBy;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "sort_order")
    @Builder.Default
    private Integer sortOrder = 0;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    public enum Type { pdf, video, video_link, image, text, office, practice, exercise, other }
}
