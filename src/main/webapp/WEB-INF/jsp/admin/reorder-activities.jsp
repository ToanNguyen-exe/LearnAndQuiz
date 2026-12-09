<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sắp xếp bài học - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
    <style>
        .sortable-ghost { opacity: 0.4; background: var(--primary-light) !important; }
        .drag-handle { cursor: grab; color: var(--text-hint); padding-right: 0.5rem; }
        .drag-handle:active { cursor: grabbing; }
        .category-group { margin-bottom: 2.5rem; background: white; border-radius: 12px; padding: 1.5rem; border: 1px solid var(--border); }
        .category-title { font-size: 1.1rem; font-weight: 700; margin-bottom: 1.25rem; color: var(--primary); display: flex; align-items: center; justify-content: space-between; }
        .activity-badge { color: white; border: none; font-weight: 600; }
        .activity-badge.quiz { background: #7c3aed; }
        .activity-badge.practice { background: #059669; }
        .activity-badge.exercise { background: #2563eb; }
        .activity-badge.video { background: #ea580c; }
        .activity-badge.reading { background: #64748b; }
    </style>
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <main class="admin-main">
        <div class="page-header">
            <h1>↕️ Sắp xếp bài học</h1>
            <p>Kéo thả để sắp xếp thứ tự bài học và quiz trong từng danh mục</p>
        </div>

        <c:if test="${not empty success}">
            <div class="alert alert-success">✅ ${success}</div>
        </c:if>

        <c:forEach var="category" items="${categoryActivities}">
            <section class="category-group">
                <div class="category-title">
                    <span>${category.name}</span>
                    <button type="submit" form="sortForm-${category.id}" class="btn btn-sm btn-primary">Lưu thứ tự</button>
                </div>
                <form id="sortForm-${category.id}" action="/admin/activities/reorder" method="post">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <table class="table">
                        <tbody class="sortable-list">
                        <c:forEach var="activity" items="${category.activities}" varStatus="st">
                            <tr>
                                <td style="width:64px"><span class="drag-handle">☰</span>${st.index + 1}</td>
                                <td>
                                    <input type="hidden" name="activityKeys" value="${activity.key}">
                                    <strong>${activity.title}</strong>
                                </td>
                                <td style="width:140px">
                                    <span class="badge activity-badge ${activity.type == 'quiz' ? 'quiz' : ((activity.type == 'video' || activity.type == 'video_link') ? 'video' : (activity.type == 'practice' ? 'practice' : (activity.type == 'exercise' ? 'exercise' : 'reading')))}">
                                        <c:choose>
                                            <c:when test="${activity.type == 'quiz'}">Quiz</c:when>
                                            <c:when test="${activity.type == 'video' || activity.type == 'video_link'}">Video</c:when>
                                            <c:when test="${activity.type == 'practice'}">Thực hành</c:when>
                                            <c:when test="${activity.type == 'exercise'}">Luyện tập</c:when>
                                            <c:otherwise>Bài đọc</c:otherwise>
                                        </c:choose>
                                    </span>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </form>
            </section>
        </c:forEach>
    </main>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
<script>
    document.querySelectorAll('.sortable-list').forEach(function(list) {
        Sortable.create(list, {
            handle: '.drag-handle',
            animation: 150,
            ghostClass: 'sortable-ghost'
        });
    });
</script>
</body>
</html>
