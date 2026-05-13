<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý người dùng - Admin</title>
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
        <h1>👥 Quản lý Người dùng</h1>
    </div>

    <c:if test="${not empty message}">
        <div class="alert alert-success">${message}</div>
    </c:if>

    <table class="table">
        <thead>
        <tr>
            <th>#</th>
            <th>Username</th>
            <th>Họ tên</th>
            <th>Email</th>
            <th>Vai trò</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="user" items="${users}" varStatus="st">
            <tr>
                <td>${st.index + 1}</td>
                <td><strong>${user.username}</strong></td>
                <td>${user.fullName}</td>
                <td>${user.email}</td>
                <td><span class="role-badge role-${user.role}">${user.role}</span></td>
                <td>
                        <span class="status-badge ${user.isActive ? 'status-active' : 'status-inactive'}">
                                ${user.isActive ? 'Hoạt động' : 'Bị khóa'}
                        </span>
                </td>
                <td class="action-buttons">
                    <form action="/admin/users/${user.id}/toggle" method="post" style="display:inline">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <button type="submit" class="btn btn-sm btn-warning">
                                ${user.isActive ? 'Khóa' : 'Mở khóa'}
                        </button>
                    </form>
                    <c:if test="${user.role != 'admin'}">
                        <a href="/admin/users/${user.id}/materials" class="btn btn-sm btn-secondary">Khóa bài</a>
                        <form action="/admin/users/${user.id}/delete" method="post" style="display:inline"
                              onsubmit="return confirm('Xóa người dùng này?')">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                            <button type="submit" class="btn btn-sm btn-danger">Xóa</button>
                        </form>
                    </c:if>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
    </main>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
