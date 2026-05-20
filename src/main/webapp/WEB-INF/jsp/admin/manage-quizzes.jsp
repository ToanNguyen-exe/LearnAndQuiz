<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Quiz - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <main class="admin-main">
    <div class="page-header" style="display:flex;align-items:center;justify-content:space-between">
        <div><h1>🧠 Quản lý Quiz</h1>
            <p>Tạo, chỉnh sửa và quản lý câu hỏi</p></div>
        <a href="/admin/quizzes/create" class="btn btn-primary">+ Tạo Quiz mới</a>
    </div>

    <c:if test="${not empty success}">
        <div class="alert alert-success">✅ ${success}</div>
    </c:if>

    <div class="table-wrapper">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Tiêu đề</th>
                <th>Danh mục</th>
                <th>Bài học</th>
                <th>Độ khó</th>
                <th>Thời gian</th>
                <th>Trạng thái</th>
                <th>Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="quiz" items="${quizzes}" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td><strong>${quiz.title}</strong></td>
                    <td>${quiz.category != null ? quiz.category.name : '—'}</td>
                    <td>${quiz.material != null ? quiz.material.title : '—'}</td>
                    <td><span class="badge difficulty-badge difficulty-${quiz.difficulty}">${quiz.difficulty}</span>
                    </td>
                    <td>${quiz.timeLimit} phút</td>
                    <td>
                        <c:choose>
                            <c:when test="${quiz.status == 'published'}"><span
                                    class="badge status-active">✓ Đã xuất bản</span></c:when>
                            <c:otherwise><span class="badge status-doing">Draft</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <div class="action-buttons">
                            <a href="/admin/quizzes/${quiz.id}/questions" class="btn btn-sm btn-primary">Câu hỏi</a>
                            <a href="/admin/quizzes/${quiz.id}/edit" class="btn btn-sm btn-secondary">Sửa</a>
                            <c:choose>
                                <c:when test="${quiz.status == 'published'}">
                                    <form action="/admin/quizzes/${quiz.id}/unpublish" method="post"
                                          style="display:inline">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <button class="btn btn-sm btn-warning">Gỡ xuất bản</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <form action="/admin/quizzes/${quiz.id}/publish" method="post"
                                          style="display:inline">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <button class="btn btn-sm btn-success">Xuất bản</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                            <button type="button" class="btn btn-sm btn-danger"
                                    onclick="openDeleteModal(${quiz.id}, '${quiz.title}')">Xóa
                            </button>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
    </main>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
<div id="deleteModal"
     style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:999;align-items:center;justify-content:center;">
    <div style="background:white;border-radius:16px;padding:2rem;max-width:400px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.3);">
        <h3 style="font-size:1.1rem;font-weight:700;margin-bottom:0.75rem">Xác nhận xóa</h3>
        <p style="color:#64748b;font-size:0.9rem;margin-bottom:1.5rem">
            Bạn có chắc muốn xóa quiz <strong id="deleteName"></strong>? Hành động này không thể hoàn tác.
        </p>
        <div style="display:flex;gap:0.75rem;justify-content:flex-end">
            <button type="button" class="btn btn-secondary"
                    onclick="document.getElementById('deleteModal').style.display='none'">
                Hủy
            </button>
            <form id="deleteForm" method="post" style="display:inline">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="btn btn-danger">Xóa</button>
            </form>
        </div>
    </div>
</div>

<script>
    function openDeleteModal(id, name) {
        document.getElementById('deleteName').textContent = name;
        document.getElementById('deleteForm').action = '/admin/quizzes/' + id + '/delete';
        document.getElementById('deleteModal').style.display = 'flex';
    }
</script>
</body>
</html>
