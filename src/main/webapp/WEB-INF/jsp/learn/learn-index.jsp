<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tài liệu học - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="container">
    <div class="page-header">
        <h1>📚 Tài liệu học tập</h1>
        <p>Chọn chủ đề bạn muốn học và bắt đầu hành trình của mình</p>
    </div>

    <c:choose>
        <c:when test="${empty categories}">
            <div class="empty-state">
                <span class="empty-state-icon">📂</span>
                <p>Chưa có chủ đề nào. Hãy quay lại sau!</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="course-grid">
                <c:forEach var="cat" items="${categories}" varStatus="st">
                    <c:set var="thumbClass" value="thumb-cyan"/>
                    <c:if test="${st.index % 5 == 0}"><c:set var="thumbClass" value="thumb-blue"/></c:if>
                    <c:if test="${st.index % 5 == 1}"><c:set var="thumbClass" value="thumb-green"/></c:if>
                    <c:if test="${st.index % 5 == 2}"><c:set var="thumbClass" value="thumb-orange"/></c:if>
                    <c:if test="${st.index % 5 == 3}"><c:set var="thumbClass" value="thumb-pink"/></c:if>
                    <a href="/learn/category/${cat.id}" class="course-card">
                        <div class="course-card-thumb ${thumbClass}">
                            📖
                        </div>
                        <div class="course-card-body">
                            <div class="course-card-title">${cat.name}</div>
                            <div class="course-card-desc">
                                ${not empty cat.description ? cat.description : 'Khám phá các bài học trong chủ đề này.'}
                            </div>
                            <div class="course-card-meta">
                                <span class="course-card-count">📄 Bài đọc &amp; Video</span>
                                <span style="color:var(--primary);font-weight:600;font-size:0.8rem">Vào học →</span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
