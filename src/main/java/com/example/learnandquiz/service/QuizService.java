package com.example.learnandquiz.service;

import com.example.learnandquiz.dto.QuizStatsDTO;
import com.example.learnandquiz.dto.UserStatsDTO;
import com.example.learnandquiz.entity.Question;
import com.example.learnandquiz.entity.Quiz;
import com.example.learnandquiz.entity.QuizSession;
import com.example.learnandquiz.entity.Result;

import java.util.List;
import java.util.Map;

public interface QuizService {
    // Quiz CRUD
    List<Quiz> findAllPublished();
    List<Quiz> findPublishedByMaterialId(Long materialId);
    List<Quiz> findPublishedByCategoryId(Long categoryId);
    List<Quiz> findAll();
    Quiz findById(Long id);
    Quiz createQuiz(Quiz quiz);
    Quiz updateQuiz(Long id, Quiz quiz);
    void deleteQuiz(Long id);
    void updateSortOrder(Long quizId, Integer sortOrder);
    void publishQuiz(Long id);
    void unpublishQuiz(Long id);

    // Question management
    List<Question> getQuestionsByQuiz(Long quizId);
    Question addQuestion(Long quizId, Question question);
    Question updateQuestion(Long questionId, Question question);
    void deleteQuestion(Long questionId);

    // Session & result
    QuizSession startSession(Long quizId, Long userId);
    Result submitQuiz(Long sessionId, Map<Long, List<Long>> answers, Long userId);
    List<QuizSession> getSessionsByUser(Long userId);
    List<QuizSession> getAllSessions();
    Result getResult(Long sessionId);
    Result getResultById(Long resultId);
    List<Result> getAllResults();

    List<QuizStatsDTO> getQuizStats();
    List<UserStatsDTO> getUserStats();
}
