<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${category.name} - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <style>
        .section-hero{background:linear-gradient(135deg,rgba(37,99,235,.12),rgba(124,58,237,.12));border-radius:22px;padding:2rem;margin-bottom:1.5rem}.section-hero h1{font-size:2rem;line-height:1.15;margin:.35rem 0}.section-label{font-size:.85rem;font-weight:800;text-transform:uppercase;letter-spacing:.08em;color:var(--primary)}.article-list{display:grid;gap:1rem}.article-item{display:grid;grid-template-columns:56px minmax(0,1fr) auto;gap:1rem;align-items:center;background:var(--card-bg,#fff);border:1px solid var(--border,#e5e7eb);border-radius:18px;padding:1rem;text-decoration:none;color:inherit;transition:.18s ease}.article-item:hover{transform:translateY(-2px);box-shadow:var(--shadow-md,0 14px 30px rgba(15,23,42,.12))}.article-num{width:56px;height:56px;border-radius:16px;background:var(--primary);color:#fff;font-weight:800;display:flex;align-items:center;justify-content:center}.article-title{font-weight:800;font-size:1rem;margin-bottom:.25rem}.article-desc{color:var(--text-muted);font-size:.875rem;line-height:1.5;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.article-meta{display:flex;gap:.5rem;align-items:center;margin-top:.5rem}.article-arrow{font-size:1.5rem;color:var(--primary)}@media(max-width:640px){.article-item{grid-template-columns:44px minmax(0,1fr)}.article-arrow{display:none}.article-num{width:44px;height:44px}}
    </style>
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="container">
    <div class="breadcrumb">
        <a href="/user/dashboard">Dashboard</a>
        <span class="breadcrumb-sep">›</span>
        <a href="/learn">Tài liệu</a>
        <span class="breadcrumb-sep">›</span>
        <span>${category.name}</span>
    </div>

    <section class="section-hero">
        <div class="section-label">Chuyên mục bài học</div>
        <h1>${category.name}</h1>
        <p style="color:var(--text-muted);max-width:760px;line-height:1.7">
            ${not empty category.description ? category.description : 'Chọn một bài đọc bên dưới để bắt đầu học theo từng phần.'}
        </p>
        <div style="margin-top:1rem;color:var(--text-muted);font-size:.9rem">${materials.size()} bài đọc trong chuyên mục</div>
    </section>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty materials}">
            <div class="empty-state">
                <span class="empty-state-icon">📂</span>
                <p>Chưa có bài học nào trong chủ đề này.</p>
                <a href="/learn" class="btn btn-outline" style="margin-top:1rem">← Quay lại</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="article-list">
                <c:forEach var="mat" items="${materials}" varStatus="st">
                    <a href="/learn/material/${mat.id}" class="article-item">
                        <div class="article-num">${st.index + 1}</div>
                        <div>
                            <div class="article-title">${mat.title}</div>
                            <c:if test="${not empty mat.description}"><div class="article-desc">${mat.description}</div></c:if>
                            <div class="article-meta">
                                <span class="type-badge type-${mat.type}">
                                    <c:choose>
                                        <c:when test="${mat.type == 'pdf'}">📄 PDF</c:when>
                                        <c:when test="${mat.type == 'video'}">🎬 Video</c:when>
                                        <c:when test="${mat.type == 'image'}">🖼️ Ảnh</c:when>
                                        <c:when test="${mat.type == 'text'}">📝 Văn bản</c:when>
                                        <c:when test="${mat.type == 'office'}">📎 Office</c:when>
                                        <c:otherwise>📁 File</c:otherwise>
                                    </c:choose>
                                </span>
                                <span style="color:var(--text-muted);font-size:.8rem">Đọc bài</span>
                            </div>
                        </div>
                        <div class="article-arrow">›</div>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

    <div style="margin-top:1.5rem"><a href="/learn" class="btn btn-secondary">← Tất cả chuyên mục</a></div>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
