<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card auth-card">
        <h2>Login</h2>

        <c:if test="${param.registered == '1'}">
            <div class="alert alert-success">Registration successful. Please log in.</div>
        </c:if>
        <c:if test="${param.loggedOut == '1'}">
            <div class="alert alert-success">You have been logged out.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label for="username">Username</label>
                <input type="text" id="username" name="username" value="<c:out value='${username}'/>" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" required>
            </div>
            <button type="submit" class="btn btn-block">Login</button>
        </form>

        <p class="text-muted">
            New user? <a href="${pageContext.request.contextPath}/register">Register here</a>
        </p>
    </div>
</div>
</body>
</html>
