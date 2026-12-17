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
    <div class="auth-wrapper">
        <div class="auth-banner">
            <div>
                <h2>India's Smart Bus Ticket Portal</h2>
                <p>Search routes across cities, pick your exact window seat, and download instant e-tickets.</p>
                <ul class="auth-perks">
                    <li>&#10003; Live 2 + Aisle + 2 Seat Selection</li>
                    <li>&#10003; Zero Double-Booking (Atomic JDBC TX)</li>
                    <li>&#10003; Instant Printable E-Tickets &amp; Easy Cancel</li>
                </ul>
            </div>
            <p style="font-size:12px;opacity:0.8;margin-top:24px;">Servlet 6 &bull; JSP &bull; JSTL &bull; MySQL</p>
        </div>

        <div class="auth-form-panel">
            <h2>Sign in to book</h2>
            <p class="text-muted" style="margin-top:0;margin-bottom:18px;">Enter your credentials to continue.</p>

            <c:if test="${param.registered == '1'}">
                <div class="alert alert-success">Registration successful. Please log in.</div>
            </c:if>
            <c:if test="${param.loggedOut == '1'}">
                <div class="alert alert-success">You have been logged out safely.</div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-error"><c:out value="${error}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username"
                           value="<c:out value='${username}'/>" placeholder="Enter username" required>
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" placeholder="Enter password" required>
                </div>
                <button type="submit" class="btn btn-block">LOGIN</button>
            </form>

            <div class="demo-box">
                Quick Demo Accounts (click to fill):
                <div class="demo-chips">
                    <button type="button" class="demo-chip" onclick="fillDemo('john','john123')">Passenger: john</button>
                    <button type="button" class="demo-chip" onclick="fillDemo('admin','admin123')">Admin: admin</button>
                </div>
            </div>

            <p class="text-muted">
                New passenger? <a href="${pageContext.request.contextPath}/register" style="color:var(--rb-red);font-weight:700;">Create an account</a>
            </p>
        </div>
    </div>
</div>

<script>
    function fillDemo(u, p) {
        document.getElementById("username").value = u;
        document.getElementById("password").value = p;
    }
</script>
</body>
</html>
