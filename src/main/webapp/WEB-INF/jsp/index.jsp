<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>

<!DOCTYPE html>
<html>
<head>
    <title>Quiz Online</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
</head>
<body>
<div style="text-align:center; margin-top:80px;">
    <h1>Chào mừng đến với Quiz Online</h1>
    <p>Hệ thống thi trắc nghiệm trực tuyến</p>
    <c:choose>
        <c:when test="${pageContext.request.userPrincipal != null}">
            <p>Xin chào, <strong>${pageContext.request.userPrincipal.name}</strong></p>
            <a href="${pageContext.request.contextPath}/user/dashboard">Vào Dashboard</a>
        </c:when>
        <c:otherwise>
            <a href="${pageContext.request.contextPath}/login">Đăng nhập</a> |
            <a href="${pageContext.request.contextPath}/register">Đăng ký</a>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>