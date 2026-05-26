package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Quiz;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.repository.query.Param;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface QuizRepository extends JpaRepository<Quiz, Long> {

    List<Quiz> findByStatus(Quiz.Status status);

    @Query("SELECT q FROM Quiz q LEFT JOIN FETCH q.category LEFT JOIN FETCH q.material WHERE q.id = :id")
    Optional<Quiz> findByIdWithCategoryAndMaterial(@Param("id") Long id);

    @Query("SELECT DISTINCT q FROM Quiz q LEFT JOIN FETCH q.questions WHERE q.status = 'published' ORDER BY q.createdAt DESC")
    List<Quiz> findAllPublished();

    @Query("SELECT DISTINCT q FROM Quiz q LEFT JOIN FETCH q.questions WHERE q.status = 'published' AND q.material.id = :materialId ORDER BY q.createdAt DESC")
    List<Quiz> findPublishedByMaterialId(@Param("materialId") Long materialId);

    @Query("SELECT DISTINCT q FROM Quiz q LEFT JOIN FETCH q.questions WHERE q.status = 'published' AND q.category.id = :categoryId ORDER BY q.sortOrder ASC, q.createdAt DESC")
    List<Quiz> findPublishedByCategoryId(@Param("categoryId") Long categoryId);

    List<Quiz> findByCategoryIdOrderBySortOrderAscCreatedAtDesc(Long categoryId);
    List<Quiz> findAllByOrderByCategoryIdAscSortOrderAscCreatedAtDesc();

    void deleteByMaterialId(Long materialId);
}
