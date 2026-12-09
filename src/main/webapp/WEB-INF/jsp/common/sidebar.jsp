<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<aside class="admin-sidebar">
    <div class="admin-sidebar-label">Tổng quan</div>
    <a href="/admin/dashboard" class="admin-sidebar-item ${requestURI == '/admin/dashboard' ? 'active' : ''}">
        <span class="admin-sidebar-icon">📊</span> Trang chủ
    </a>

    <div class="admin-sidebar-divider"></div>
    <div class="admin-sidebar-label">Quản lý</div>

    <a href="/admin/users" class="admin-sidebar-item ${requestURI.startsWith('/admin/users') ? 'active' : ''}">
        <span class="admin-sidebar-icon">👥</span> Người dùng
    </a>
    <a href="/admin/materials" class="admin-sidebar-item ${requestURI.startsWith('/admin/materials') ? 'active' : ''}">
        <span class="admin-sidebar-icon">📚</span> Bài học
    </a>
    <a href="/admin/reorder" class="admin-sidebar-item ${requestURI.startsWith('/admin/reorder') ? 'active' : ''}">
        <span class="admin-sidebar-icon">↕️</span> Sắp xếp bài học
    </a>
    <a href="/admin/quizzes" class="admin-sidebar-item ${requestURI.startsWith('/admin/quizzes') ? 'active' : ''}">
        <span class="admin-sidebar-icon">🧠</span> Quiz
    </a>
    <a href="/admin/results" class="admin-sidebar-item ${requestURI.startsWith('/admin/results') ? 'active' : ''}">
        <span class="admin-sidebar-icon">📈</span> Kết quả
    </a>
    <a href="/admin/submissions" class="admin-sidebar-item ${requestURI.startsWith('/admin/submissions') ? 'active' : ''}">
        <span class="admin-sidebar-icon">📨</span> Bài nộp
    </a>
</aside>
