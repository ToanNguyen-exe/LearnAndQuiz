<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${category.name} - LearnAndQuiz</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <link rel="stylesheet" href="/css/learn-page.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    </head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-container category-page">
    <header class="module-header">
        <div class="module-title-wrap">
            <h1 class="module-title">${category.name}</h1>
        </div>
    </header>

    <main class="lesson-card">
        <ul class="lessons-list">
            <c:forEach var="activity" items="${allActivities}" varStatus="status">
                <li class="lesson-item">
                    <div class="lesson-icon">
                        <c:if test="${activity.type == 'quiz'}">
                            <i class="fas fa-circle-question text-xl"></i> <!-- fa-solid text-2xl h-6 flex items-center justify-center -->
                        </c:if>
                        <c:if test="${activity.type == 'video' || activity.type == 'video_link'}">
                            <i class="fas fa-film text-xl"></i>
                        </c:if>
                        <c:if test="${activity.type == 'practice'}">
                            <i class="fas fa-screwdriver-wrench text-xl"></i>
                        </c:if>
                        <c:if test="${activity.type == 'exercise'}">
                            <i class="fas fa-pen-to-square text-xl"></i>
                        </c:if>
                        <c:if test="${activity.type != 'quiz' && activity.type != 'video' && activity.type != 'video_link' && activity.type != 'practice' && activity.type != 'exercise'}">
                            <i class="fas fa-file-lines text-xl"></i>
                        </c:if>
                    </div>
                    <a href="${activity.type == 'quiz' ? '/user/quiz/'.concat(activity.id).concat('/start') : '/learn/material/'.concat(activity.id)}" class="lesson-name">
                        <c:if test="${activity.type == 'quiz'}">[Quiz] </c:if>
                        <c:if test="${activity.type == 'video' || activity.type == 'video_link'}">[Video] </c:if>
                        <c:if test="${activity.type == 'practice'}">[Thực hành] </c:if>
                        <c:if test="${activity.type == 'exercise'}">[Luyện tập] </c:if>
                        <c:if test="${activity.type != 'quiz' && activity.type != 'video' && activity.type != 'video_link' && activity.type != 'practice' && activity.type != 'exercise'}">[Bài đọc] </c:if>${activity.title}
                    </a>
                    <input type="checkbox" class="lesson-checkbox" data-progress-key="${activity.progressKey}" data-activity-type="${activity.type == 'quiz' ? 'quiz' : 'material'}" data-activity-id="${activity.id}" ${currentUserProgressMap[activity.progressKey] ? 'checked' : ''}>
                </li>
            </c:forEach>
        </ul>
    </main>

    <div class="module-footer">
        <div class="footer-nav">
            <c:choose>
                <c:when test="${not empty prevCategory}">
                    <a href="/learn/category/${prevCategory.id}" class="nav-btn prev-btn">◀ Bài trước</a>
                </c:when>
                <c:otherwise>
                    <div class="nav-btn disabled">◀ Bài trước</div>
                </c:otherwise>
            </c:choose>

            <a href="/learn" class="back-all-btn">Tất cả chuyên mục</a>

            <c:choose>
                <c:when test="${not empty nextCategory}">
                    <a href="/learn/category/${nextCategory.id}" class="nav-btn next-btn">Bài tiếp theo ▶</a>
                </c:when>
                <c:otherwise>
                    <div class="nav-btn disabled">Bài tiếp theo ▶</div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', () => {
        const checkboxes = document.querySelectorAll('.lesson-checkbox');
        const csrfToken = document.querySelector('meta[name="_csrf"]')?.content || '';
        const csrfHeader = document.querySelector('meta[name="_csrf_header"]')?.content || 'X-CSRF-TOKEN';

        checkboxes.forEach(cb => {
            cb.addEventListener('change', () => {
                const body = new URLSearchParams({
                    activityType: cb.dataset.activityType,
                    activityId: cb.dataset.activityId,
                    completed: cb.checked ? 'true' : 'false'
                });

                fetch('/learn/progress', {
                    method: 'POST',
                    credentials: 'same-origin',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
                        [csrfHeader]: csrfToken
                    },
                    body: body.toString()
                })
                .then(r => r.json())
                .then(data => {
                    if (!data.success) {
                        cb.checked = !cb.checked;
                        console.warn('Khong luu duoc tien do:', data.error);
                    }
                })
                .catch(err => {
                    cb.checked = !cb.checked;
                    console.error('Loi luu tien do:', err);
                });
            });
        });
    });
</script>


<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
