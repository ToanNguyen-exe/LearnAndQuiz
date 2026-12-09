<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Khóa bài học - Admin</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <div class="admin-main">
        <div class="container" style="max-width:1200px">
    <div class="page-header" style="display:flex;align-items:center;justify-content:space-between">
        <div>
            <h1>Khóa bài học</h1>
            <p>Tài khoản: <strong>${user.username}</strong> - ${user.fullName}</p>
        </div>
        <a href="/admin/users" class="btn btn-secondary">← Quay lại người dùng</a>
    </div>

    <c:if test="${not empty message}">
        <div class="alert alert-success">${message}</div>
    </c:if>

    <div class="table-wrapper">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Tiêu đề</th>
                <th>Danh mục</th>
                <th>Loại</th>
                <th>Trạng thái</th>
                <th>Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="mat" items="${materials}" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td>
                        <strong>${mat.title}</strong>
                        <c:if test="${not empty mat.description}">
                            <br><span style="font-size:0.775rem;color:var(--text-muted)">${mat.description}</span>
                        </c:if>
                    </td>
                    <td>${mat.category != null ? mat.category.name : '—'}</td>
                    <td>
                        <span class="badge type-badge type-${mat.type != null ? mat.type : 'unknown'}">
                            <c:choose>
                                <c:when test="${mat.type == 'pdf'}">PDF</c:when>
                                <c:when test="${mat.type == 'video'}">Video</c:when>
                                <c:when test="${mat.type == 'image'}">Ảnh</c:when>
                                <c:when test="${mat.type == 'text'}">Văn bản</c:when>
                                <c:when test="${mat.type == 'office'}">Office</c:when>
                                <c:otherwise>File</c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${lockedMaterialIds.contains(mat.id)}">
                                <span class="status-badge status-inactive">Bị khóa</span>
                            </c:when>
                            <c:otherwise>
                                <span class="status-badge status-active">Đang mở</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td class="action-buttons">
                        <c:choose>
                            <c:when test="${lockedMaterialIds.contains(mat.id)}">
                                <form action="/admin/users/${user.id}/materials/${mat.id}/unlock" method="post" style="display:inline">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    <button type="submit" class="btn btn-sm btn-primary">Mở khóa</button>
                                </form>
                            </c:when>
                            <c:otherwise>
                                <form action="/admin/users/${user.id}/materials/${mat.id}/lock" method="post" style="display:inline">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                    <button type="submit" class="btn btn-sm btn-warning">Khóa</button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
