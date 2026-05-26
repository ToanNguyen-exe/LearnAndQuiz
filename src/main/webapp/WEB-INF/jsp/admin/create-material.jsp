<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tạo Bài học - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap"
          rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <div class="admin-main">
        <div class="breadcrumb">
        <a href="/admin/dashboard">Admin</a><span class="breadcrumb-sep">›</span>
        <a href="/admin/materials">Bài học</a><span class="breadcrumb-sep">›</span><span>Tạo mới</span>
    </div>
    <div class="page-header"><h1>➕ Tạo Bài học mới</h1></div>

    <c:if test="${not empty error}">
        <div class="alert alert-error">${error}</div>
    </c:if>

    <div class="card">
        <form action="/admin/materials/create" method="post" enctype="multipart/form-data"
              id="createForm" onsubmit="return validateForm()">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

            <div class="form-group">
                <label>Tiêu đề *</label>
                <input type="text" name="title" id="title" class="form-control"
                       placeholder="Nhập tên bài học" value="${material.title}">
                <c:if test="${errors.title != null}">
                    <div class="error-message">${errors.title}</div>
                </c:if>
            </div>

            <div class="form-group">
                <label>Mô tả ngắn</label>
                <textarea name="description" class="form-control" rows="2"
                          placeholder="Mô tả bài học...">${material.description}</textarea>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Danh mục *</label>
                    <select name="categoryId" id="categoryId" class="form-control">
                        <option value="">-- Chọn danh mục --</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}"
                                ${material.category != null && material.category.id == cat.id ? 'selected' : ''}>
                                ${cat.name}
                            </option>
                        </c:forEach>
                    </select>
                    <c:if test="${errors.category != null}">
                        <div class="error-message">${errors.category}</div>
                    </c:if>
                </div>

                <div class="form-group">
                    <label>Loại tài liệu *</label>
                    <select id="materialType" name="materialType" class="form-control" onchange="toggleMaterialInput()">
                        <option value="auto">Tự nhận diện theo file</option>
                        <option value="video_link">Link Video (YouTube, Vimeo...)</option>
                        <option value="practice">Bài Tập Thực Hành</option>
                        <option value="exercise">Bài Tập Luyện Tập</option>
                    </select>
                    <span style="font-size:0.775rem;color:var(--text-muted)" id="typeHint">
                        PDF, video, ảnh, văn bản, Office hoặc file khác sẽ được hệ thống tự phân loại.
                    </span>
                </div>
            </div>

            <div id="fileUploadGroup" class="form-group">
                <label>File bài học *</label>
                <input type="file" name="file" id="fileInput" class="form-control">
                <span style="font-size:0.775rem;color:var(--text-muted)">
                    Chọn file tài liệu, video, ảnh hoặc bất kỳ file bài học nào
                </span>
                <c:if test="${errors.fileUrl != null}">
                    <div class="error-message">${errors.fileUrl}</div>
                </c:if>
            </div>

            <div id="videoLinkGroup" class="form-group" style="display:none">
                <label>URL Video *</label>
                <input type="url" name="videoUrl" id="videoUrl" class="form-control"
                       placeholder="https://www.youtube.com/embed/... hoặc link video khác">
                <span style="font-size:0.775rem;color:var(--text-muted)">
                    Nhập URL embed của video (YouTube, Vimeo, v.v.)
                </span>
            </div>

            <div class="form-group">
                <label>URL ảnh đại diện (tuỳ chọn)</label>
                <input type="text" name="thumbnailUrl" class="form-control"
                       placeholder="https://..." value="${material.thumbnailUrl}">
            </div>

            <div class="form-group">
                <label>Code mẫu (tuỳ chọn)</label>
                <textarea name="codeSnippet" class="form-control" rows="5"
                          style="font-family:monospace;font-size:0.825rem"
                          placeholder="// Dán code mẫu vào đây (Java, SQL, ...)">${material.codeSnippet}</textarea>
            </div>

            <div class="form-actions">
                <button type="submit" class="btn btn-primary">Tạo bài học</button>
                <a href="/admin/materials" class="btn btn-secondary">Hủy</a>
            </div>
        </form>
        </div>
    </div>
</div>

<script>
function validateForm() {
    var errors = [];

    var title = document.getElementById('title').value.trim();
    if (!title) errors.push('Tiêu đề không được để trống');

    var categoryId = document.getElementById('categoryId').value;
    if (!categoryId) errors.push('Vui lòng chọn danh mục');

    var materialType = document.getElementById('materialType').value;
    var file = document.getElementById('fileInput').files[0];
    var videoUrl = document.getElementById('videoUrl').value.trim();
    if (materialType === 'video_link') {
        if (!videoUrl) errors.push('Vui lòng nhập URL video');
    } else if (!file) {
        errors.push('Vui lòng chọn file bài học');
    }

    if (errors.length > 0) {
        var old = document.getElementById('js-errors');
        if (old) old.remove();

        var div = document.createElement('div');
        div.id = 'js-errors';
        div.className = 'alert alert-error';
        div.style.marginBottom = '1rem';
        div.innerHTML = '⚠️ <strong>Vui lòng kiểm tra lại:</strong>'
            + '<ul style="margin:0.5rem 0 0 1.25rem">'
            + errors.map(function(e) { return '<li>' + e + '</li>'; }).join('')
            + '</ul>';

        var form = document.getElementById('createForm');
        form.insertBefore(div, form.firstChild);
        div.scrollIntoView({ behavior: 'smooth', block: 'center' });
        return false;
    }
    return true;
}

function toggleMaterialInput() {
    var type = document.getElementById('materialType').value;
    var fileGroup = document.getElementById('fileUploadGroup');
    var videoGroup = document.getElementById('videoLinkGroup');
    var fileInput = document.getElementById('fileInput');
    var hint = document.getElementById('typeHint');

    if (type === 'video_link') {
        fileGroup.style.display = 'none';
        videoGroup.style.display = 'block';
        fileInput.value = '';
        hint.textContent = 'Bài học dạng video phát từ link.';
    } else {
        fileGroup.style.display = 'block';
        videoGroup.style.display = 'none';
        if (type === 'practice') hint.textContent = 'Bài tập thực hành có thể upload file hướng dẫn hoặc tài liệu.';
        else if (type === 'exercise') hint.textContent = 'Bài tập luyện tập có thể upload file đề bài hoặc tài liệu.';
        else hint.textContent = 'PDF, video, ảnh, văn bản, Office hoặc file khác sẽ được hệ thống tự phân loại.';
    }
}
</script>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
