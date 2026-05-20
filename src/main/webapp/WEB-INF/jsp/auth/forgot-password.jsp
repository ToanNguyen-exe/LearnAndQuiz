<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quên mật khẩu - QuizApp</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body class="auth-page">
<div class="auth-container">
    <div class="auth-card">
        <h1 class="auth-title">🔐 QuizApp</h1>
        <h2>Quên mật khẩu</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>
        <c:if test="${not empty success}">
            <div class="alert alert-success">${success}</div>
        </c:if>

        <form action="/auth/forgot-password" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" placeholder="Nhập email đã đăng ký" required autofocus>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Gửi yêu cầu đặt lại mật khẩu</button>
        </form>

        <p class="auth-link"><a href="/auth/login">← Quay lại đăng nhập</a></p>
    </div>
</div>
</body>
</html>
