package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.QuestionOption;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface QuestionOptionRepository extends JpaRepository<QuestionOption, Long> {
    List<QuestionOption> findByQuestionIdOrderBySortOrder(Long questionId);
    void deleteByQuestionId(Long questionId);
}