<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
        <a href="/learn">Tài liệu</a>
        <span class="breadcrumb-sep">›</span>
        <a href="/learn/category/${material.category.id}">${material.category.name}</a>
        <span class="breadcrumb-sep">›</span>
        <span>${material.title}</span>
    </nav>

    <div class="reader-layout">

        <!-- Sidebar -->
        <aside class="reader-sidebar" aria-label="Danh sách bài đọc">
            <div class="sidebar-header">
                <h3>${material.category.name}</h3>
                <p>${siblings.size()} bài học</p>
            </div>
            <div class="sidebar-list">
                <c:forEach var="sib" items="${siblings}" varStatus="st">
                    <a href="/learn/material/${sib.id}"
                       class="sidebar-item ${sib.id == material.id ? 'active' : ''}"
                       title="${sib.title}">
                        <span class="item-num">${st.index + 1}</span>
                        <span class="item-title">${sib.title}</span>
                        <span class="item-check" aria-hidden="true">✓</span>
                    </a>
                </c:forEach>
            </div>
        </aside>

        <!-- Main -->
        <main class="reader-main">

            <article class="reader-card">
                <div class="reader-card-header">
                    <div class="article-kicker">Bài học · ${material.category.name}</div>
                    <h1 class="article-title">${material.title}</h1>
                    <c:if test="${not empty material.description}">
                        <p class="article-desc">${material.description}</p>
                    </c:if>
                </div>

                <div class="reader-body">
                    <c:choose>
                        <c:when test="${material.type == 'pdf'}">
                            <iframe class="reader-frame"
                                    src="${not empty material.previewUrl ? material.previewUrl : material.fileUrl}"
                                    title="${material.title}">
                            </iframe>
                        </c:when>

                        <c:when test="${material.type == 'video'}">
                            <video class="reader-video" controls preload="metadata">
                                <source src="${material.fileUrl}">
                                Trình duyệt của bạn không hỗ trợ phát video này.
                            </video>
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

                        <c:when test="${material.type == 'office'}">
                            <div class="office-note">
                                File Office được xem trực tiếp qua Google Drive. Nhấn "Mở file gốc" nếu cần tải về.
                            </div>
                            <iframe class="reader-frame"
                                    src="${not empty material.previewUrl ? material.previewUrl : material.fileUrl}"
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

            <!-- Navigation -->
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

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
