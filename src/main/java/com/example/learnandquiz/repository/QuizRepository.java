package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Quiz;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface QuizRepository extends JpaRepository<Quiz, Long> {

    List<Quiz> findByStatus(Quiz.Status status);

    List<Quiz> findByCategoryId(Long categoryId);

    @Query("SELECT DISTINCT q FROM Quiz q LEFT JOIN FETCH q.questions WHERE q.status = 'published' ORDER BY q.createdAt DESC")
    List<Quiz> findAllPublished();
}
