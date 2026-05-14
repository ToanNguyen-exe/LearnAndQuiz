<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kết quả - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <main class="admin-main">
    <div class="page-header"><h1>📊 Kết quả làm bài</h1><p>Theo dõi điểm số và tiến độ của người dùng</p></div>
    <c:choose>
        <c:when test="${empty results}">
            <div class="empty-state"><span class="empty-state-icon">📭</span><p>Chưa có kết quả nào.</p></div>
        </c:when>
        <c:otherwise>
                <div class="section-header"><h2>Thống kê theo Quiz</h2></div>
            <section class="table-wrapper" style="margin-bottom:1.25rem">
                <table class="table">
                    <thead><tr><th>#</th><th>Quiz</th><th>Lượt làm</th><th>Điểm TB</th><th>Cao nhất</th><th>Thấp nhất</th></tr></thead>
                    <tbody>
                        <c:forEach var="stat" items="${quizStats}" varStatus="st">
                            <tr>
                                <td>${st.index + 1}</td>
                                <td><strong>${stat.title}</strong></td>
                                <td>${stat.attemptCount}</td>
                                <td><strong><fmt:formatNumber value="${stat.avgScore}" maxFractionDigits="2" minFractionDigits="2"/></strong></td>
                                <td>${stat.maxScore}</td>
                                <td>${stat.minScore}</td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </section>

                <div class="section-header"><h2>Thống kê theo Người dùng</h2></div>
            <section class="table-wrapper" style="margin-bottom:1.25rem">
                <table class="table">
                    <thead><tr><th>#</th><th>Người dùng</th><th>Tổng lượt làm</th><th>Điểm TB</th><th>Cao nhất</th><th>Thấp nhất</th><th>Chi tiết</th></tr></thead>
                    <tbody>
                        <c:forEach var="stat" items="${userStats}" varStatus="st">
                            <tr class="user-stat-row">
                                <td>${st.index + 1}</td>
                                <td><strong>${stat.username}</strong><br><span style="font-size:0.775rem;color:var(--text-muted)">${stat.fullName}</span></td>
                                <td>${stat.attemptCount}</td>
                                <td><strong><fmt:formatNumber value="${stat.avgScore}" maxFractionDigits="2" minFractionDigits="2"/></strong></td>
                                <td>${stat.maxScore}</td>
                                <td>${stat.minScore}</td>
                                <td><button class="toggle-detail-btn" onclick="toggleDetails(${stat.userId})">Xem quiz</button></td>
                            </tr>
                            <tr id="details-${stat.userId}" style="display:none; background-color: #f8f9fa;">
                                <td colspan="7">
                                    <div style="padding: 10px 20px;">
                                        <h4 style="margin-top:0">Chi tiết bài làm theo Quiz của ${stat.username}</h4>
                                        <table class="table" style="background: white; border: 1px solid #dee2e6;">
                                            <thead><tr><th>Tên Quiz</th><th>Lượt làm</th><th>Điểm TB</th><th>Cao nhất</th><th>Thấp nhất</th></tr></thead>
                                            <tbody>
                                                <c:forEach var="qStat" items="${stat.quizAttempts}">
                                                    <tr>
                                                        <td>${qStat.quizTitle}</td>
                                                        <td>${qStat.attemptCount}</td>
                                                        <td><fmt:formatNumber value="${qStat.avgScore}" maxFractionDigits="2" minFractionDigits="2"/></td>
                                                        <td>${qStat.maxScore}</td>
                                                        <td>${qStat.minScore}</td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </section>

            <div class="section-header"><h2>Chi tiết kết quả</h2></div>
            <div class="table-wrapper">
                <table class="table">
                    <thead><tr><th>#</th><th>Người dùng</th><th>Quiz</th><th>Điểm</th><th>Đúng/Tổng</th><th>Thời gian hoàn thành</th></tr></thead>
                    <tbody>
                        <c:forEach var="r" items="${results}" varStatus="st">
                            <tr>
                                <td>${st.index + 1}</td>
                                <td><strong>${r.session.user.username}</strong><br><span style="font-size:0.775rem;color:var(--text-muted)">${r.session.user.fullName}</span></td>
                                <td>${r.session.quiz.title}</td>
                                <td>
                                    <strong style="font-size:1.05rem;color:${r.score >= 5 ? 'var(--success)' : 'var(--danger)'}">${r.score}</strong>
                                    <span style="color:var(--text-muted);font-size:0.8rem">/10</span>
                                </td>
                                <td>${r.correctAnswers} / ${r.totalQuestions}</td>
                                <td style="font-size:0.8rem;color:var(--text-muted)">${r.completedAt}</td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
    </main>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
<script>
    function toggleDetails(userId) {
        const row = document.getElementById('details-' + userId);
        if (!row) return;
        row.style.display = row.style.display === 'none' ? 'table-row' : 'none';
    }
</script>
</body>
</html>
