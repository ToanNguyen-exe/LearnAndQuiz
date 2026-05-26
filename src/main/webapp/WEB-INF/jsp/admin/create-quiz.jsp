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
                    <input id="title" type="text" name="title" class="form-control" placeholder="Ví dụ: Quiz Java Core cơ bản" required>
                </div>

                <div class="form-group">
                    <label class="quiz-create-label" for="description">Mô tả</label>
                    <textarea id="description" name="description" class="form-control" rows="4" placeholder="Mô tả ngắn gọn nội dung và mục tiêu của quiz"></textarea>
                </div>
            </div>

            <div class="quiz-create-grid">
                <div class="form-group">
                    <label class="quiz-create-label" for="categoryId">Danh mục <span>*</span></label>
                    <select id="categoryId" name="categoryId" class="form-control" required>
                        <option value="">Chọn danh mục</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}">${cat.name}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-group">
                    <label class="quiz-create-label" for="materialId">Bài học</label>
                    <select id="materialId" name="materialId" class="form-control">
                        <option value="">Không gắn với bài cụ thể</option>
                        <c:forEach var="mat" items="${materials}">
                            <option value="${mat.id}">${mat.category != null ? mat.category.name : 'Chưa phân loại'} - ${mat.title}</option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="quiz-create-grid">
                <div class="form-group">
                    <label class="quiz-create-label" for="difficulty">Độ khó</label>
                    <select id="difficulty" name="difficulty" class="form-control">
                        <option value="easy" ${difficulty == 'easy' ? 'selected' : ''}>⭐ Dễ</option>
                        <option value="medium" ${difficulty == 'medium' ? 'selected' : ''}>⚡ Trung bình</option>
                        <option value="hard" ${difficulty == 'hard' ? 'selected' : ''}>🔥 Khó</option>
                    </select>
                </div>

                <div class="form-group quiz-time-field">
                    <label class="quiz-create-label" for="timeLimit">Thời gian làm bài <span>*</span></label>
                    <select id="timeLimit" name="timeLimit" class="form-control">
                        <option value="30" ${timeLimit == 30 ? 'selected' : ''}>30 phút</option>
                        <option value="45" ${timeLimit == 45 ? 'selected' : ''}>45 phút</option>
                        <option value="60" ${timeLimit == 60 ? 'selected' : ''}>60 phút</option>
                        <option value="75" ${timeLimit == 75 ? 'selected' : ''}>75 phút</option>
                        <option value="90" ${timeLimit == 90 ? 'selected' : ''}>90 phút</option>
                        <option value="105" ${timeLimit == 105 ? 'selected' : ''}>105 phút</option>
                        <option value="120" ${timeLimit == 120 ? 'selected' : ''}>120 phút</option>
                    </select>
                </div>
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
