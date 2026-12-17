<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/login">
        <span class="brand-icon" aria-hidden="true">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M8 6v6"/><path d="M15 6v6"/><path d="M2 12h19.6"/>
                <path d="M18 18h3s.5-1.7.8-2.8c.1-.4.2-.8.2-1.2 0-.4-.1-.8-.2-1.2l-1.4-5C20.1 6.8 19.1 6 18 6H4a2 2 0 0 0-2 2v10h3"/>
                <circle cx="7" cy="18" r="2"/><path d="M9 18h5"/><circle cx="16" cy="18" r="2"/>
            </svg>
        </span>
        <span>redBus<span style="color:#1e2330;font-weight:600;font-size:13px;margin-left:6px;">College Clone</span></span>
    </a>

    <div class="nav-links">
        <c:choose>
            <c:when test="${not empty sessionScope.loggedUser}">
                <c:if test="${sessionScope.loggedUser.role == 'ADMIN'}">
                    <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a>
                    <a class="nav-link" href="${pageContext.request.contextPath}/admin/buses">Buses</a>
                    <a class="nav-link" href="${pageContext.request.contextPath}/admin/routes">Routes</a>
                    <a class="nav-link" href="${pageContext.request.contextPath}/admin/schedules">Schedules</a>
                    <a class="nav-link" href="${pageContext.request.contextPath}/admin/bookings">Bookings</a>
                </c:if>
                <c:if test="${sessionScope.loggedUser.role == 'USER'}">
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/search">Bus Tickets</a>
                    <a class="nav-link" href="${pageContext.request.contextPath}/user/my-tickets">My Bookings</a>
                </c:if>
                <span class="user-badge">
                    <c:out value="${sessionScope.loggedUser.username}"/> &bull; <c:out value="${sessionScope.loggedUser.role}"/>
                </span>
                <a class="logout-link" href="${pageContext.request.contextPath}/logout">Logout</a>
            </c:when>
            <c:otherwise>
                <a class="nav-link" href="${pageContext.request.contextPath}/login">Login</a>
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/register">Sign Up</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>
