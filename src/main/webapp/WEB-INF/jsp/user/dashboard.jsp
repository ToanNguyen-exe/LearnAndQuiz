<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="container">

    <%-- HERO --%>
    <div class="dashboard-hero">
        <div class="hero-content">
            <div class="hero-greeting">
                Xin chào, ${currentUser.fullName != null && !currentUser.fullName.isEmpty() ? currentUser.fullName : currentUser.username}! 👋
            </div>
            <div class="hero-sub">Hôm nay bạn muốn học gì?</div>
            <div class="hero-stats">
                <div class="hero-stat">
                    <div class="hero-stat-num">${quizzes.size()}</div>
                    <div class="hero-stat-label">Quiz có sẵn</div>
                </div>
                <div class="hero-stat">
                    <div class="hero-stat-num">${sessions.size()}</div>
                    <div class="hero-stat-label">Lượt đã làm</div>
                </div>
            </div>
        </div>
    </div>

    <c:if test="${not empty message}">
        <div class="alert alert-success">✅ ${message}</div>
    </c:if>

    <%-- ===== SECTION 1: TÀI LIỆU HỌC ===== --%>
    <div class="section-header">
        <h2>📚 Tài liệu học tập</h2>
        <a href="/learn" class="btn btn-outline btn-sm">Xem tất cả →</a>
    </div>

    <c:choose>
        <c:when test="${empty categories}">
            <div class="empty-state" style="margin-bottom:2rem">
                <span class="empty-state-icon">📂</span>
                <p>Chưa có tài liệu nào. Hãy quay lại sau!</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="course-grid" style="margin-bottom:2.5rem">
                <c:set var="thumbClasses" value="thumb-blue,thumb-green,thumb-orange,thumb-pink,thumb-cyan"/>
                <c:forEach var="cat" items="${categories}" varStatus="st">
                    <c:set var="thumbIdx" value="${st.index % 5}"/>
                    <c:set var="thumbClass" value="thumb-cyan"/>
                    <c:if test="${thumbIdx == 0}"><c:set var="thumbClass" value="thumb-blue"/></c:if>
                    <c:if test="${thumbIdx == 1}"><c:set var="thumbClass" value="thumb-green"/></c:if>
                    <c:if test="${thumbIdx == 2}"><c:set var="thumbClass" value="thumb-orange"/></c:if>
                    <c:if test="${thumbIdx == 3}"><c:set var="thumbClass" value="thumb-pink"/></c:if>
                    <a href="/learn/category/${cat.id}" class="course-card">
                        <div class="course-card-thumb ${thumbClass}">
                            📖
                        </div>
                        <div class="course-card-body">
                            <div class="course-card-title">${cat.name}</div>
                            <div class="course-card-desc">
                                ${not empty cat.description ? cat.description : 'Khám phá các bài học trong chủ đề này'}
                            </div>
                            <div class="course-card-meta">
                                <span class="course-card-count">📄 Xem bài học</span>
                                <span style="color:var(--primary);font-weight:600;font-size:0.8rem">Vào học →</span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

    <%-- ===== SECTION 2: QUIZ ===== --%>
    <div class="section-header">
        <h2>🧠 Kiểm tra kiến thức</h2>
        <span class="section-badge">${quizzes.size()} quiz</span>
    </div>

    <c:choose>
        <c:when test="${empty quizzes}">
            <div class="empty-state" style="margin-bottom:2rem">
                <span class="empty-state-icon">📝</span>
                <p>Chưa có quiz nào được xuất bản.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="quiz-grid">
                <c:forEach var="quiz" items="${quizzes}">
                    <div class="quiz-card">
                        <div class="quiz-card-top">
                            <span class="badge difficulty-badge difficulty-${quiz.difficulty}">
                                <c:choose>
                                    <c:when test="${quiz.difficulty == 'easy'}">⭐ Dễ</c:when>
                                    <c:when test="${quiz.difficulty == 'hard'}">🔥 Khó</c:when>
                                    <c:otherwise>⚡ Trung bình</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <h3>${quiz.title}</h3>
                        <p>${not empty quiz.description ? quiz.description : 'Kiểm tra kiến thức của bạn với bài quiz này.'}</p>
                        <div class="quiz-meta">
                            <span>⏱ ${quiz.timeLimit} phút</span>
                            <span>📝 ${quiz.questions.size()} câu hỏi</span>
                        </div>
                        <a href="/user/quiz/${quiz.id}/start" class="btn btn-primary">Làm bài ngay</a>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

    <%-- ===== LỊCH SỬ ===== --%>
    <div class="section-header" style="margin-top:2.5rem">
        <h2>📊 Lịch sử làm bài</h2>
    </div>

    <c:choose>
        <c:when test="${empty sessions}">
            <div class="empty-state">
                <span class="empty-state-icon">🕐</span>
                <p>Bạn chưa làm bài quiz nào. Hãy thử một bài ở trên!</p>
            </div>

        </c:when>
        <c:otherwise>
            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Tên Quiz</th>
                            <th>Trạng thái</th>
                            <th>Thời gian bắt đầu</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="session" items="${sessions}" varStatus="st">
                            <tr>
                                <td style="color:var(--text-muted)">${st.index + 1}</td>
                                <td><strong>${session.quiz.title}</strong></td>
                                <td>
                                    <span class="badge status-${session.status}">
                                        <c:choose>
                                            <c:when test="${session.status == 'submitted'}">✅ Đã nộp</c:when>
                                            <c:when test="${session.status == 'timeout'}">⏰ Hết giờ</c:when>
                                            <c:otherwise>🔄 Đang làm</c:otherwise>
                                        </c:choose>
                                    </span>
                                </td>
                                <td style="color:var(--text-muted);font-size:0.825rem">${session.startedAt}</td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>

</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
