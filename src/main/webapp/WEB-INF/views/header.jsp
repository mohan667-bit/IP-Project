<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/login">Bus Ticket Booking</a>
    <div class="nav-links">
        <c:choose>
            <c:when test="${not empty sessionScope.loggedUser}">
                <c:if test="${sessionScope.loggedUser.role == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a>
                    <a href="${pageContext.request.contextPath}/admin/buses">Buses</a>
                    <a href="${pageContext.request.contextPath}/admin/routes">Routes</a>
                    <a href="${pageContext.request.contextPath}/admin/schedules">Schedules</a>
                    <a href="${pageContext.request.contextPath}/admin/bookings">Bookings</a>
                </c:if>
                <c:if test="${sessionScope.loggedUser.role == 'USER'}">
                    <a href="${pageContext.request.contextPath}/user/search">Search Buses</a>
                    <a href="${pageContext.request.contextPath}/user/my-tickets">My Tickets</a>
                </c:if>
                <span class="user-badge">
                    <c:out value="${sessionScope.loggedUser.username}"/> (<c:out value="${sessionScope.loggedUser.role}"/>)
                </span>
                <a href="${pageContext.request.contextPath}/logout">Logout</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login">Login</a>
                <a href="${pageContext.request.contextPath}/register">Register</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>
