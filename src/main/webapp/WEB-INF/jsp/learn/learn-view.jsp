<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${material.title} - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:ital,wght@0,300;0,400;0,500;0,600;0,700;1,400&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <link rel="stylesheet" href="/css/learn-page.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="reader-shell">

    <!-- Breadcrumb -->
    <nav class="breadcrumb" aria-label="Điều hướng">
        <a href="/user/dashboard">Dashboard</a>
        <span class="breadcrumb-sep">›</span>
        <a href="/learn">My courses</a>
        <span class="breadcrumb-sep">›</span>
        <a href="/learn/category/${material.category.id}">${material.category.name}</a>
        <span class="breadcrumb-sep">›</span>
        <span class="current">
            <c:choose>
                <c:when test="${material.type == 'video' || material.type == 'video_link'}">[Video]</c:when>
                <c:when test="${material.type == 'practice'}">[Thực hành]</c:when>
                <c:when test="${material.type == 'exercise'}">[Luyện tập]</c:when>
                <c:otherwise>[Bài đọc]</c:otherwise>
            </c:choose>
            ${material.title}
        </span>
    </nav>

    <div class="reader-layout">

        <!-- Sidebar -->
        <aside class="reader-sidebar" aria-label="Danh sách bài đọc">
            <div class="sidebar-header">
                <h3>${material.category.name}</h3>
                <p>${activities.size()} bài học</p>
            </div>
            <div class="sidebar-list">
                <c:forEach var="act" items="${activities}" varStatus="st">
                    <a href="${act.type == 'quiz' ? '/user/quiz/'.concat(act.id).concat('/start') : '/learn/material/'.concat(act.id)}"
                       class="sidebar-item ${act.type != 'quiz' && act.id == material.id ? 'active' : ''} ${currentUser != null && act.progressKey != null && currentUserProgressMap[act.progressKey] ? 'completed' : ''}"
                       title="${act.title}">
                        <span class="item-num">${st.index + 1}</span>
                        <span class="item-main">
                            <span class="item-title">${act.title}</span>
                            <span class="item-meta">
                                <span class="content-badge ${act.type == 'quiz' ? 'quiz' : (act.type == 'video' || act.type == 'video_link' ? 'video' : (act.type == 'practice' ? 'practice' : (act.type == 'exercise' ? 'exercise' : 'reading')))}">
                                    <c:choose>
                                        <c:when test="${act.type == 'quiz'}">Quiz</c:when>
                                        <c:when test="${act.type == 'video' || act.type == 'video_link'}">Video</c:when>
                                        <c:when test="${act.type == 'practice'}">Thực hành</c:when>
                                        <c:when test="${act.type == 'exercise'}">Luyện tập</c:when>
                                        <c:otherwise>Bài đọc</c:otherwise>
                                    </c:choose>
                                </span>
                                <c:if test="${currentUser != null && act.progressKey != null && currentUserProgressMap[act.progressKey]}">
                                    <span class="status-badge">✓ Đã học</span>
                                </c:if>
                            </span>
                        </span>
                    </a>
                </c:forEach>
            </div>
        </aside>

        <!-- Main -->
        <main class="reader-main">

            <article class="reader-card ${not empty material.content ? 'is-text-reading' : 'is-file-viewer'} type-${material.type}">
                <div class="reader-card-header">
                    <div class="article-kicker-wrap">
                        <span class="article-kicker">
                            <c:choose>
                                <c:when test="${material.type == 'video' || material.type == 'video_link'}">Video bài giảng</c:when>
                                <c:when test="${material.type == 'practice'}">Bài thực hành</c:when>
                                <c:when test="${material.type == 'exercise'}">Bài luyện tập</c:when>
                                <c:otherwise>Bài học</c:otherwise>
                            </c:choose>
                        </span>
                        <span class="article-category">${material.category.name}</span>
                    </div>
                    <h1 class="article-title">${material.title}</h1>
                    <c:if test="${not empty material.description}">
                        <p class="article-desc">${material.description}</p>
                    </c:if>
                </div>

                <div class="reader-body">
                    <c:choose>
                        <c:when test="${not empty material.content}">
                            <div class="article-content">
                                <pre style="white-space: pre-wrap; word-wrap: break-word; font-family: inherit;">${material.content}</pre>
                            </div>
                        </c:when>

                        <c:when test="${material.type == 'pdf'}">
                            <div class="pdf-viewer-container">
                                <embed class="reader-frame"
                                       src="${not empty material.previewUrl ? material.previewUrl : material.fileUrl}#toolbar=1"
                                       type="application/pdf"
                                       width="100%"
                                       height="100%">
                                </embed>
                                <div class="pdf-actions" style="margin-top: 1rem; text-align: right;">
                                    <small style="color: var(--text-hint); margin-right: 1rem;">Mẹo: Sử dụng chuột bôi đen để copy văn bản.</small>
                                    <a href="${not empty material.previewUrl ? material.previewUrl : material.fileUrl}" target="_blank" class="btn btn-sm btn-secondary">
                                        ↗ Mở toàn màn hình để copy dễ hơn
                                    </a>
                                </div>
                            </div>
                        </c:when>

                        <c:when test="${material.type == 'video'}">
                            <video class="reader-video" controls preload="metadata">
                                <source src="${material.fileUrl}">
                                Trình duyệt của bạn không hỗ trợ phát video này.
                            </video>
                        </c:when>

                        <c:when test="${material.type == 'video_link'}">
                            <div class="video-embed-container">
                                <iframe class="reader-frame"
                                        src="${material.fileUrl}"
                                        title="${material.title}"
                                        allowfullscreen
                                        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture">
                                </iframe>
                            </div>
                        </c:when>

                        <c:when test="${material.type == 'image'}">
                            <img class="reader-image"
                                 src="${material.fileUrl}"
                                 alt="${material.title}">
                        </c:when>

                        <c:when test="${material.type == 'text'}">
                            <iframe class="reader-frame"
                                    src="${not empty material.previewUrl ? material.previewUrl : material.fileUrl}"
                                    title="${material.title}">
                            </iframe>
                        </c:when>

                        <c:when test="${material.type == 'office' || material.type == 'practice' || material.type == 'exercise'}">
                            <div class="office-note">
                                File được xem trực tiếp qua Google Drive. Nhấn "Mở file gốc" nếu cần tải về.
                            </div>
                            <c:set var="officePreviewUrl" value="${material.previewUrl}"/>
                            <c:if test="${not empty material.driveFileId && (empty officePreviewUrl || (!officePreviewUrl.contains('gview') && !officePreviewUrl.contains('/preview')))}">
                                <c:set var="officePreviewUrl" value="https://docs.google.com/gview?url=https://drive.google.com/uc?export=download&id=${material.driveFileId}&embedded=true"/>
                            </c:if>
                            <iframe class="reader-frame"
                                    src="${not empty officePreviewUrl ? officePreviewUrl : material.fileUrl}"
                                    title="${material.title}">
                            </iframe>
                            <div class="office-actions">
                                <a href="${material.fileUrl}" target="_blank" rel="noopener" class="btn btn-secondary">
                                    ↗ Mở file gốc
                                </a>
                            </div>
                        </c:when>

                        <c:otherwise>
                            <div class="reader-fallback">
                                <div class="fallback-icon">📄</div>
                                <h3>Không thể xem trực tiếp</h3>
                                <p>File này không hỗ trợ xem trong trình duyệt. Hãy mở trong tab mới hoặc tải về.</p>
                                <a href="${material.fileUrl}" target="_blank" rel="noopener" class="btn btn-primary">
                                    Mở file
                                </a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </article>

            <c:if test="${material.type == 'practice' || material.type == 'exercise'}">
                <section class="comments-card" style="margin-bottom: 2rem; border: 1px solid var(--primary-light); background: #f8fbff;">
                    <div class="comments-header">
                        <h2>📤 Nộp bài làm</h2>
                        <c:if test="${not empty currentSubmission}">
                            <span class="status-badge" style="background: #e8f5e9; color: #2e7d32; padding: 0.3rem 0.6rem; border-radius: 6px;">
                                ✓ Đã nộp
                            </span>
                        </c:if>
                    </div>

                    <c:if test="${not empty success}">
                        <div class="alert alert-success" style="margin-bottom: 1rem;">✅ ${success}</div>
                    </c:if>
                    <c:if test="${not empty error}">
                        <div class="alert alert-error" style="margin-bottom: 1rem;">⚠️ ${error}</div>
                    </c:if>

                    <form action="/learn/material/${material.id}/submit" method="post" class="comment-form">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <div style="margin-bottom: 1rem;">
                            <label for="submissionUrl" style="display: block; margin-bottom: 0.5rem; font-weight: 500;">Link bài làm (GitHub, Google Drive, v.v.):</label>
                            <input type="url" id="submissionUrl" name="submissionUrl" class="form-control"
                                   placeholder="https://github.com/username/project"
                                   value="${currentSubmission.submissionUrl}" required
                                   style="width: 100%; padding: 0.75rem; border: 1px solid #d1d5db; border-radius: 8px;">
                        </div>
                        <div class="comment-form-actions">
                            <p style="font-size: 0.85rem; color: #64748b;">
                                <c:choose>
                                    <c:when test="${not empty currentSubmission}">
                                        Nộp lại sẽ cập nhật link bài làm cũ. Cập nhật lúc:
                                        <fmt:parseDate value="${currentSubmission.submittedAt}" pattern="yyyy-MM-dd'T'HH:mm:ss" var="subDate" type="both"/>
                                        <fmt:formatDate value="${subDate}" pattern="dd/MM/yyyy HH:mm"/>
                                    </c:when>
                                    <c:otherwise>Hãy gửi link bài làm của bạn để admin có thể xem xét.</c:otherwise>
                                </c:choose>
                            </p>
                            <button type="submit" class="btn btn-primary">${not empty currentSubmission ? 'Cập nhật bài nộp' : 'Gửi bài làm'}</button>
                        </div>
                    </form>

                    <c:if test="${not empty currentSubmission && not empty currentSubmission.feedback}">
                        <div style="margin-top: 1rem; padding: 0.9rem 1rem; background: #fff; border: 1px solid #dbeafe; border-radius: 8px;">
                            <div style="font-weight: 600; margin-bottom: 0.4rem; color: #1e3a8a;">Nhận xét từ admin</div>
                            <div style="white-space: pre-wrap; color: #334155;">${currentSubmission.feedback}</div>
                        </div>
                    </c:if>
                </section>
            </c:if>

            <section class="comments-card">
                <div class="comments-header">
                    <h2>Bình luận</h2>
                    <span>${comments.size()} bình luận</span>
                </div>

                <form id="commentForm" class="comment-form">
                    <input type="hidden" id="commentMaterialId" value="${material.id}">
                    <textarea id="commentContent" rows="3" maxlength="2000" placeholder="Viết bình luận của bạn..." required></textarea>
                    <div class="comment-form-actions">
                        <span id="commentMessage" class="comment-message"></span>
                        <button type="submit" class="btn btn-primary">Gửi bình luận</button>
                    </div>
                </form>

                <div id="commentsList" class="comments-list">
                    <c:choose>
                        <c:when test="${empty comments}">
                            <p class="comments-empty">Chưa có bình luận nào. Hãy là người đầu tiên bình luận.</p>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="comment" items="${comments}">
                                <div class="comment-item" data-comment-id="${comment.id}">
                                    <div class="comment-meta">
                                        <strong>${comment.user.username}</strong>
                                        <span>${comment.formattedCreatedAt}</span>
                                    </div>
                                    <p>${comment.content}</p>
                                    <c:if test="${currentUser.role == 'admin' || currentUser.id == comment.user.id}">
                                        <button type="button" class="comment-delete" data-comment-id="${comment.id}">Xóa</button>
                                    </c:if>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
            </section>

            <!-- Quiz Section -->
            <c:if test="${not empty quizzesForMaterial}">
                <section class="comments-card">
                    <div class="comments-header">
                        <h2>📝 Quiz liên quan</h2>
                        <span>${quizzesForMaterial.size()} quiz</span>
                    </div>
                    <div class="lessons-list">
                        <c:forEach var="quiz" items="${quizzesForMaterial}">
                            <div class="lesson-item" style="border-bottom: 1px solid #f0f1f3; padding: 0.7rem 0;">
                                <div class="lesson-icon">📋</div>
                                <a href="/user/quiz/${quiz.id}/start" class="lesson-name">
                                    ${quiz.title}
                                </a>
                                <c:if test="${not empty quiz.difficulty}">
                                    <span style="color:#9da3b4;font-size:0.92em;margin-left:0.7rem">Độ khó: ${quiz.difficulty}</span>
                                </c:if>
                                <c:if test="${not empty quiz.timeLimit}">
                                    <span style="color:#b0b7c2;font-size:0.91em;margin-left:0.55rem">⏱ ${quiz.timeLimit} phút</span>
                                </c:if>
                            </div>
                        </c:forEach>
                    </div>
                </section>
            </c:if>


            <c:set var="prevMat" value="${null}"/>
            <c:set var="nextMat" value="${null}"/>
            <c:set var="currentIndex" value="0"/>
            <c:forEach var="sib" items="${siblings}" varStatus="st">
                <c:if test="${sib.id == material.id}">
                    <c:set var="currentIndex" value="${st.index + 1}"/>
                    <c:if test="${st.index > 0}">
                        <c:set var="prevMat" value="${siblings[st.index - 1]}"/>
                    </c:if>
                    <c:if test="${!st.last}">
                        <c:set var="nextMat" value="${siblings[st.index + 1]}"/>
                    </c:if>
                </c:if>
            </c:forEach>

            <nav class="reader-nav" aria-label="Điều hướng bài học">
                <div>
                    <c:choose>
                        <c:when test="${prevMat != null}">
                            <a href="/learn/material/${prevMat.id}" class="btn btn-secondary">← Bài trước</a>
                        </c:when>
                        <c:otherwise>
                            <a href="/learn/category/${material.category.id}" class="btn btn-secondary">← Về chuyên mục</a>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="nav-progress">
                    <div class="nav-progress-text">
                        Bài ${currentIndex} / ${siblings.size()}
                    </div>
                    <div class="progress-bar-wrap">
                        <div class="progress-bar-fill"
                             style="width: ${siblings.size() > 0 ? (currentIndex * 100 / siblings.size()) : 0}%">
                        </div>
                    </div>
                </div>

                <div>
                    <c:choose>
                        <c:when test="${nextMat != null}">
                            <a href="/learn/material/${nextMat.id}" class="btn btn-primary">Bài tiếp theo →</a>
                        </c:when>
                        <c:otherwise>
                            <a href="/learn/category/${material.category.id}" class="btn btn-success">✓ Hoàn thành chuyên mục</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </nav>

        </main>
    </div>
</div>

<script>
    const commentForm = document.getElementById('commentForm');
    const commentContent = document.getElementById('commentContent');
    const commentMessage = document.getElementById('commentMessage');
    const commentsList = document.getElementById('commentsList');
    const materialId = Number(document.getElementById('commentMaterialId').value);
    const currentUserId = Number('${currentUser.id}');
    const currentUsername = '${currentUser.username}';
    const isAdmin = '${currentUser.role}' === 'admin';
    const csrfHeader = '${_csrf.headerName}';
    const csrfToken = '${_csrf.token}';

    function escapeHtml(value) {
        return value.replace(/[&<>'"]/g, function(char) {
            return {
                '&': '&amp;',
                '<': '&lt;',
                '>': '&gt;',
                "'": '&#39;',
                '"': '&quot;'
            }[char];
        });
    }

    function prependComment(comment) {
        const empty = commentsList.querySelector('.comments-empty');
        if (empty) empty.remove();
        const canDelete = isAdmin || currentUserId === comment.userId;
        const item = document.createElement('div');
        item.className = 'comment-item';
        item.dataset.commentId = comment.id;
        item.innerHTML =
            '<div class="comment-meta"><strong>' + escapeHtml(comment.username) + '</strong><span>' + escapeHtml(comment.createdAt) + '</span></div>' +
            '<p>' + escapeHtml(comment.content) + '</p>' +
            (canDelete ? '<button type="button" class="comment-delete" data-comment-id="' + comment.id + '">Xóa</button>' : '');
        commentsList.prepend(item);
    }

    commentForm.addEventListener('submit', function(event) {
        event.preventDefault();
        const content = commentContent.value.trim();
        if (!content) return;
        commentMessage.textContent = 'Đang gửi...';
        fetch('/api/comments', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                [csrfHeader]: csrfToken
            },
            body: JSON.stringify({ materialId: materialId, content: content })
        })
            .then(function(response) {
                if (!response.ok) throw new Error('Không gửi được bình luận');
                return response.json();
            })
            .then(function(comment) {
                prependComment(comment);
                commentContent.value = '';
                commentMessage.textContent = 'Đã gửi bình luận.';
                setTimeout(function(){ commentMessage.textContent = ''; }, 2000);
            })
            .catch(function(error) {
                commentMessage.textContent = error.message;
            });
    });

    commentsList.addEventListener('click', function(event) {
        if (!event.target.classList.contains('comment-delete')) return;
        const commentId = event.target.dataset.commentId;
        if (!confirm('Bạn có chắc muốn xóa bình luận này?')) return;
        fetch('/api/comments/' + commentId, {
            method: 'DELETE',
            headers: { [csrfHeader]: csrfToken }
        })
            .then(function(response) {
                if (!response.ok) throw new Error('Không xóa được bình luận');
                const item = commentsList.querySelector('[data-comment-id="' + commentId + '"]');
                if (item) item.remove();
            })
            .catch(function(error) {
                commentMessage.textContent = error.message;
            });
    });
</script>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
