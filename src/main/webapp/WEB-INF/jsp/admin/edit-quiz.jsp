<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa Quiz - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <div class="admin-main">
        <div class="breadcrumb">
        <a href="/admin/dashboard">Admin</a><span class="breadcrumb-sep">›</span>
        <a href="/admin/quizzes">Quiz</a><span class="breadcrumb-sep">›</span><span>Chỉnh sửa</span>
    </div>
    <div class="page-header"><h1>✏️ Chỉnh sửa Quiz</h1></div>
    <div class="card">
        <form action="/admin/quizzes/${quiz.id}/edit" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="form-group">
                <label>Tiêu đề *</label>
                <input type="text" name="title" class="form-control" value="${quiz.title}" required>
            </div>
            <div class="form-group">
                <label>Mô tả</label>
                <textarea name="description" class="form-control" rows="3">${quiz.description}</textarea>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Danh mục *</label>
                    <select name="categoryId" class="form-control" required>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${quiz.category != null && quiz.category.id == cat.id ? 'selected' : ''}>${cat.name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>Bài học</label>
                    <select name="materialId" class="form-control">
                        <option value="">Không gắn với bài cụ thể</option>
                        <c:forEach var="mat" items="${materials}">
                            <option value="${mat.id}" ${quiz.material != null && quiz.material.id == mat.id ? 'selected' : ''}>
                                ${mat.category != null ? mat.category.name : 'Chưa phân loại'} - ${mat.title}
                            </option>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Loại bài học</label>
                    <select name="activityType" class="form-control">
                        <option value="practice" ${quiz.activityType == 'practice' ? 'selected' : ''}>🛠 Thực hành</option>
                        <option value="exercise" ${quiz.activityType == 'exercise' ? 'selected' : ''}>✍ Bài tập</option>
                        <option value="quiz"     ${quiz.activityType == 'quiz'     ? 'selected' : ''}>❓ Quiz</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Độ khó</label>
                    <select name="difficulty" class="form-control">
                        <option value="easy"   ${quiz.difficulty == 'easy'   ? 'selected' : ''}>⭐ Dễ</option>
                        <option value="medium" ${quiz.difficulty == 'medium' ? 'selected' : ''}>⚡ Trung bình</option>
                        <option value="hard"   ${quiz.difficulty == 'hard'   ? 'selected' : ''}>🔥 Khó</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Thời gian làm bài (phút)</label>
                    <input type="number" name="timeLimit" class="form-control" value="${quiz.timeLimit}" min="1" max="180" required>
                    <c:if test="${not empty errors.timeLimit}"><div class="error-message">${errors.timeLimit}</div></c:if>
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
                <a href="/admin/quizzes" class="btn btn-secondary">Hủy</a>
            </div>
        </form>
    </div>
    </div>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
