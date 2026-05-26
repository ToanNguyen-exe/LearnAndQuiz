<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Bài học - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
    <style>
        .sortable-ghost { opacity: 0.4; background: var(--primary-light) !important; }
        .drag-handle { cursor: grab; color: var(--text-hint); padding-right: 0.5rem; }
        .drag-handle:active { cursor: grabbing; }
        .category-group { margin-bottom: 2.5rem; background: white; border-radius: 12px; padding: 1.5rem; border: 1px solid var(--border); }
        .category-title { font-size: 1.1rem; font-weight: 700; margin-bottom: 1.25rem; color: var(--primary); display: flex; align-items: center; justify-content: space-between; }
    </style>
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <main class="admin-main">
    <div class="page-header" style="display:flex;align-items:center;justify-content:space-between">
        <div><h1>📚 Quản lý Bài học</h1>
            <p>Tạo, chỉnh sửa và xóa tài liệu học tập</p></div>
        <a href="/admin/materials/create" class="btn btn-primary">+ Tạo bài học mới</a>
    </div>
    <c:if test="${not empty success}">
        <div class="alert alert-success">✅ ${success}</div>
    </c:if>

    <div class="table-wrapper" style="margin-bottom:2rem">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Thứ tự</th>
                <th>Tiêu đề</th>
                <th>Danh mục</th>
                <th>Loại</th>
                <th>Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="mat" items="${materials}" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td>
                        <form action="/admin/materials/${mat.id}/sort-order" method="post" style="display:flex;align-items:center;gap:0.4rem;margin:0">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                            <input type="number" name="sortOrder" value="${mat.sortOrder != null ? mat.sortOrder : 0}" min="0"
                                   style="width:70px;padding:0.3rem 0.45rem;border:1px solid var(--border);border-radius:6px">
                            <button type="submit" class="btn btn-sm btn-secondary">Lưu</button>
                        </form>
                    </td>
                    <td><strong>${mat.title}</strong><br><span
                            style="font-size:0.775rem;color:var(--text-muted)">${mat.description}</span></td>
                    <td>${mat.category != null ? mat.category.name : '—'}</td>
                    <td>
                            <span class="badge type-badge type-${mat.type != null ? mat.type : 'unknown'}">
                                <c:choose>
                                    <c:when test="${mat.type == 'pdf'}">📄 PDF</c:when>
                                    <c:when test="${mat.type == 'video'}">🎬 Video</c:when>
                                    <c:when test="${mat.type == 'video_link'}">📺 Video (Link)</c:when>
                                    <c:when test="${mat.type == 'practice'}">🛠️ Thực hành</c:when>
                                    <c:when test="${mat.type == 'exercise'}">📝 Luyện tập</c:when>
                                    <c:when test="${mat.type == 'image'}">🖼️ Ảnh</c:when>
                                    <c:when test="${mat.type == 'text'}">📝 Văn bản</c:when>
                                    <c:when test="${mat.type == 'office'}">📎 Office</c:when>
                                    <c:otherwise>📁 File</c:otherwise>
                                </c:choose>
                            </span>
                    </td>
                    <td>
                        <div class="action-buttons">
                            <a href="/learn/material/${mat.id}" class="btn btn-sm btn-secondary" target="_blank">Xem</a>
                            <a href="/admin/materials/${mat.id}/edit" class="btn btn-sm btn-primary">Sửa</a>
                            <button type="button" class="btn btn-sm btn-danger"
                                    onclick="openDeleteModal(${mat.id}, '${mat.title}')">Xóa
                            </button>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>

    <c:forEach var="category" items="${categoryActivities}">
        <section class="category-group">
            <div class="category-title">
                <span>${category.name}</span>
                <button type="submit" form="sortForm-${category.id}" class="btn btn-sm btn-primary">Lưu thứ tự</button>
            </div>
            <form id="sortForm-${category.id}" action="/admin/activities/reorder" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <table class="table">
                    <tbody class="sortable-list">
                    <c:forEach var="activity" items="${category.activities}" varStatus="st">
                        <tr>
                            <td style="width:64px"><span class="drag-handle">☰</span>${st.index + 1}</td>
                            <td>
                                <input type="hidden" name="activityKeys" value="${activity.key}">
                                <strong>${activity.title}</strong>
                            </td>
                            <td style="width:140px">
                                <span class="badge ${activity.type == 'quiz' ? 'role-admin' : 'role-user'}">
                                    ${activity.type == 'quiz' ? 'Quiz' : 'Bài học'}
                                </span>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </form>
        </section>
    </c:forEach>
    </main>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
<div id="deleteModal"
     style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:999;align-items:center;justify-content:center;">
    <div style="background:white;border-radius:16px;padding:2rem;max-width:400px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.3);">
        <h3 style="font-size:1.1rem;font-weight:700;margin-bottom:0.75rem">️ Xác nhận xóa</h3>
        <p style="color:#64748b;font-size:0.9rem;margin-bottom:1.5rem">
            Bạn có chắc muốn xóa bài học <strong id="deleteName"></strong>? Hành động này không thể hoàn tác.
        </p>
        <div style="display:flex;gap:0.75rem;justify-content:flex-end">
            <button type="button" class="btn btn-secondary"
                    onclick="document.getElementById('deleteModal').style.display='none'">
                Hủy
            </button>
            <form id="deleteForm" method="post" style="display:inline">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="btn btn-danger"> Xóa</button>
            </form>
        </div>
    </div>
</div>

<script>
    function openDeleteModal(id, name) {
        document.getElementById('deleteName').textContent = name;
        document.getElementById('deleteForm').action = '/admin/materials/' + id + '/delete';
        document.getElementById('deleteModal').style.display = 'flex';
    }

    document.querySelectorAll('.sortable-list').forEach(function(list) {
        Sortable.create(list, {
            handle: '.drag-handle',
            animation: 150,
            ghostClass: 'sortable-ghost'
        });
    });
</script>
</body>
</html>
