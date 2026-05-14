package com.example.learnandquiz.repository;

import com.example.learnandquiz.dto.QuizStatsDTO;
import com.example.learnandquiz.dto.UserQuizAttemptDTO;
import com.example.learnandquiz.dto.UserStatsDTO;
import com.example.learnandquiz.entity.Result;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ResultRepository extends JpaRepository<Result, Long> {
    Optional<Result> findBySessionId(Long sessionId);

    @Query("""
            SELECT new com.example.learnandquiz.dto.QuizStatsDTO(
                q.id,
                q.title,
                COUNT(r),
                AVG(r.score),
                MAX(r.score),
                MIN(r.score)
            )
            FROM Result r
            JOIN r.session s
            JOIN s.quiz q
            GROUP BY q.id, q.title
            ORDER BY q.title
            """)
    List<QuizStatsDTO> getQuizStats();

    @Query("""
            SELECT new com.example.learnandquiz.dto.UserStatsDTO(
                u.id,
                u.username,
                u.fullName,
                COUNT(r),
                AVG(r.score),
                MAX(r.score),
                MIN(r.score)
            )
            FROM Result r
            JOIN r.session s
            JOIN s.user u
            GROUP BY u.id, u.username, u.fullName
            ORDER BY u.username
            """)
    List<UserStatsDTO> getUserStats();

    @Query("""
            SELECT new com.example.learnandquiz.dto.UserQuizAttemptDTO(
                q.id,
                q.title,
                COUNT(r),
                AVG(r.score),
                MAX(r.score),
                MIN(r.score)
            )
            FROM Result r
            JOIN r.session s
            JOIN s.quiz q
            WHERE s.user.id = :userId
            GROUP BY q.id, q.title
            ORDER BY q.title
            """)
    List<UserQuizAttemptDTO> getUserQuizStats(Long userId);
}
