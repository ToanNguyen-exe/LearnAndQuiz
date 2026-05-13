<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
</body>
</html>
