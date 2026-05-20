<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<nav class="navbar">
    <div class="navbar-brand">
        <a href="/user/dashboard">LearnAndQuiz</a>
    </div>
    <div class="navbar-menu">
        <a href="/user/dashboard">🏠 Dashboard</a>
        <a href="/learn">📚 Tài liệu</a>
        <sec:authorize access="hasRole('ADMIN')">
            <a href="/admin/dashboard">⚙️ Admin</a>
        </sec:authorize>
    </div>
    <%-- SEARCH BAR --%>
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
            <span class="navbar-username"><sec:authentication property="name"/></span>
            <form action="/auth/logout" method="post" style="display:inline;margin:0">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="btn-logout">Đăng xuất</button>
            </form>
        </sec:authorize>
    </div>
</nav>
