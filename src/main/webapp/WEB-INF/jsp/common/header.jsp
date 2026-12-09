<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<meta name="_csrf" content="${_csrf.token}"/>
<meta name="_csrf_header" content="${_csrf.headerName}"/>

<nav class="navbar">
    <div class="navbar-brand">
        <a href="/user/dashboard">LearnAndQuiz</a>
    </div>
    <div class="navbar-menu">
        <a href="/user/dashboard">🏠 Trang chủ</a>
        <a href="/learn">📚 Tài liệu</a>
        <sec:authorize access="hasRole('ADMIN')">
            <a href="/admin/dashboard">⚙️ Admin</a>
        </sec:authorize>
    </div>
    <form action="/user/search" method="get" style="display:flex;align-items:center;gap:0.5rem;margin:0">
        <input type="text" name="keyword" placeholder=" Tìm bài học..."
               style="padding:0.4rem 0.8rem;border:1.5px solid var(--border);border-radius:20px;
                      font-size:0.825rem;outline:none;width:180px;font-family:inherit;
                      background:var(--bg-alt);color:var(--text);transition:border-color 0.15s"
               onfocus="this.style.borderColor='var(--primary)'"
               onblur="this.style.borderColor='var(--border)'">
    </form>
    <div class="navbar-right">
        <sec:authorize access="isAuthenticated()">
            <a href="/user/profile" class="navbar-username" style="text-decoration:none;color:inherit;display:flex;align-items:center;gap:0.45rem">
                <c:choose>
                    <c:when test="${not empty currentUser.avatarUrl}">
                        <img src="${currentUser.avatarUrl}" alt="Avatar" style="width:40px;height:40px;border-radius:50%;object-fit:cover;border:1px solid var(--border)">
                    </c:when>
                    <c:when test="${not empty user.avatarUrl}">
                        <img src="${user.avatarUrl}" alt="Avatar" style="width:28px;height:28px;border-radius:50%;object-fit:cover;border:1px solid var(--border)">
                    </c:when>
                </c:choose>
                <sec:authentication property="name"/>
            </a>
            <form action="/auth/logout" method="post" style="display:inline;margin:0">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="btn-logout">Đăng xuất</button>
            </form>
        </sec:authorize>
    </div>
</nav>
