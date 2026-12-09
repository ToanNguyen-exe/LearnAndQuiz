<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tài liệu học - LearnAndQuiz</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <link rel="stylesheet" href="/css/learn-page.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            background-color: #e8edf3;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            color: #172033;
            padding: 20px 0 40px;
        }

        .course-container {
            max-width: 56%;
            margin: 0 auto;
            padding: 0 1rem;
        }

        /* ── BREADCRUMB ────────────────────────────── */
        .breadcrumb {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: .35rem;
            padding: 1rem 0 1.5rem;
            font-size: .85rem;
            color: #9da3b4;
        }
        .breadcrumb a {
            color: #6b7080;
            text-decoration: none;
            font-weight: 500;
            transition: color .15s;
        }
        .breadcrumb a:hover { color: #5aa2ff; }
        .breadcrumb-sep { color: #e4e7ef; font-size: .9rem; }
        .breadcrumb span.current {
            color: #1a1d2e;
            font-weight: 600;
        }

        .page-title {
            margin-bottom: 2rem;
            font-size: 1.5rem;
            font-weight: 700;
            color: #1e293b;
        }

        /* ── MODULES VIEW ────────────────────────────── */
        #modulesView {
            display: block;
        }

        .modules-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .module-card {
            background: #f6f8fb;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            cursor: pointer;
            transition: all 0.2s;
            border: 1px solid #d4dde8;
        }

        .module-card:hover {
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            border-color: #5fa8ff;
        }

        .module-left {
            flex: 1;
            min-width: 0;
        }

        .module-name {
            font-size: 1rem;
            font-weight: 500;
            color: #333;
            margin: 0;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .module-right {
            display: flex;
            gap: 2rem;
            margin-left: 2rem;
            flex-shrink: 0;
            font-size: 0.875rem;
            color: #6b7080;
        }

        .module-stat {
            text-align: right;
        }

        .module-stat-label {
            display: block;
            font-size: 0.75rem;
            color: #9da3b4;
            margin-bottom: 0.25rem;
        }

        .module-stat-value {
            display: block;
            font-weight: 600;
            color: #333;
        }

        /* ── LESSONS VIEW ────────────────────────────── */
        #lessonsView {
            display: none;
        }

        .lessons-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 2rem;
            gap: 1rem;
        }

        .lessons-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: #333;
            margin: 0;
            flex: 1;
            min-width: 0;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .lessons-nav {
            display: flex;
            gap: 1rem;
            flex-shrink: 0;
        }

        .btn-back {
            padding: 0.5rem 1rem;
            background: #f0f1f3;
            border: none;
            border-radius: 6px;
            color: #5aa2ff;
            font-size: 0.9rem;
            cursor: pointer;
            transition: all 0.2s;
            text-decoration: none;
            display: inline-block;
        }

        .btn-back:hover {
            background: #e4e7ef;
            color: #3d7fd9;
        }

        .btn-next {
            padding: 0.5rem 1rem;
            background: transparent;
            border: none;
            color: #5aa2ff;
            font-size: 0.9rem;
            cursor: pointer;
            transition: all 0.2s;
            text-decoration: none;
            display: inline-block;
        }

        .btn-next:hover {
            color: #3d7fd9;
            text-decoration: underline;
        }

        .btn-next:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .module-lessons-box {
            background: #ffffff;
            border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
            overflow: hidden;
            margin-bottom: 1.5rem;
        }

        .module-lessons-box-header {
            padding: 1rem 1.5rem;
            border-bottom: 1px solid #eef1f4;
            background: #fafbfd;
        }

        .module-lessons-box-header h3 {
            margin: 0;
            font-size: 0.95rem;
            font-weight: 600;
            color: #334155;
        }

        .lesson-card {
            background: #fff;
            border-radius: 0;
            box-shadow: none;
            padding: 1.5rem;
            margin-bottom: 0;
        }

        .lessons-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .lesson-item {
            display: flex;
            align-items: center;
            padding: 0.7rem 0;
            border-bottom: 1px solid #f0f1f3;
            height: 48px;
            cursor: pointer;
        }

        .lesson-item:last-child {
            border-bottom: none;
        }

        .lesson-item:hover {
            background: #f8fafb;
        }

        .lesson-icon {
            width: 24px;
            height: 24px;
            min-width: 24px;
            border-radius: 50%;
            background: #e8ecf1;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 0.625rem;
            font-size: 0.875rem;
            color: #7c7c7c;
        }

        .lesson-name {
            flex: 1;
            text-decoration: none;
            color: #5aa2ff;
            font-weight: 400;
            font-size: 0.9375rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .lesson-name:hover {
            color: #3d7fd9;
            text-decoration: underline;
        }

        .lesson-checkbox {
            width: 16px;
            height: 16px;
            min-width: 16px;
            margin-left: 1.25rem;
            cursor: pointer;
            accent-color: #16a34a;
        }

        @media (max-width: 1024px) {
            .course-container { max-width: 70%; }
        }

        @media (max-width: 768px) {
            .course-container { max-width: 80%; }
            .module-right { gap: 1rem; }
            .lessons-header { flex-direction: column; align-items: flex-start; }
        }

        @media (max-width: 480px) {
            .course-container { max-width: 90%; }
            .module-card { flex-direction: column; align-items: flex-start; }
            .module-right { margin-left: 0; margin-top: 1rem; width: 100%; }
        }
    </style>
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="course-container">
    <!-- BREADCRUMB -->
    <nav class="breadcrumb" id="mainBreadcrumb">
        <a href="/user/dashboard">Dashboard</a>
        <span class="breadcrumb-sep">›</span>
        <span class="current" id="bcCourseName">Tất cả bài học</span>
    </nav>

    <h1 class="page-title" id="pageMainTitle">Tất cả bài học</h1>

    <!-- MODULES VIEW -->
    <div id="modulesView">
        <ul class="modules-list" id="modulesList"></ul>
    </div>

    <!-- LESSONS VIEW -->
    <div id="lessonsView">
        <div class="lessons-header">
            <h2 class="lessons-title" id="lessonsTitle"></h2>
            <div class="lessons-nav">
                <button class="btn-back" id="backBtn">← Quay lại danh sách module</button>
                <a href="#" class="btn-next" id="nextModuleBtn">Tiếp theo ▶</a>
            </div>
        </div>
        <section class="module-lessons-box">
            <div class="module-lessons-box-header">
                <h3>Tài liệu trong module</h3>
            </div>
            <div class="lesson-card">
                <ul class="lessons-list" id="lessonsList"></ul>
            </div>
        </section>
    </div>
</div>

<script>
    const courseData = [
        <c:forEach var="course" items="${courseData}" varStatus="status">
        {
            id: ${course.id},
            name: "${course.name}",
            materialCount: ${course.materialCount},
            quizCount: ${course.quizCount},
            activities: [
                <c:forEach var="activity" items="${course.activities}" varStatus="actStatus">
                {
                    id: ${activity.id},
                    type: "${activity.type}",
                    title: "${activity.title}",
                    progressKey: "${activity.progressKey}",
                    url: "${activity.type == 'quiz' ? '/user/quiz/'.concat(activity.id).concat('/start') : '/learn/material/'.concat(activity.id)}"
                }<c:if test="${!actStatus.last}">,</c:if>
                </c:forEach>
            ]
        }<c:if test="${!status.last}">,</c:if>
        </c:forEach>
    ];

    let currentModuleIndex = -1;
    const storagePrefix = 'course_progress_';

    function renderModules() {
        const modulesList = document.getElementById('modulesList');
        modulesList.innerHTML = '';

        courseData.forEach((course, index) => {
            const li = document.createElement('li');
            li.className = 'module-card';
            li.onclick = () => showLessons(index);

            const left = document.createElement('div');
            left.className = 'module-left';
            const name = document.createElement('h3');
            name.className = 'module-name';
            name.textContent = (index + 1) + '. ' + course.name;
            left.appendChild(name);

            const right = document.createElement('div');
            right.className = 'module-right';

            const savedProgress = JSON.parse(localStorage.getItem(storagePrefix + course.id) || '{}');

            // Count progress based on current activities list to avoid duplicates or old keys
            const currentActivityKeys = new Set(course.activities.map(act => act.progressKey));
            let completedCount = 0;
            Object.keys(savedProgress).forEach(key => {
                if (currentActivityKeys.has(key)) {
                    completedCount++;
                }
            });

            const stats = [
                { label: 'Pages', value: course.materialCount },
                { label: 'Quizzes', value: course.quizCount },
                { label: 'Progress', value: completedCount + ' / ' + course.activities.length }
            ];

            stats.forEach(stat => {
                const div = document.createElement('div');
                div.className = 'module-stat';
                div.innerHTML = '<span class="module-stat-label">' + stat.label + '</span><span class="module-stat-value">' + stat.value + '</span>';
                right.appendChild(div);
            });

            li.appendChild(left);
            li.appendChild(right);
            modulesList.appendChild(li);
        });
    }

    function showLessons(moduleIndex) {
        currentModuleIndex = moduleIndex;
        const course = courseData[moduleIndex];

        document.getElementById('modulesView').style.display = 'none';
        document.getElementById('lessonsView').style.display = 'block';
        document.getElementById('lessonsTitle').textContent = (moduleIndex + 1) + '. ' + course.name;

        // Update breadcrumb
        const bcHtml =
            '<a href="/user/dashboard">Dashboard</a>' +
            '<span class="breadcrumb-sep">›</span>' +
            '<a href="/learn">My courses</a>' +
            '<span class="breadcrumb-sep">›</span>' +
            '<a href="/learn">Danh sách bài học</a>' +
            '<span class="breadcrumb-sep">›</span>' +
            '<span class="current">' + (moduleIndex + 1) + '. ' + course.name + '</span>';

        document.getElementById('mainBreadcrumb').innerHTML = bcHtml;
        document.getElementById('pageMainTitle').textContent = (moduleIndex + 1) + '. ' + course.name;

        const lessonsList = document.getElementById('lessonsList');
        lessonsList.innerHTML = '';

        const storageKey = storagePrefix + course.id;
        const savedProgress = JSON.parse(localStorage.getItem(storageKey) || '{}');

        course.activities.forEach(activity => {
            const li = document.createElement('li');
            li.className = 'lesson-item';
            li.addEventListener('click', () => {
                window.location.href = activity.url;
            });

            const icon = document.createElement('div');
            icon.className = 'lesson-icon';
            let iconHtml = '<i class="fas fa-file-lines text-xl"></i>';
            let prefix = '[Bài đọc] ';
            if (activity.type === 'quiz') {
                iconHtml = '<i class="fas fa-circle-question text-xl"></i>';
                prefix = '[Quiz] ';
            } else if (activity.type === 'video' || activity.type === 'video_link') {
                iconHtml = '<i class="fas fa-film text-xl"></i>';
                prefix = '[Video] ';
            } else if (activity.type === 'practice') {
                iconHtml = '<i class="fas fa-screwdriver-wrench text-xl"></i>';
                prefix = '[Thực hành] ';
            } else if (activity.type === 'exercise') {
                iconHtml = '<i class="fas fa-pen-to-square text-xl"></i>';
                prefix = '[Luyện tập] ';
            }
            icon.innerHTML = iconHtml;

            const link = document.createElement('a');
            link.href = activity.url;
            link.className = 'lesson-name';
            link.textContent = prefix + activity.title;

            const checkbox = document.createElement('input');
            checkbox.type = 'checkbox';
            checkbox.className = 'lesson-checkbox';
            const progressKey = activity.progressKey;
            checkbox.checked = savedProgress[progressKey] || false;
            checkbox.addEventListener('click', (e) => {
                e.stopPropagation();
            });
            checkbox.addEventListener('change', (e) => {
                const progress = JSON.parse(localStorage.getItem(storageKey) || '{}');
                if (e.target.checked) {
                    progress[progressKey] = true;
                } else {
                    delete progress[progressKey];
                }
                localStorage.setItem(storageKey, JSON.stringify(progress));
            });

            li.appendChild(icon);
            li.appendChild(link);
            li.appendChild(checkbox);
            lessonsList.appendChild(li);
        });

        // Setup navigation
        document.getElementById('backBtn').onclick = (e) => {
            e.preventDefault();
            showModules();
        };

        const nextBtn = document.getElementById('nextModuleBtn');
        if (moduleIndex < courseData.length - 1) {
            nextBtn.textContent = (moduleIndex + 2) + '. ' + courseData[moduleIndex + 1].name + ' ▶';
            nextBtn.onclick = (e) => {
                e.preventDefault();
                showLessons(moduleIndex + 1);
            };
            nextBtn.style.display = 'inline-block';
        } else {
            nextBtn.style.display = 'none';
        }
    }

    function showModules() {
        currentModuleIndex = -1;
        document.getElementById('modulesView').style.display = 'block';
        document.getElementById('lessonsView').style.display = 'none';

        // Reset breadcrumb
        const bcHtml =
            '<a href="/user/dashboard">Dashboard</a>' +
            '<span class="breadcrumb-sep">›</span>' +
            '<a href="/learn">My courses</a>' +
            '<span class="breadcrumb-sep">›</span>' +
            '<span class="current" id="bcCourseName">BC-JAVA-APJ_2.1</span>';

        document.getElementById('mainBreadcrumb').innerHTML = bcHtml;
        document.getElementById('pageMainTitle').textContent = 'BC-JAVA-APJ_2.1';
    }

    document.addEventListener('DOMContentLoaded', () => {
        renderModules();
    });
</script>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
