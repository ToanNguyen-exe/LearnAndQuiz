<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Không có quyền - LearnAndQuiz</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="container">
    <div class="empty-state">
        <span class="empty-state-icon">🔒</span>
        <h2>Không có quyền truy cập</h2>
        <p>${errorMessage}</p>
        <a href="/user/dashboard" class="btn btn-primary">Về trang chủ</a>
    </div>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
