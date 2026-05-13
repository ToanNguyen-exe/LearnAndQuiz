package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.QuizSession;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface QuizSessionRepository extends JpaRepository<QuizSession, Long> {
    @Query("SELECT s FROM QuizSession s JOIN FETCH s.quiz WHERE s.user.id = :userId ORDER BY s.startedAt DESC")
    List<QuizSession> findByUserId(@Param("userId") Long userId);
    Optional<QuizSession> findByIdAndUserId(Long id, Long userId);
}
