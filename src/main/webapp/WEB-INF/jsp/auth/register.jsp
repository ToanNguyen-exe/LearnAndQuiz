<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký - QuizApp</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body class="auth-page">
<div class="auth-container">
    <div class="auth-card">
        <h1 class="auth-title">📚 QuizApp</h1>
        <h2>Đăng ký tài khoản</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <form:form action="/auth/register" method="post" modelAttribute="userDTO">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="form-group">
                <label>Tên đăng nhập *</label>
                <form:input path="username" placeholder="Từ 3-50 ký tự" cssClass="form-control"/>
                <form:errors path="username" cssClass="field-error"/>
            </div>

            <div class="form-group">
                <label>Email *</label>
                <form:input path="email" type="email" placeholder="email@example.com" cssClass="form-control"/>
                <form:errors path="email" cssClass="field-error"/>
            </div>

            <div class="form-group">
                <label>Họ và tên</label>
                <form:input path="fullName" placeholder="Nguyễn Văn A" cssClass="form-control"/>
            </div>

            <div class="form-group">
                <label>Mật khẩu *</label>
                <form:password path="password" placeholder="Tối thiểu 6 ký tự" cssClass="form-control"/>
                <form:errors path="password" cssClass="field-error"/>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Đăng ký</button>
        </form:form>

        <p class="auth-link">Đã có tài khoản? <a href="/auth/login">Đăng nhập</a></p>
    </div>
</div>
</body>
</html>
