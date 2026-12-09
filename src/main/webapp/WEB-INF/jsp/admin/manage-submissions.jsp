<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bài nộp - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <main class="admin-main">
        <div class="page-header">
            <h1>📨 Bài nộp của người dùng</h1>
            <p>Theo dõi người dùng đã nộp bài nào và thời gian nộp.</p>
        </div>

        <div class="table-wrapper">
            <table class="table">
                <thead>
                <tr>
                    <th>#</th>
                    <th>Người dùng</th>
                    <th>Bài học</th>
                    <th>Loại</th>
                    <th>Đường dẫn bài làm</th>
                    <th>Thời gian nộp</th>
                    <th>Đánh giá của admin</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty submissions}">
                        <tr><td colspan="7" style="text-align:center;color:var(--text-muted)">Chưa có bài nộp nào.</td></tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="submission" items="${submissions}" varStatus="st">
                            <tr>
                                <td>${st.index + 1}</td>
                                <td>${submission.user.username}</td>
                                <td>
                                    <a href="/learn/material/${submission.material.id}" target="_blank">${submission.material.title}</a>
                                </td>
                                <td>${submission.material.type}</td>
                                <td>
                                    <a href="${submission.submissionUrl}" target="_blank" rel="noopener">Mở bài làm</a>
                                </td>
                                <td>
                                    <fmt:parseDate value="${submission.submittedAt}" pattern="yyyy-MM-dd'T'HH:mm:ss" var="submittedDate" type="both"/>
                                    <fmt:formatDate value="${submittedDate}" pattern="dd/MM/yyyy HH:mm"/>
                                </td>
                                <td style="min-width: 320px;">
                                    <form action="/admin/submissions/${submission.id}/evaluate" method="post">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <textarea name="feedback" rows="3" class="form-control" placeholder="Chỉ ra lỗi sai, góp ý cải thiện..." style="width:100%; margin-bottom:0.5rem;">${submission.feedback}</textarea>
                                        <button type="submit" class="btn btn-sm btn-primary">Lưu đánh giá</button>
                                        <c:if test="${not empty submission.gradedAt}">
                                            <div style="font-size:12px;color:#64748b;margin-top:0.35rem;">Đã đánh giá lúc: ${submission.gradedAt}</div>
                                        </c:if>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
                </tbody>
            </table>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
