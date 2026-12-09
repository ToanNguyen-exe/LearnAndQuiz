package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Comment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

@Repository
public interface CommentRepository extends JpaRepository<Comment, Long> {

    @Query("SELECT c FROM Comment c JOIN FETCH c.user WHERE c.material.id = :materialId ORDER BY c.createdAt DESC")
    List<Comment> findByMaterialIdWithUserOrderByCreatedAtDesc(@Param("materialId") Long materialId);

    void deleteByMaterialId(Long materialId);
}
