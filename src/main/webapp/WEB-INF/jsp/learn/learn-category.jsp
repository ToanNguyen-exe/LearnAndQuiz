<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${category.name} - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <link rel="stylesheet" href="/css/learn-page.css">
    </head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-container">
    <header class="module-header">
        <div class="module-title-wrap">
            <h1 class="module-title">${category.name}</h1>
            <a href="#" class="next-module-link">Tiếp theo ▶</a>
        </div>
    </header>

    <main class="lesson-card">
        <ul class="lessons-list">
            <c:forEach var="activity" items="${allActivities}" varStatus="status">
                <li class="lesson-item">
                    <div class="lesson-icon">📄</div>
                    <a href="${activity.type == 'quiz' ? '/user/quiz/'.concat(activity.data.id).concat('/start') : '/learn/material/'.concat(activity.data.id)}" class="lesson-name">
                        ${activity.type == 'quiz' ? '[Quiz] ' : '[Bài đọc] '}${activity.data.title}
                    </a>
                    <input type="checkbox" class="lesson-checkbox" data-id="${activity.data.id}" data-type="${activity.type}">
                </li>
            </c:forEach>
        </ul>
    </main>

    <div class="module-footer">
        <a href="/learn" class="back-all-btn">← Tất cả chuyên mục</a>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', () => {
        const categoryId = '${category.id}';
        const checkboxes = document.querySelectorAll('.lesson-checkbox');
        const storageKey = `progress_cat_${categoryId}`;

        // Load progress
        const savedProgress = JSON.parse(localStorage.getItem(storageKey) || '{}');
        checkboxes.forEach(cb => {
            const id = cb.dataset.id;
            const type = cb.dataset.type;
            const key = `${type}_${id}`;
            if (savedProgress[key]) {
                cb.checked = true;
            }

            // Save on change
            cb.addEventListener('change', (e) => {
                const progress = JSON.parse(localStorage.getItem(storageKey) || '{}');
                if (e.target.checked) {
                    progress[key] = true;
                } else {
                    delete progress[key];
                }
                localStorage.setItem(storageKey, JSON.stringify(progress));
            });
        });
    });
</script>


<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
