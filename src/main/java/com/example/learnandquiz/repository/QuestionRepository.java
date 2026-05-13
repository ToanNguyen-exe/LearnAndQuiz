package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Question;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface QuestionRepository extends JpaRepository<Question, Long> {
    List<Question> findByQuizIdOrderById(Long quizId);
    void deleteByQuizId(Long quizId);
}