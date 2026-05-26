<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tạo Quiz - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <div class="admin-main">
        <div class="quiz-create-hero">
        <div class="quiz-create-hero__icon">📝</div>
        <div>
            <h1>Tạo quiz mới</h1>
            <p>Tạo bài quiz với tiêu đề, danh mục, độ khó và thời gian làm bài.</p>
        </div>
    </div>
    <c:if test="${not empty error}"><div class="alert alert-error">${error}</div></c:if>

    <div class="card card-quiz card-quiz-create" style="animation: fadeIn 0.4s ease-out;">
        <form action="/admin/quizzes/create" method="post" class="quiz-create-form">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="quiz-create-section">
                <div class="quiz-create-section__header">
                    <h2>Thông tin quiz</h2>
                    <span>Bắt buộc</span>
                </div>

                <div class="form-group">
                    <label class="quiz-create-label" for="title">Tiêu đề quiz <span>*</span></label>
                    <input id="title" type="text" name="title" class="form-control" value="${not empty quiz.title ? quiz.title : title}" placeholder="Ví dụ: Quiz Java Core cơ bản" required>
                    <c:if test="${not empty errors.title}"><div class="error-message">${errors.title}</div></c:if>
                </div>

                <div class="form-group">
                    <label class="quiz-create-label" for="description">Mô tả</label>
                    <textarea id="description" name="description" class="form-control" rows="4" placeholder="Mô tả ngắn gọn nội dung và mục tiêu của quiz">${not empty quiz.description ? quiz.description : description}</textarea>
                </div>
            </div>

            <div class="quiz-create-grid">
                <div class="form-group">
                    <label class="quiz-create-label" for="categoryId">Danh mục <span>*</span></label>
                    <select id="categoryId" name="categoryId" class="form-control" required>
                        <option value="">Chọn danh mục</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${(not empty categoryId && categoryId == cat.id) || (quiz.category != null && quiz.category.id == cat.id) ? 'selected' : ''}>${cat.name}</option>
                        </c:forEach>
                    </select>
                    <c:if test="${not empty errors.categoryId}"><div class="error-message">${errors.categoryId}</div></c:if>
                </div>

                <div class="form-group">
                    <label class="quiz-create-label" for="materialId">Bài học</label>
                    <select id="materialId" name="materialId" class="form-control">
                        <option value="">Không gắn với bài cụ thể</option>
                        <c:forEach var="mat" items="${materials}">
                            <option value="${mat.id}" ${(not empty materialId && materialId == mat.id) || (quiz.material != null && quiz.material.id == mat.id) ? 'selected' : ''}>${mat.category != null ? mat.category.name : 'Chưa phân loại'} - ${mat.title}</option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="quiz-create-grid">
                <div class="form-group">
                    <label class="quiz-create-label" for="activityType">Loại bài học</label>
                    <select id="activityType" name="activityType" class="form-control">
                        <option value="practice" ${(quiz.activityType == 'practice' || activityType == 'practice') ? 'selected' : ''}>🛠 Thực hành</option>
                        <option value="exercise" ${(quiz.activityType == 'exercise' || activityType == 'exercise') ? 'selected' : ''}>✍ Bài tập</option>
                        <option value="quiz" ${(quiz.activityType == 'quiz' || activityType == 'quiz' || empty quiz.activityType) ? 'selected' : ''}>❓ Quiz</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="quiz-create-label" for="difficulty">Độ khó</label>
                    <select id="difficulty" name="difficulty" class="form-control">
                        <option value="easy" ${(quiz.difficulty == 'easy' || difficulty == 'easy') ? 'selected' : ''}>⭐ Dễ</option>
                        <option value="medium" ${(quiz.difficulty == 'medium' || difficulty == 'medium' || empty quiz.difficulty) ? 'selected' : ''}>⚡ Trung bình</option>
                        <option value="hard" ${(quiz.difficulty == 'hard' || difficulty == 'hard') ? 'selected' : ''}>🔥 Khó</option>
                    </select>
                </div>
            </div>

            <div class="form-group quiz-time-field">
                <label class="quiz-create-label" for="timeLimit">Thời gian làm bài (phút) <span>*</span></label>
                <input type="number" id="timeLimit" name="timeLimit" class="form-control" value="${not empty quiz.timeLimit ? quiz.timeLimit : (not empty timeLimit ? timeLimit : 30)}" min="1" max="180">
                <c:if test="${not empty errors.timeLimit}"><div class="error-message">${errors.timeLimit}</div></c:if>
            </div>

            <div class="quiz-create-actions">
                <button type="submit" class="btn btn-primary btn-primary-lg">Tạo quiz</button>
                <a href="/admin/quizzes" class="btn btn-secondary">Hủy</a>
            </div>
        </form>
    </div>
    </div>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
