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
    <style>
        /* ── Reset & Base ─────────────────────────────── */
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --sidebar-w: 260px;
            --gap: 1.25rem;
            --radius-sm: 8px;
            --radius-md: 12px;
            --radius-lg: 16px;
            --primary: #3b5bdb;
            --primary-light: #e8edff;
            --primary-dark: #2f4ac0;
            --surface: #ffffff;
            --bg: #f4f6fb;
            --border: #e4e7ef;
            --text: #1a1d2e;
            --text-muted: #6b7080;
            --text-hint: #9da3b4;
            --success: #2f9e44;
            --success-bg: #ebfbee;
            --shadow-xs: 0 1px 3px rgba(0,0,0,.06), 0 1px 2px rgba(0,0,0,.04);
            --shadow-sm: 0 2px 8px rgba(0,0,0,.07), 0 1px 3px rgba(0,0,0,.04);
            --shadow-md: 0 4px 16px rgba(0,0,0,.09), 0 2px 6px rgba(0,0,0,.05);
            --font: 'Be Vietnam Pro', system-ui, sans-serif;
            --mono: 'JetBrains Mono', monospace;
            --header-h: 60px;
            --reader-h: calc(100vh - var(--header-h) - 12rem);
        }

        body {
            font-family: var(--font);
            background: var(--bg);
            color: var(--text);
            font-size: 15px;
            line-height: 1.6;
            -webkit-font-smoothing: antialiased;
        }

        /* ── Shell ────────────────────────────────────── */
        .reader-shell {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 1.25rem 2rem;
        }

        /* ── Breadcrumb ───────────────────────────────── */
        .breadcrumb {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: .35rem;
            padding: .875rem 0;
            font-size: .8rem;
            color: var(--text-hint);
        }
        .breadcrumb a {
            color: var(--text-muted);
            text-decoration: none;
            font-weight: 500;
            transition: color .15s;
        }
        .breadcrumb a:hover { color: var(--primary); }
        .breadcrumb-sep { color: var(--border); font-size: .85rem; }
        .breadcrumb > span:last-child {
            color: var(--text);
            font-weight: 600;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            max-width: 260px;
        }

        /* ── Two-column layout ────────────────────────── */
        .reader-layout {
            display: grid;
            grid-template-columns: var(--sidebar-w) minmax(0, 1fr);
            gap: var(--gap);
            align-items: start;
        }

        /* ── Sidebar ──────────────────────────────────── */
        .reader-sidebar {
            position: sticky;
            top: calc(var(--header-h) + 1rem);
            max-height: calc(100vh - var(--header-h) - 2rem);
            overflow: hidden;
            display: flex;
            flex-direction: column;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            box-shadow: var(--shadow-sm);
        }

        .sidebar-header {
            padding: 1rem 1.1rem .75rem;
            border-bottom: 1px solid var(--border);
            flex-shrink: 0;
        }
        .sidebar-header h3 {
            font-size: .88rem;
            font-weight: 700;
            color: var(--text);
            line-height: 1.3;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .sidebar-header p {
            font-size: .75rem;
            color: var(--text-hint);
            margin-top: .2rem;
        }

        .sidebar-list {
            overflow-y: auto;
            flex: 1;
            padding: .4rem 0;
            scrollbar-width: thin;
            scrollbar-color: var(--border) transparent;
        }
        .sidebar-list::-webkit-scrollbar { width: 4px; }
        .sidebar-list::-webkit-scrollbar-thumb { background: var(--border); border-radius: 4px; }

        .sidebar-item {
            display: flex;
            align-items: center;
            gap: .6rem;
            padding: .55rem 1rem;
            font-size: .8rem;
            color: var(--text-muted);
            text-decoration: none;
            transition: background .12s, color .12s;
            cursor: pointer;
            border-left: 2.5px solid transparent;
        }
        .sidebar-item:hover {
            background: var(--bg);
            color: var(--text);
        }
        .sidebar-item.active {
            background: var(--primary-light);
            color: var(--primary-dark);
            font-weight: 600;
            border-left-color: var(--primary);
        }

        .item-num {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 22px;
            height: 22px;
            min-width: 22px;
            font-size: .7rem;
            font-weight: 700;
            font-family: var(--mono);
            border-radius: 6px;
            background: var(--bg);
            color: var(--text-hint);
            border: 1px solid var(--border);
        }
        .sidebar-item.active .item-num {
            background: var(--primary);
            color: #fff;
            border-color: var(--primary);
        }

        .item-title {
            flex: 1;
            min-width: 0;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .item-check {
            font-size: .75rem;
            color: var(--success);
            opacity: 0;
            flex-shrink: 0;
        }
        .sidebar-item.active .item-check { opacity: 1; }

        /* ── Main content ─────────────────────────────── */
        .reader-main {
            display: flex;
            flex-direction: column;
            gap: var(--gap);
        }

        .reader-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
        }

        .reader-card-header {
            padding: 1.25rem 1.5rem 1rem;
            border-bottom: 1px solid var(--border);
        }

        .article-kicker {
            display: inline-flex;
            align-items: center;
            gap: .35rem;
            font-size: .7rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: .08em;
            color: var(--primary);
            background: var(--primary-light);
            padding: .2rem .65rem;
            border-radius: 20px;
            margin-bottom: .6rem;
        }

        .article-title {
            font-size: 1.3rem;
            font-weight: 700;
            line-height: 1.25;
            color: var(--text);
            margin-bottom: .35rem;
        }

        .article-desc {
            font-size: .875rem;
            color: var(--text-muted);
            line-height: 1.55;
        }

        .reader-body {
            padding: 1.25rem 1.5rem;
        }

        /* ── Content viewers ──────────────────────────── */
        .reader-frame,
        .reader-video {
            width: 100%;
            height: var(--reader-h);
            min-height: 560px;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            background: #fff;
            display: block;
        }

        .reader-video {
            background: #000;
        }

        .reader-image {
            width: 100%;
            height: var(--reader-h);
            min-height: 560px;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            object-fit: contain;
            background: var(--bg);
            display: block;
        }

        .office-note {
            display: flex;
            align-items: center;
            gap: .5rem;
            font-size: .8rem;
            color: var(--text-muted);
            background: var(--bg);
            border: 1px solid var(--border);
            border-radius: var(--radius-sm);
            padding: .55rem .9rem;
            margin-bottom: 1rem;
        }
        .office-note::before {
            content: 'ℹ';
            font-size: 1rem;
            color: var(--primary);
            flex-shrink: 0;
        }

        .office-actions {
            margin-top: .85rem;
        }

        .reader-fallback {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: .75rem;
            min-height: 320px;
            border: 1.5px dashed var(--border);
            border-radius: var(--radius-md);
            padding: 2.5rem;
            text-align: center;
        }
        .reader-fallback .fallback-icon {
            font-size: 2.5rem;
            opacity: .35;
        }
        .reader-fallback h3 {
            font-size: 1rem;
            font-weight: 600;
            color: var(--text);
        }
        .reader-fallback p {
            font-size: .875rem;
            color: var(--text-muted);
            max-width: 320px;
        }

        /* ── Navigation bar ───────────────────────────── */
        .reader-nav {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            padding: .9rem 1.25rem;
            box-shadow: var(--shadow-xs);
            gap: 1rem;
        }

        .nav-progress {
            flex: 1;
            text-align: center;
        }
        .nav-progress-text {
            font-size: .78rem;
            color: var(--text-hint);
            font-weight: 500;
        }
        .progress-bar-wrap {
            width: 100%;
            max-width: 200px;
            height: 4px;
            background: var(--border);
            border-radius: 99px;
            margin: .35rem auto 0;
            overflow: hidden;
        }
        .progress-bar-fill {
            height: 100%;
            background: var(--primary);
            border-radius: 99px;
            transition: width .3s ease;
        }

        /* ── Buttons ──────────────────────────────────── */
        .btn {
            display: inline-flex;
            align-items: center;
            gap: .4rem;
            padding: .55rem 1.1rem;
            border-radius: var(--radius-sm);
            font-family: var(--font);
            font-size: .85rem;
            font-weight: 600;
            text-decoration: none;
            border: 1.5px solid transparent;
            cursor: pointer;
            transition: all .15s ease;
            white-space: nowrap;
        }
        .btn:hover { transform: translateY(-1px); }
        .btn:active { transform: translateY(0); }

        .btn-primary {
            background: var(--primary);
            color: #fff;
            border-color: var(--primary);
        }
        .btn-primary:hover { background: var(--primary-dark); border-color: var(--primary-dark); }

        .btn-secondary {
            background: var(--surface);
            color: var(--text-muted);
            border-color: var(--border);
        }
        .btn-secondary:hover { background: var(--bg); color: var(--text); border-color: #c9cdd9; }

        .btn-success {
            background: var(--success);
            color: #fff;
            border-color: var(--success);
        }
        .btn-success:hover { background: #278038; }

        /* ── Responsive ───────────────────────────────── */
        @media (max-width: 768px) {
            .reader-shell { padding: 0 .75rem 1.5rem; }
            .reader-layout { grid-template-columns: 1fr; }
            .reader-sidebar {
                position: static;
                max-height: 220px;
                border-radius: var(--radius-md);
            }
            .article-title { font-size: 1.1rem; }
            .reader-card-header { padding: 1rem 1.1rem .85rem; }
            .reader-body { padding: 1rem 1.1rem; }
            .reader-frame, .reader-video, .reader-image {
                min-height: 380px;
                height: 65vh;
            }
            .reader-nav { flex-direction: column; gap: .7rem; }
            .nav-progress { order: -1; }
        }
    </style>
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
                <p>${siblings.size()} bài trong chuyên mục</p>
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
                    <div class="article-kicker">${material.category.name}</div>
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
