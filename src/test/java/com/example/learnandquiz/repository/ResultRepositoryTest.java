package com.example.learnandquiz.repository;

import com.example.learnandquiz.dto.QuizStatsDTO;
import com.example.learnandquiz.dto.UserQuizAttemptDTO;
import com.example.learnandquiz.dto.UserStatsDTO;
import com.example.learnandquiz.entity.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.test.autoconfigure.orm.jpa.TestEntityManager;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Test cac query aggregate cua ResultRepository tren H2.
 *
 * Day la nhung query JPQL constructor-expression phuc tap nhat trong du an —
 * loi chi lo ra khi chay that, khong the phat hien bang doc code.
 */
@DataJpaTest
@ActiveProfiles("test")
class ResultRepositoryTest {

    @Autowired private ResultRepository resultRepository;
    @Autowired private TestEntityManager em;

    private User userA;
    private User userB;
    private Quiz quizA;
    private Quiz quizB;

    @BeforeEach
    void setUp() {
        userA = em.persist(User.builder()
                .username("alice").email("alice@x.test")
                .passwordHash("x").fullName("Alice").role(User.Role.user).build());
        userB = em.persist(User.builder()
                .username("bob").email("bob@x.test")
                .passwordHash("x").fullName("Bob").role(User.Role.user).build());

        Category cat = em.persist(Category.builder().name("Cat").build());

        quizA = em.persist(Quiz.builder()
                .title("Quiz A").status(Quiz.Status.published).category(cat).sortOrder(1).build());
        quizB = em.persist(Quiz.builder()
                .title("Quiz B").status(Quiz.Status.published).category(cat).sortOrder(2).build());

        em.flush();
    }

    /** Tao 1 lan lam bai + ket qua. */
    private void attempt(User user, Quiz quiz, String score) {
        QuizSession session = em.persist(QuizSession.builder()
                .user(user)
                .quiz(quiz)
                .status(QuizSession.Status.submitted)
                .startedAt(LocalDateTime.now())
                .endedAt(LocalDateTime.now())
                .build());
        em.persist(Result.builder()
                .session(session)
                .score(new BigDecimal(score))
                .totalQuestions(10)
                .correctAnswers(0)
                .wrongAnswers(10)
                .build());
    }

    @Test
    @DisplayName("findBySessionId tra dung ket qua cua session")
    void findBySessionId() {
        QuizSession s = em.persist(QuizSession.builder()
                .user(userA).quiz(quizA).status(QuizSession.Status.submitted).build());
        Result r = em.persist(Result.builder()
                .session(s).score(new BigDecimal("75.50")).totalQuestions(4).build());
        em.flush();

        assertThat(resultRepository.findBySessionId(s.getId()))
                .isPresent()
                .get()
                .extracting(Result::getId)
                .isEqualTo(r.getId());
    }

    @Test
    @DisplayName("getQuizStats gom nhom theo quiz: count, avg, max, min")
    void getQuizStatsAggregates() {
        // Quiz A: 2 lan (100, 50) -> count 2, avg 75, max 100, min 50
        attempt(userA, quizA, "100.00");
        attempt(userB, quizA, "50.00");
        // Quiz B: 1 lan (80) -> count 1, avg 80
        attempt(userA, quizB, "80.00");
        em.flush();

        List<QuizStatsDTO> stats = resultRepository.getQuizStats();

        assertThat(stats).hasSize(2);

        QuizStatsDTO a = stats.stream().filter(s -> s.getTitle().equals("Quiz A")).findFirst().orElseThrow();
        assertThat(a.getAttemptCount()).isEqualTo(2);
        assertThat(a.getAvgScore()).isCloseTo(75.0, org.assertj.core.data.Offset.offset(0.01));
        assertThat(a.getMaxScore()).isEqualByComparingTo("100.00");
        assertThat(a.getMinScore()).isEqualByComparingTo("50.00");

        QuizStatsDTO b = stats.stream().filter(s -> s.getTitle().equals("Quiz B")).findFirst().orElseThrow();
        assertThat(b.getAttemptCount()).isEqualTo(1);
        assertThat(b.getAvgScore()).isCloseTo(80.0, org.assertj.core.data.Offset.offset(0.01));
    }

    @Test
    @DisplayName("getQuizStats rong khi chua co ket qua")
    void getQuizStatsEmpty() {
        assertThat(resultRepository.getQuizStats()).isEmpty();
    }

    @Test
    @DisplayName("getQuizStats sap xep theo title")
    void getQuizStatsOrderedByTitle() {
        attempt(userA, quizB, "10.00");
        attempt(userA, quizA, "20.00");
        em.flush();

        assertThat(resultRepository.getQuizStats())
                .extracting(QuizStatsDTO::getTitle)
                .containsExactly("Quiz A", "Quiz B");
    }

    @Test
    @DisplayName("getUserStats gom nhom theo user")
    void getUserStatsAggregates() {
        // Alice: 2 lan (100, 60) -> count 2, avg 80
        attempt(userA, quizA, "100.00");
        attempt(userA, quizB, "60.00");
        // Bob: 1 lan (40)
        attempt(userB, quizA, "40.00");
        em.flush();

        List<UserStatsDTO> stats = resultRepository.getUserStats();

        assertThat(stats).hasSize(2);

        UserStatsDTO alice = stats.stream().filter(s -> s.getUsername().equals("alice")).findFirst().orElseThrow();
        assertThat(alice.getAttemptCount()).isEqualTo(2);
        assertThat(alice.getAvgScore()).isCloseTo(80.0, org.assertj.core.data.Offset.offset(0.01));
        assertThat(alice.getFullName()).isEqualTo("Alice");

        UserStatsDTO bob = stats.stream().filter(s -> s.getUsername().equals("bob")).findFirst().orElseThrow();
        assertThat(bob.getAttemptCount()).isEqualTo(1);
        assertThat(bob.getAvgScore()).isCloseTo(40.0, org.assertj.core.data.Offset.offset(0.01));
    }

    @Test
    @DisplayName("getUserStats sap xep theo username")
    void getUserStatsOrderedByUsername() {
        attempt(userB, quizA, "10.00");
        attempt(userA, quizA, "20.00");
        em.flush();

        assertThat(resultRepository.getUserStats())
                .extracting(UserStatsDTO::getUsername)
                .containsExactly("alice", "bob");
    }

    @Test
    @DisplayName("getUserQuizStats chi tra ket qua cua user duoc chi dinh")
    void getUserQuizStatsFiltersByUser() {
        attempt(userA, quizA, "90.00");
        attempt(userB, quizA, "30.00");   // cung quiz, user khac -> khong duoc tinh
        attempt(userA, quizB, "70.00");
        em.flush();

        List<UserQuizAttemptDTO> stats = resultRepository.getUserQuizStats(userA.getId());

        assertThat(stats).hasSize(2);

        // Quiz A: chi tinh lan cua alice -> count 1, avg 90
        UserQuizAttemptDTO aStat = stats.stream()
                .filter(s -> s.getQuizTitle().equals("Quiz A"))
                .findFirst().orElseThrow();
        assertThat(aStat.getAttemptCount()).isEqualTo(1);
        assertThat(aStat.getAvgScore()).isCloseTo(90.0, org.assertj.core.data.Offset.offset(0.01));
    }
}
