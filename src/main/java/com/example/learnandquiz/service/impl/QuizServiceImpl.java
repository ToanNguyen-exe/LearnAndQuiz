package com.example.learnandquiz.service.impl;

import com.example.learnandquiz.dto.QuizStatsDTO;
import com.example.learnandquiz.dto.UserQuizAttemptDTO;
import com.example.learnandquiz.dto.UserStatsDTO;
import com.example.learnandquiz.entity.*;
import com.example.learnandquiz.repository.*;
import com.example.learnandquiz.service.QuizService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Transactional
public class QuizServiceImpl implements QuizService {

    private final QuizRepository quizRepository;
    private final QuizSessionRepository sessionRepository;
    private final UserAnswerRepository userAnswerRepository;
    private final ResultRepository resultRepository;
    private final QuestionRepository questionRepository;
    private final QuestionOptionRepository optionRepository;

    public QuizServiceImpl(QuizRepository quizRepository,
                           QuizSessionRepository sessionRepository,
                           UserAnswerRepository userAnswerRepository,
                           ResultRepository resultRepository,
                           QuestionRepository questionRepository,
                           QuestionOptionRepository optionRepository) {
        this.quizRepository = quizRepository;
        this.sessionRepository = sessionRepository;
        this.userAnswerRepository = userAnswerRepository;
        this.resultRepository = resultRepository;
        this.questionRepository = questionRepository;
        this.optionRepository = optionRepository;
    }

    // ===== QUIZ CRUD =====

    @Override
    public List<Quiz> findAllPublished() {
        return quizRepository.findAllPublished();
    }

    @Override
    public List<Quiz> findPublishedByMaterialId(Long materialId) {
        return quizRepository.findPublishedByMaterialId(materialId);
    }

    @Override
    public List<Quiz> findPublishedByCategoryId(Long categoryId) {
        return quizRepository.findPublishedByCategoryId(categoryId);
    }

    @Override
    public List<Quiz> findAll() {
        return quizRepository.findAll();
    }

    @Override
    public Quiz findById(Long id) {
        return quizRepository.findByIdWithCategoryAndMaterial(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy quiz với id: " + id));
    }

    @Override
    public Quiz createQuiz(Quiz quiz) {
        return quizRepository.save(quiz);
    }

    @Override
    public Quiz updateQuiz(Long id, Quiz updated) {
        Quiz existing = findById(id);
        existing.setTitle(updated.getTitle());
        existing.setDescription(updated.getDescription());
        existing.setTimeLimit(updated.getTimeLimit());
        existing.setDifficulty(updated.getDifficulty());
        if (updated.getStatus() != null) {
            existing.setStatus(updated.getStatus());
        }
        existing.setCategory(updated.getCategory());
        existing.setMaterial(updated.getMaterial());
        return quizRepository.save(existing);
    }

    @Override
    public void deleteQuiz(Long id) {
        quizRepository.deleteById(id);
    }

    @Override
    public void updateSortOrder(Long quizId, Integer sortOrder) {
        Quiz quiz = findById(quizId);
        quiz.setSortOrder(sortOrder);
        quizRepository.save(quiz);
    }

    @Override
    public void publishQuiz(Long id) {
        Quiz quiz = findById(id);
        List<Question> questions = questionRepository.findByQuizIdOrderById(id);
        if (questions.isEmpty()) {
            throw new IllegalArgumentException("Quiz cần ít nhất 1 câu hỏi trước khi hoàn thành.");
        }

        for (Question q : questions) {
            if (q.getOptions() == null || q.getOptions().size() < 2) {
                throw new IllegalArgumentException("Câu hỏi '" + q.getQuestionText() + "' phải có ít nhất 2 đáp án.");
            }
            long correctCount = q.getOptions().stream().filter(opt -> Boolean.TRUE.equals(opt.getIsCorrect())).count();
            if (correctCount < 1) {
                throw new IllegalArgumentException("Câu hỏi '" + q.getQuestionText() + "' chưa có đáp án đúng.");
            }
            if (q.getQuestionType() == Question.QuestionType.single && correctCount > 1) {
                throw new IllegalArgumentException("Câu hỏi '" + q.getQuestionText() + "' là chọn 1 nhưng đang có " + correctCount + " đáp án đúng.");
            }
        }

        quiz.setStatus(Quiz.Status.published);
        quizRepository.save(quiz);
    }

    @Override
    public void unpublishQuiz(Long id) {
        Quiz quiz = findById(id);
        quiz.setStatus(Quiz.Status.draft);
        quizRepository.save(quiz);
    }

    // ===== QUESTION MANAGEMENT =====

    @Override
    public List<Question> getQuestionsByQuiz(Long quizId) {
        return questionRepository.findByQuizIdOrderById(quizId);
    }

    @Override
    public Question addQuestion(Long quizId, Question question) {
        Quiz quiz = findById(quizId);
        question.setQuiz(quiz);
        if (question.getOptions() != null) {
            question.getOptions().forEach(opt -> opt.setQuestion(question));
        }
        return questionRepository.save(question);
    }

    @Override
    public Question updateQuestion(Long questionId, Question updated) {
        Question existing = questionRepository.findById(questionId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy câu hỏi id: " + questionId));
        existing.setQuestionText(updated.getQuestionText());
        existing.setImageUrl(updated.getImageUrl());
        existing.setPoints(updated.getPoints());
        return questionRepository.save(existing);
    }

    @Override
    public void deleteQuestion(Long questionId) {
        optionRepository.deleteByQuestionId(questionId);
        questionRepository.deleteById(questionId);
    }

    // ===== SESSION & RESULT =====

    @Override
    public QuizSession startSession(Long quizId, Long userId) {
        Quiz quiz = findById(quizId);
        User user = new User();
        user.setId(userId);

        QuizSession session = QuizSession.builder()
                .quiz(quiz)
                .user(user)
                .status(QuizSession.Status.doing)
                .build();

        return sessionRepository.save(session);
    }

    @Override
    public Result submitQuiz(Long sessionId, Map<Long, List<Long>> answers, Long userId) {
        QuizSession session = sessionRepository.findByIdAndUserId(sessionId, userId)
                .orElseThrow(() -> new IllegalArgumentException("Phiên làm bài không hợp lệ"));

        if (session.getStatus() == QuizSession.Status.submitted) {
            return resultRepository.findBySessionId(sessionId)
                    .orElseThrow(() -> new IllegalArgumentException("Quiz này đã được nộp nhưng chưa có kết quả"));
        }

        session.setStatus(QuizSession.Status.submitted);
        session.setEndedAt(LocalDateTime.now());
        sessionRepository.save(session);

        Quiz quiz = session.getQuiz();
        List<Question> questions = quiz.getQuestions();
        int correctCount = 0;
        int total = questions.size();

        for (Question question : questions) {
            Set<Long> correctOptionIds = question.getOptions().stream()
                    .filter(o -> Boolean.TRUE.equals(o.getIsCorrect()))
                    .map(QuestionOption::getId)
                    .collect(Collectors.toSet());

            List<Long> chosenOptionIds = answers.getOrDefault(question.getId(), Collections.emptyList());
            Set<Long> chosenSet = new HashSet<>(chosenOptionIds);

            if (!chosenSet.isEmpty() && chosenSet.equals(correctOptionIds)) {
                correctCount++;
            }

            // Lưu câu trả lời của user (tùy chọn, giữ nguyên logic cũ nếu cần)
            for (QuestionOption opt : question.getOptions()) {
                if (chosenSet.contains(opt.getId())) {
                    userAnswerRepository.save(UserAnswer.builder()
                            .session(session)
                            .question(question)
                            .option(opt)
                            .isCorrect(correctSetEquals(chosenSet, correctOptionIds))
                            .build());
                }
            }
        }

        BigDecimal score = total > 0
                ? BigDecimal.valueOf((double) correctCount * 100 / total).setScale(2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        return resultRepository.save(Result.builder()
                .session(session)
                .score(score)
                .totalQuestions(total)
                .correctAnswers(correctCount)
                .wrongAnswers(total - correctCount)
                .build());
    }

    private boolean correctSetEquals(Set<Long> chosen, Set<Long> correct) {
        return !chosen.isEmpty() && chosen.equals(correct);
    }

    @Override
    public List<QuizSession> getSessionsByUser(Long userId) {
        return sessionRepository.findByUserId(userId);
    }

    @Override
    public List<QuizSession> getAllSessions() {
        return sessionRepository.findAll();
    }

    @Override
    public Result getResult(Long sessionId) {
        return resultRepository.findBySessionId(sessionId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy kết quả"));
    }

    @Override
    public Result getResultById(Long resultId) {
        return resultRepository.findById(resultId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy kết quả id: " + resultId));
    }

    @Override
    public List<Result> getAllResults() {
        return resultRepository.findAll();
    }

    @Override
    public List<QuizStatsDTO> getQuizStats() {
        return resultRepository.getQuizStats();
    }

    @Override
    public List<UserStatsDTO> getUserStats() {
        List<UserStatsDTO> userStats = resultRepository.getUserStats();
        for (UserStatsDTO userStat : userStats) {
            List<UserQuizAttemptDTO> quizAttempts = resultRepository.getUserQuizStats(userStat.getUserId());
            userStat.setQuizAttempts(quizAttempts);
        }
        return userStats;
    }
}
