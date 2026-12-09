package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.entity.UserMaterialProgress;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.test.autoconfigure.orm.jpa.TestEntityManager;
import org.springframework.test.context.ActiveProfiles;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

/**
 * Test UserMaterialProgress tren H2 — dac biet la unique constraint
 * (user_id, activity_type, activity_id) va hanh vi @PrePersist/@PreUpdate
 * cua completed_at.
 */
@DataJpaTest
@ActiveProfiles("test")
class UserMaterialProgressRepositoryTest {

    @Autowired private UserMaterialProgressRepository repository;
    @Autowired private TestEntityManager em;

    private User user;

    @BeforeEach
    void setUp() {
        user = em.persist(User.builder()
                .username("sv01").email("sv01@x.test")
                .passwordHash("x").fullName("Sinh Vien")
                .role(User.Role.user).build());
        em.flush();
    }

    private UserMaterialProgress progress(String type, Long activityId, boolean completed) {
        return UserMaterialProgress.builder()
                .user(user)
                .activityType(type)
                .activityId(activityId)
                .isCompleted(completed)
                .build();
    }

    @Test
    @DisplayName("tim theo (userId, type, activityId)")
    void findByCompositeKey() {
        em.persist(progress("material", 10L, true));
        em.persist(progress("quiz", 20L, false));
        em.flush();

        assertThat(repository.findByUserIdAndActivityTypeAndActivityId(user.getId(), "material", 10L))
                .isPresent();
        assertThat(repository.findByUserIdAndActivityTypeAndActivityId(user.getId(), "quiz", 20L))
                .isPresent();
    }

    @Test
    @DisplayName("khong tim thay khi sai activityType")
    void findByCompositeKeyWrongType() {
        em.persist(progress("material", 10L, true));
        em.flush();

        assertThat(repository.findByUserIdAndActivityTypeAndActivityId(user.getId(), "quiz", 10L))
                .isEmpty();
    }

    @Test
    @DisplayName("cung activityId nhung khac type la 2 ban ghi rieng")
    void sameIdDifferentTypeAreDistinct() {
        em.persist(progress("material", 10L, true));
        em.persist(progress("quiz", 10L, false));
        em.flush();

        List<UserMaterialProgress> all = repository.findAll();
        assertThat(all).hasSize(2);
        assertThat(all).extracting(UserMaterialProgress::getActivityType)
                .containsExactlyInAnyOrder("material", "quiz");
    }

    @Test
    @DisplayName("unique constraint: khong the tao 2 ban ghi trung (user,type,id)")
    void uniqueConstraintPreventsDuplicates() {
        em.persist(progress("material", 10L, true));
        em.flush();

        UserMaterialProgress duplicate = progress("material", 10L, false);

        // TestEntityManager flush truc tiep nen nhan ConstraintViolationException cua
        // Hibernate; qua repository Spring se translate thanh DataIntegrityViolationException.
        // Ca hai deu chung minh constraint chan duoc du lieu trung.
        assertThatThrownBy(() -> {
            em.persist(duplicate);
            em.flush();
        }).isInstanceOf(org.hibernate.exception.ConstraintViolationException.class);
    }

    @Test
    @DisplayName("@PrePersist set completed_at khi isCompleted = true")
    void prePersistSetsCompletedAt() {
        UserMaterialProgress saved = em.persist(progress("material", 10L, true));
        em.flush();
        em.clear();

        UserMaterialProgress reloaded = repository.findById(saved.getId()).orElseThrow();
        assertThat(reloaded.getIsCompleted()).isTrue();
        assertThat(reloaded.getCompletedAt()).as("completed_at phai duoc set").isNotNull();
    }

    @Test
    @DisplayName("@PrePersist KHONG set completed_at khi isCompleted = false")
    void prePersistLeavesNullWhenIncomplete() {
        UserMaterialProgress saved = em.persist(progress("material", 11L, false));
        em.flush();
        em.clear();

        UserMaterialProgress reloaded = repository.findById(saved.getId()).orElseThrow();
        assertThat(reloaded.getIsCompleted()).isFalse();
        assertThat(reloaded.getCompletedAt()).isNull();
    }

    @Test
    @DisplayName("@PreUpdate set completed_at khi chuyen false -> true")
    void preUpdateSetsCompletedAtWhenCompleted() {
        UserMaterialProgress saved = em.persist(progress("material", 12L, false));
        em.flush();
        assertThat(saved.getCompletedAt()).isNull();

        saved.setIsCompleted(true);
        em.flush();
        em.clear();

        UserMaterialProgress reloaded = repository.findById(saved.getId()).orElseThrow();
        assertThat(reloaded.getCompletedAt()).isNotNull();
    }

    @Test
    @DisplayName("@PreUpdate xoa completed_at khi chuyen true -> false")
    void preUpdateClearsCompletedAtWhenUncompleted() {
        UserMaterialProgress saved = em.persist(progress("material", 13L, true));
        em.flush();
        assertThat(saved.getCompletedAt()).isNotNull();

        saved.setIsCompleted(false);
        em.flush();
        em.clear();

        UserMaterialProgress reloaded = repository.findById(saved.getId()).orElseThrow();
        assertThat(reloaded.getIsCompleted()).isFalse();
        assertThat(reloaded.getCompletedAt()).as("bo danh dau thi completed_at phai NULL").isNull();
    }

    @Test
    @DisplayName("findByUserIdAndIsCompletedTrue chi tra ban ghi da hoan thanh")
    void findByUserIdAndCompletedTrue() {
        em.persist(progress("material", 20L, true));
        em.persist(progress("material", 21L, false));
        em.persist(progress("quiz", 22L, true));
        em.flush();

        List<UserMaterialProgress> completed = repository.findByUserIdAndIsCompletedTrue(user.getId());

        assertThat(completed).hasSize(2);
        assertThat(completed).allMatch(UserMaterialProgress::getIsCompleted);
        assertThat(completed).extracting(UserMaterialProgress::getActivityId)
                .containsExactlyInAnyOrder(20L, 22L);
    }

    @Test
    @DisplayName("tien do cua user khac khong lan sang")
    void isolatesUsers() {
        User other = em.persist(User.builder()
                .username("sv02").email("sv02@x.test")
                .passwordHash("x").role(User.Role.user).build());
        em.flush();

        em.persist(progress("material", 30L, true));
        em.persist(UserMaterialProgress.builder()
                .user(other).activityType("material").activityId(30L).isCompleted(true).build());
        em.flush();

        assertThat(repository.findByUserIdAndIsCompletedTrue(user.getId())).hasSize(1);
        assertThat(repository.findByUserIdAndIsCompletedTrue(other.getId())).hasSize(1);
    }
}
