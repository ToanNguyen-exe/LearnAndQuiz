<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <main class="admin-main">
        <div class="page-header">
            <h1>⚙️ Trang chủ Admin</h1>
            <p>Tổng quan hệ thống LearnAndQuiz</p>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-card-icon stat-icon-purple">👥</div>
                <div>
                    <div class="stat-card-num">${totalUsers}</div>
                    <div class="stat-card-label">Người dùng</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-card-icon stat-icon-blue">📚</div>
                <div>
                    <div class="stat-card-num">${totalMaterials}</div>
                    <div class="stat-card-label">Bài học</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-card-icon stat-icon-green">🧠</div>
                <div>
                    <div class="stat-card-num">${totalQuizzes}</div>
                    <div class="stat-card-label">Quiz</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-card-icon stat-icon-orange">📊</div>
                <div>
                    <div class="stat-card-num">${totalSessions}</div>
                    <div class="stat-card-label">Lượt làm bài</div>
                </div>
            </div>
        </div>

        <div class="section-header"><h2>📋 Kết quả gần đây</h2></div>
        <c:choose>
            <c:when test="${empty recentResults}">
                <div class="empty-state"><span class="empty-state-icon">📭</span><p>Chưa có kết quả nào.</p></div>
            </c:when>
            <c:otherwise>
                <div class="table-wrapper">
                    <table class="table">
                        <thead><tr><th>#</th><th>Người dùng</th><th>Quiz</th><th>Điểm</th><th>Đúng/Tổng</th><th>Thời gian</th></tr></thead>
                        <tbody>
                            <c:forEach var="r" items="${recentResults}" varStatus="st">
                                <c:if test="${st.index < 10}">
                                <tr>
                                    <td>${st.index + 1}</td>
                                    <td><strong>${r.session.user.username}</strong></td>
                                    <td>${r.session.quiz.title}</td>
                                    <td><strong style="color:var(--primary)">${r.score}</strong></td>
                                    <td>${r.correctAnswers}/${r.totalQuestions}</td>
                                    <td style="font-size:0.8rem;color:var(--text-muted)">${r.completedAt}</td>
                                </tr>
                                </c:if>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
                <div style="margin-top:0.75rem"><a href="/admin/results" class="btn btn-outline btn-sm">Xem tất cả →</a></div>
            </c:otherwise>
        </c:choose>
    </main>

</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
