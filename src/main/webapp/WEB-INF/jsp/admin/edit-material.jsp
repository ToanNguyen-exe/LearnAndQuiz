<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa Bài học - Admin</title>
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
        <a href="/admin/materials">Bài học</a><span class="breadcrumb-sep">›</span><span>Chỉnh sửa</span>
    </div>
    <div class="page-header"><h1>✏️ Chỉnh sửa Bài học</h1></div>
    <div class="card">
        <form action="/admin/materials/${material.id}/edit" method="post" enctype="multipart/form-data">
            <div class="form-group">
                <label>Tiêu đề *</label>
                <input type="text" name="title" class="form-control" value="${material.title}">
                <c:if test="${errors.title != null}">
                    <div class="error-message">${errors.title}</div>
                </c:if>
            </div>
            <div class="form-group">
                <label>Mô tả ngắn</label>
                <textarea name="description" class="form-control" rows="2">${material.description}</textarea>
                <c:if test="${errors.description != null}">
                    <div class="error-message">${errors.description}</div>
                </c:if>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Danh mục *</label>
                    <select name="categoryId" class="form-control">
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${material.category != null && material.category.id == cat.id ? 'selected' : ''}>${cat.name}</option>
                        </c:forEach>
                    </select>
                    <c:if test="${errors.category != null}">
                        <div class="error-message">${errors.category}</div>
                    </c:if>
                </div>
                <div class="form-group">
                    <label>Loại tài liệu</label>
                    <select class="form-control" disabled>
                        <option>${material.type}</option>
                    </select>
                    <span style="font-size:0.775rem;color:var(--text-muted)">Loại tài liệu sẽ tự cập nhật khi bạn tải file mới.</span>
                    <c:if test="${errors.type != null}">
                        <div class="error-message">${errors.type}</div>
                    </c:if>
                </div>
            </div>
            <div class="form-group">
                <label>File bài học mới (tuỳ chọn)</label>
                <input type="file" name="file" class="form-control">
                <div style="font-size:0.775rem;color:var(--text-muted)">File hiện tại: ${material.fileUrl}</div>
                <c:if test="${errors.fileUrl != null}">
                    <div class="error-message">${errors.fileUrl}</div>
                </c:if>
            </div>
            <div class="form-group">
                <label>URL ảnh đại diện</label>
                <input type="text" name="thumbnailUrl" class="form-control" value="${material.thumbnailUrl}">
                <c:if test="${errors.thumbnailUrl != null}">
                    <div class="error-message">${errors.thumbnailUrl}</div>
                </c:if>
            </div>
            <div class="form-group">
                <label>Code mẫu</label>
                <textarea name="codeSnippet" class="form-control" rows="5"
                          style="font-family:monospace;font-size:0.825rem">${material.codeSnippet}</textarea>
                <c:if test="${errors.codeSnippet != null}">
                    <div class="error-message">${errors.codeSnippet}</div>
                </c:if>
            </div>
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
                <a href="/admin/materials" class="btn btn-secondary">Hủy</a>
            </div>
        </form>
    </div>
    </div>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
