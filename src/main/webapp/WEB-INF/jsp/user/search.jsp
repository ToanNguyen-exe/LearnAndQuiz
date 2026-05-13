<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tìm kiếm - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="container">
    <div class="page-header">
        <h1> Tìm kiếm bài học</h1>
    </div>

    <%-- SEARCH FORM --%>
    <div class="card" style="margin-bottom:1.5rem">
        <form action="/user/search" method="get" style="display:flex;gap:0.75rem;flex-wrap:wrap">
            <label class="input form-control" style="flex:1;min-width:200px;display:flex;align-items:center;gap:0.5rem">
                <svg class="h-[1em] opacity-50" style="height:1em;opacity:0.5;flex-shrink:0" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                    <g
                        stroke-linejoin="round"
                        stroke-linecap="round"
                        stroke-width="2.5"
                        fill="none"
                        stroke="currentColor"
                    >
                        <circle cx="11" cy="11" r="8"></circle>
                        <path d="m21 21-4.3-4.3"></path>
                    </g>
                </svg>
                <input type="search" name="keyword" required value="${keyword}" placeholder="Search" style="flex:1;border:0;outline:0;background:transparent;min-width:0" />
            </label>
            <select name="categoryId" class="form-control" style="width:200px">
                <option value="">Tất cả danh mục</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat.id}" ${selectedCategoryId == cat.id ? 'selected' : ''}>${cat.name}</option>
                </c:forEach>
            </select>
            <button type="submit" class="btn btn-primary">Tìm kiếm</button>
            <a href="/user/search" class="btn btn-secondary">Xóa</a>
        </form>
    </div>

    <%-- RESULTS --%>
    <c:if test="${not empty keyword}">
        <p style="color:var(--text-muted);margin-bottom:1rem;font-size:0.875rem">
            Kết quả cho "<strong>${keyword}</strong>": ${materials.size()} bài học
        </p>
    </c:if>

    <c:choose>
        <c:when test="${empty materials}">
            <div class="empty-state">
                <span class="empty-state-icon">🔍</span>
                <p>Không tìm thấy bài học nào phù hợp.</p>
                <a href="/learn" class="btn btn-outline" style="margin-top:1rem">Xem tất cả bài học</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="material-list-box">
                <c:forEach var="mat" items="${materials}" varStatus="st">
                    <a href="/learn/material/${mat.id}" class="material-list-item">
                        <div class="material-list-num">${st.index + 1}</div>
                        <div class="material-list-info">
                            <div class="material-list-title">${mat.title}</div>
                            <div class="material-list-meta">
                                <span class="type-badge type-${mat.type}">${mat.type}</span>
                                <c:if test="${not empty mat.category}">
                                    <span style="margin-left:0.5rem">${mat.category.name}</span>
                                </c:if>
                                <c:if test="${not empty mat.description}">
                                    <span style="margin-left:0.5rem;color:var(--text-muted)">— ${mat.description}</span>
                                </c:if>
                            </div>
                        </div>
                        <div class="material-list-arrow">›</div>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
