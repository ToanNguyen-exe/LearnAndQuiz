<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đặt lại mật khẩu - QuizApp</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body class="auth-page">
<div class="auth-container">
    <div class="auth-card">
        <h1 class="auth-title">🔑 QuizApp</h1>
        <h2>Đặt lại mật khẩu</h2>

        <form action="/auth/reset-password" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <input type="hidden" name="token" value="${token}">

            <div class="form-group">
                <label for="password">Mật khẩu mới</label>
                <input type="password" id="password" name="password" placeholder="Nhập mật khẩu mới" required autofocus>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Cập nhật mật khẩu</button>
        </form>

        <p class="auth-link"><a href="/auth/login">← Quay lại đăng nhập</a></p>
    </div>
</div>
</body>
</html>
