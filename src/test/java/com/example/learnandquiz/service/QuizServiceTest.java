package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.*;
import com.example.learnandquiz.repository.*;
import com.example.learnandquiz.service.impl.QuizServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * Unit test cho quiz: chấm điểm và validate trước khi publish.
 * Không cần DB — mock toàn bộ repository.
 */
@ExtendWith(MockitoExtension.class)
class QuizServiceTest {

    @Mock private QuizRepository quizRepository;
    @Mock private QuizSessionRepository sessionRepository;
    @Mock private UserAnswerRepository userAnswerRepository;
    @Mock private ResultRepository resultRepository;
    @Mock private QuestionRepository questionRepository;
    @Mock private QuestionOptionRepository optionRepository;

    @InjectMocks
    private QuizServiceImpl quizService;

    private Quiz quiz;
    private User user;

    @BeforeEach
    void setUp() {
        quiz = Quiz.builder().id(1L).title("Quiz mau").build();
        user = User.builder().id(7L).username("sv01").build();
    }

    // ---------- helper tao option ----------
    private QuestionOption opt(Long id, boolean correct) {
        return QuestionOption.builder().id(id).content("opt" + id).isCorrect(correct).build();
    }

    private Question question(Long id, Question.QuestionType type, QuestionOption... options) {
        Question q = Question.builder()
                .id(id)
                .questionText("Q" + id)
                .questionType(type)
                .options(new ArrayList<>(Arrays.asList(options)))
                .build();
        q.getOptions().forEach(o -> o.setQuestion(q));
        return q;
    }

    @Nested
    @DisplayName("submitQuiz() — chấm điểm")
    class SubmitQuiz {

        /** Dựng session + quiz có danh sách câu hỏi cho truoc. */
        private QuizSession sessionWith(List<Question> questions) {
            quiz.setQuestions(questions);
            QuizSession s = QuizSession.builder()
                    .id(100L)
                    .quiz(quiz)
                    .user(user)
                    .status(QuizSession.Status.doing)
                    .build();
            when(sessionRepository.findByIdAndUserId(100L, 7L)).thenReturn(Optional.of(s));
            when(sessionRepository.save(any(QuizSession.class))).thenAnswer(i -> i.getArgument(0));
            when(resultRepository.save(any(Result.class))).thenAnswer(i -> i.getArgument(0));
            lenient().when(userAnswerRepository.save(any(UserAnswer.class))).thenAnswer(i -> i.getArgument(0));
            return s;
        }

        @Test
        @DisplayName("tra loi dung het -> 100 diem, correct = total")
        void allCorrect() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, false)),
                    question(11L, Question.QuestionType.single, opt(3L, true), opt(4L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Map.of(
                    10L, List.of(1L),
                    11L, List.of(3L)), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(new BigDecimal("100.00"));
            assertThat(r.getCorrectAnswers()).isEqualTo(2);
            assertThat(r.getWrongAnswers()).isZero();
            assertThat(r.getTotalQuestions()).isEqualTo(2);
        }

        @Test
        @DisplayName("tra loi sai het -> 0 diem")
        void allWrong() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, false)),
                    question(11L, Question.QuestionType.single, opt(3L, true), opt(4L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Map.of(
                    10L, List.of(2L),
                    11L, List.of(4L)), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(BigDecimal.ZERO);
            assertThat(r.getCorrectAnswers()).isZero();
            assertThat(r.getWrongAnswers()).isEqualTo(2);
        }

        @Test
        @DisplayName("dung 1/3 -> 33.33 diem (lam tron HALF_UP)")
        void partialScoreRounds() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, false)),
                    question(11L, Question.QuestionType.single, opt(3L, true), opt(4L, false)),
                    question(12L, Question.QuestionType.single, opt(5L, true), opt(6L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Map.of(10L, List.of(1L)), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(new BigDecimal("33.33"));
            assertThat(r.getCorrectAnswers()).isEqualTo(1);
            assertThat(r.getTotalQuestions()).isEqualTo(3);
        }

        @Test
        @DisplayName("cau nhieu dap an: dung het moi tinh diem")
        void multipleChoiceRequiresAllOptions() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.multiple,
                            opt(1L, true), opt(2L, true), opt(3L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Map.of(10L, List.of(1L, 2L)), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(new BigDecimal("100.00"));
            assertThat(r.getCorrectAnswers()).isEqualTo(1);
        }

        @Test
        @DisplayName("cau nhieu dap an: thieu 1 dap an dung -> sai")
        void multipleChoicePartialIsWrong() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.multiple,
                            opt(1L, true), opt(2L, true), opt(3L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Map.of(10L, List.of(1L)), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(BigDecimal.ZERO);
            assertThat(r.getCorrectAnswers()).isZero();
        }

        @Test
        @DisplayName("cau nhieu dap an: chon them dap an sai -> sai")
        void multipleChoiceExtraWrongIsWrong() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.multiple,
                            opt(1L, true), opt(2L, true), opt(3L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Map.of(10L, List.of(1L, 2L, 3L)), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(BigDecimal.ZERO);
        }

        @Test
        @DisplayName("khong tra loi cau nao -> 0 diem, khong chia cho 0")
        void noAnswers() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, false)));
            sessionWith(qs);

            Result r = quizService.submitQuiz(100L, Collections.emptyMap(), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(BigDecimal.ZERO);
            assertThat(r.getCorrectAnswers()).isZero();
        }

        @Test
        @DisplayName("quiz khong co cau hoi -> 0 diem, khong nem exception")
        void emptyQuizDoesNotDivideByZero() {
            sessionWith(List.of());

            Result r = quizService.submitQuiz(100L, Collections.emptyMap(), 7L);

            assertThat(r.getScore()).isEqualByComparingTo(BigDecimal.ZERO);
            assertThat(r.getTotalQuestions()).isZero();
        }

        @Test
        @DisplayName("session khong thuoc ve user -> nem exception")
        void sessionOfOtherUserRejected() {
            when(sessionRepository.findByIdAndUserId(100L, 999L)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> quizService.submitQuiz(100L, Map.of(), 999L))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("Phiên làm bài không hợp lệ");

            verify(resultRepository, never()).save(any());
        }

        @Test
        @DisplayName("nop lan 2 tra lai ket qua cu, khong cham lai")
        void resubmitReturnsExistingResult() {
            QuizSession submitted = QuizSession.builder()
                    .id(100L).quiz(quiz).user(user)
                    .status(QuizSession.Status.submitted)
                    .build();
            Result existing = Result.builder().id(55L).score(new BigDecimal("80.00")).build();

            when(sessionRepository.findByIdAndUserId(100L, 7L)).thenReturn(Optional.of(submitted));
            when(resultRepository.findBySessionId(100L)).thenReturn(Optional.of(existing));

            Result r = quizService.submitQuiz(100L, Map.of(), 7L);

            assertThat(r.getId()).isEqualTo(55L);
            // khong ghi de ket qua
            verify(resultRepository, never()).save(any());
            verify(userAnswerRepository, never()).save(any());
        }

        @Test
        @DisplayName("submit set status=submitted va endedAt")
        void submitMarksSessionSubmitted() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, false)));
            QuizSession s = sessionWith(qs);

            quizService.submitQuiz(100L, Map.of(10L, List.of(1L)), 7L);

            assertThat(s.getStatus()).isEqualTo(QuizSession.Status.submitted);
            assertThat(s.getEndedAt()).isNotNull();
        }

        @Test
        @DisplayName("luu UserAnswer chi cho option duoc chon, khong luu option khong chon")
        void savesAnswersOnlyForChosenOptions() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, false)));
            sessionWith(qs);

            quizService.submitQuiz(100L, Map.of(10L, List.of(1L)), 7L);

            ArgumentCaptor<UserAnswer> captor = ArgumentCaptor.forClass(UserAnswer.class);
            verify(userAnswerRepository, times(1)).save(captor.capture());
            assertThat(captor.getValue().getOption().getId()).isEqualTo(1L);
            assertThat(captor.getValue().getIsCorrect()).isTrue();
        }

        @Test
        @DisplayName("chon thieu dap an dung: UserAnswer phai danh isCorrect=false")
        void partialMultipleChoiceMarksAnswersIncorrect() {
            // chon [1] trong khi dap an dung la {1,2} -> sai hoan toan
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.multiple,
                            opt(1L, true), opt(2L, true), opt(3L, false)));
            sessionWith(qs);

            quizService.submitQuiz(100L, Map.of(10L, List.of(1L)), 7L);

            ArgumentCaptor<UserAnswer> captor = ArgumentCaptor.forClass(UserAnswer.class);
            verify(userAnswerRepository, times(1)).save(captor.capture());
            // option 1 LA dap an dung, nhung vi chon thieu option 2 nen ca cau sai
            assertThat(captor.getValue().getOption().getId()).isEqualTo(1L);
            assertThat(captor.getValue().getIsCorrect())
                    .as("chon thieu dap an dung thi tung answer phai la false")
                    .isFalse();
        }

        @Test
        @DisplayName("chon them dap an sai: UserAnswer phai danh isCorrect=false")
        void extraWrongOptionMarksAnswersIncorrect() {
            // chon [1,2,3] trong khi dap an dung la {1,2}
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.multiple,
                            opt(1L, true), opt(2L, true), opt(3L, false)));
            sessionWith(qs);

            quizService.submitQuiz(100L, Map.of(10L, List.of(1L, 2L, 3L)), 7L);

            ArgumentCaptor<UserAnswer> captor = ArgumentCaptor.forClass(UserAnswer.class);
            verify(userAnswerRepository, times(3)).save(captor.capture());
            assertThat(captor.getAllValues())
                    .as("chon thua dap an sai thi moi answer deu phai false")
                    .allMatch(a -> Boolean.FALSE.equals(a.getIsCorrect()));
        }

        @Test
        @DisplayName("chon dung het: moi UserAnswer phai danh isCorrect=true")
        void fullCorrectMarksAllAnswersCorrect() {
            List<Question> qs = List.of(
                    question(10L, Question.QuestionType.multiple,
                            opt(1L, true), opt(2L, true), opt(3L, false)));
            sessionWith(qs);

            quizService.submitQuiz(100L, Map.of(10L, List.of(1L, 2L)), 7L);

            ArgumentCaptor<UserAnswer> captor = ArgumentCaptor.forClass(UserAnswer.class);
            verify(userAnswerRepository, times(2)).save(captor.capture());
            assertThat(captor.getAllValues()).allMatch(a -> Boolean.TRUE.equals(a.getIsCorrect()));
        }
    }

    @Nested
    @DisplayName("publishQuiz() — validate truoc khi xuat ban")
    class PublishQuiz {

        @Test
        @DisplayName("quiz khong co cau hoi -> tu choi")
        void noQuestions() {
            when(quizRepository.findByIdWithCategoryAndMaterial(1L)).thenReturn(Optional.of(quiz));
            when(questionRepository.findByQuizIdOrderById(1L)).thenReturn(List.of());

            assertThatThrownBy(() -> quizService.publishQuiz(1L))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("ít nhất 1 câu hỏi");

            verify(quizRepository, never()).save(any());
        }

        @Test
        @DisplayName("cau hoi chi co 1 dap an -> tu choi")
        void questionWithOneOption() {
            Question q = question(10L, Question.QuestionType.single, opt(1L, true));
            when(quizRepository.findByIdWithCategoryAndMaterial(1L)).thenReturn(Optional.of(quiz));
            when(questionRepository.findByQuizIdOrderById(1L)).thenReturn(List.of(q));

            assertThatThrownBy(() -> quizService.publishQuiz(1L))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("ít nhất 2 đáp án");
        }

        @Test
        @DisplayName("cau hoi khong co dap an dung -> tu choi")
        void questionWithoutCorrectOption() {
            Question q = question(10L, Question.QuestionType.single, opt(1L, false), opt(2L, false));
            when(quizRepository.findByIdWithCategoryAndMaterial(1L)).thenReturn(Optional.of(quiz));
            when(questionRepository.findByQuizIdOrderById(1L)).thenReturn(List.of(q));

            assertThatThrownBy(() -> quizService.publishQuiz(1L))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("chưa có đáp án đúng");
        }

        @Test
        @DisplayName("cau chon 1 ma co 2 dap an dung -> tu choi")
        void singleChoiceWithTwoCorrect() {
            Question q = question(10L, Question.QuestionType.single, opt(1L, true), opt(2L, true));
            when(quizRepository.findByIdWithCategoryAndMaterial(1L)).thenReturn(Optional.of(quiz));
            when(questionRepository.findByQuizIdOrderById(1L)).thenReturn(List.of(q));

            assertThatThrownBy(() -> quizService.publishQuiz(1L))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("chọn 1 nhưng đang có 2");
        }

        @Test
        @DisplayName("cau nhieu dap an co 2 dap an dung -> hop le")
        void multipleChoiceWithTwoCorrectAllowed() {
            Question q = question(10L, Question.QuestionType.multiple, opt(1L, true), opt(2L, true));
            when(quizRepository.findByIdWithCategoryAndMaterial(1L)).thenReturn(Optional.of(quiz));
            when(questionRepository.findByQuizIdOrderById(1L)).thenReturn(List.of(q));
            when(quizRepository.save(any(Quiz.class))).thenAnswer(i -> i.getArgument(0));

            quizService.publishQuiz(1L);

            assertThat(quiz.getStatus()).isEqualTo(Quiz.Status.published);
        }
    }

    @Nested
    @DisplayName("startSession()")
    class StartSession {

        @Test
        @DisplayName("tao session status=doing gan quiz va user")
        void createsSession() {
            when(quizRepository.findByIdWithCategoryAndMaterial(1L)).thenReturn(Optional.of(quiz));
            when(sessionRepository.save(any(QuizSession.class))).thenAnswer(i -> i.getArgument(0));

            QuizSession s = quizService.startSession(1L, 7L);

            assertThat(s.getStatus()).isEqualTo(QuizSession.Status.doing);
            assertThat(s.getQuiz()).isSameAs(quiz);
            assertThat(s.getUser().getId()).isEqualTo(7L);
        }
    }

    @Nested
    @DisplayName("findById()")
    class FindById {

        @Test
        @DisplayName("id khong ton tai -> IllegalArgumentException")
        void missingThrows() {
            when(quizRepository.findByIdWithCategoryAndMaterial(404L)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> quizService.findById(404L))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("Không tìm thấy quiz");
        }
    }
}
