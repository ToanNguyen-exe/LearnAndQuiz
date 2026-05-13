<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${material.title} - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/styles/github.min.css">
    <style>
        .code-block { background:#f6f8fa;border:1px solid var(--border);border-radius:10px;overflow:hidden;margin-top:1.5rem; }
        .code-block-header { display:flex;align-items:center;justify-content:space-between;padding:0.6rem 1rem;background:#f1f3f4;border-bottom:1px solid var(--border); }
        .code-block-title { font-size:0.775rem;font-weight:700;color:var(--text-muted); }
        .copy-btn { font-size:0.75rem;padding:0.25rem 0.65rem;border-radius:6px;border:1px solid var(--border);background:white;cursor:pointer;font-family:inherit;transition:all 0.15s; }
        .copy-btn:hover { background:var(--primary);color:white;border-color:var(--primary); }
        pre { margin:0!important;border-radius:0!important; }
        pre code { font-family:'JetBrains Mono',monospace!important;font-size:0.825rem!important; }
        @media(prefers-color-scheme:dark){.code-block{background:#1e1e1e;border-color:#333}.code-block-header{background:#252525;border-color:#333}}
    </style>
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="container">
    <div class="breadcrumb">
        <a href="/user/dashboard">Dashboard</a><span class="breadcrumb-sep">›</span>
        <a href="/learn">Tài liệu</a><span class="breadcrumb-sep">›</span>
        <a href="/learn/category/${material.category.id}">${material.category.name}</a><span class="breadcrumb-sep">›</span>
        <span>${material.title}</span>
    </div>

    <div class="learn-layout">
        <%-- SIDEBAR --%>
        <div class="lesson-sidebar">
            <div class="lesson-sidebar-header">
                <h3>${material.category.name}</h3>
                <p>${siblings.size()} bài học</p>
            </div>
            <div class="lesson-sidebar-list">
                <c:forEach var="sib" items="${siblings}" varStatus="st">
                    <a href="/learn/material/${sib.id}"
                       class="lesson-sidebar-item ${sib.id == material.id ? 'active' : ''}">
                        <span class="lesson-num">${st.index + 1}</span>
                        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${sib.title}</span>
                        <span class="lesson-type-icon">
                            <c:choose>
                                <c:when test="${sib.type == 'pdf'}">📄</c:when>
                                <c:when test="${sib.type == 'video'}">🎬</c:when>
                                <c:otherwise>🔗</c:otherwise>
                            </c:choose>
                        </span>
                    </a>
                </c:forEach>
            </div>
        </div>

        <div class="content-area">
            <div class="content-card">
                <div class="content-card-header">
                    <div>
                        <span class="type-badge type-${material.type}" style="margin-bottom:0.5rem;display:inline-flex">
                            <c:choose>
                                <c:when test="${material.type == 'pdf'}">📄 PDF</c:when>
                                <c:when test="${material.type == 'video'}">🎬 Video</c:when>
                                <c:otherwise>🔗 Link ngoài</c:otherwise>
                            </c:choose>
                        </span>
                        <h1>${material.title}</h1>
                        <c:if test="${not empty material.description}">
                            <p style="color:var(--text-muted);margin-top:0.4rem;font-size:0.875rem">${material.description}</p>
                        </c:if>
                    </div>
                </div>

                <div class="content-card-body">
                    <c:choose>
                        <c:when test="${material.type == 'pdf'}">
                            <iframe class="pdf-viewer" src="${material.fileUrl}"></iframe>
                        </c:when>
                        <c:when test="${material.type == 'video'}">
                            <div class="video-wrapper">
                                <iframe src="${material.fileUrl}" frameborder="0"
                                        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                                        allowfullscreen></iframe>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="link-redirect">
                                <span class="link-icon">🔗</span>
                                <p>Bài học này dẫn đến tài nguyên bên ngoài</p>
                                <a href="${material.fileUrl}" target="_blank" rel="noopener" class="btn btn-primary btn-lg">Mở bài học</a>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <%-- CODE SNIPPET --%>
                    <c:if test="${not empty material.codeSnippet}">
                        <div class="code-block">
                            <div class="code-block-header">
                                <span class="code-block-title">💻 Code mẫu</span>
                                <button class="copy-btn" onclick="copyCode(this)">Copy</button>
                            </div>
                            <pre><code id="codeSnippet">${material.codeSnippet}</code></pre>
                        </div>
                    </c:if>
                </div>
            </div>

            <%-- NAVIGATION --%>
            <div class="lesson-nav">
                <c:set var="prevMat" value="${null}"/>
                <c:set var="nextMat" value="${null}"/>
                <c:forEach var="sib" items="${siblings}" varStatus="st">
                    <c:if test="${sib.id == material.id}">
                        <c:if test="${st.index > 0}"><c:set var="prevMat" value="${siblings[st.index - 1]}"/></c:if>
                        <c:if test="${!st.last}"><c:set var="nextMat" value="${siblings[st.index + 1]}"/></c:if>
                    </c:if>
                </c:forEach>
                <c:choose>
                    <c:when test="${prevMat != null}"><a href="/learn/material/${prevMat.id}" class="btn btn-secondary">← Bài trước</a></c:when>
                    <c:otherwise><a href="/learn/category/${material.category.id}" class="btn btn-secondary">← Về danh sách</a></c:otherwise>
                </c:choose>
                <c:choose>
                    <c:when test="${nextMat != null}"><a href="/learn/material/${nextMat.id}" class="btn btn-primary">Bài tiếp theo →</a></c:when>
                    <c:otherwise><a href="/learn/category/${material.category.id}" class="btn btn-success">✅ Hoàn thành chủ đề</a></c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<script src="https://cdnjs.cloudflare.com/ajax/libs/highlight.js/11.9.0/highlight.min.js"></script>
<script>
    hljs.highlightAll();
    function copyCode(btn) {
        var code = document.getElementById('codeSnippet').innerText;
        navigator.clipboard.writeText(code).then(function() {
            btn.textContent = 'Đã copy!';
            setTimeout(function(){ btn.textContent = 'Copy'; }, 2000);
        });
    }
</script>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
