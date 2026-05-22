<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập - QuizApp</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body class="auth-page">
<div class="auth-container">
    <div class="auth-card">
        <h1 class="auth-title">📚 QuizApp</h1>
        <h2>Đăng nhập</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>
        <c:if test="${not empty success}">
            <div class="alert alert-success">${success}</div>
        </c:if>

        <form action="/auth/login" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="form-group">
                <label for="username">Tên đăng nhập hoặc Email</label>
                <input type="text" id="username" name="username"
                       placeholder="Nhập tên đăng nhập hoặc email" required autofocus>
            </div>

            <div class="form-group">
                <label for="password">Mật khẩu</label>
                <input type="password" id="password" name="password"
                       placeholder="Nhập mật khẩu" required>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Đăng nhập</button>
        </form>

        <p class="auth-link"><a href="/auth/forgot-password">Quên mật khẩu?</a></p>
        <p class="auth-link">Chưa có tài khoản? <a href="/auth/register">Đăng ký ngay</a></p>
    </div>
</div>
</body>
</html>
