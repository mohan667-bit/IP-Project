<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="auth-wrapper">
        <div class="auth-banner">
            <div>
                <h2>Join &amp; Travel Smarter</h2>
                <p>Create your free passenger account in seconds and manage all your bus journeys from one place.</p>
                <ul class="auth-perks">
                    <li>&#10003; View seat maps before booking</li>
                    <li>&#10003; One-click ticket cancellation</li>
                    <li>&#10003; Print boarding passes anytime</li>
                </ul>
            </div>
            <p style="font-size:12px;opacity:0.8;margin-top:24px;">Secure SHA-256 Account Protection</p>
        </div>

        <div class="auth-form-panel">
            <h2>Create Account</h2>
            <p class="text-muted" style="margin-top:0;margin-bottom:18px;">Register as a passenger.</p>

            <c:if test="${not empty error}">
                <div class="alert alert-error"><c:out value="${error}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="post">
                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username"
                           value="<c:out value='${username}'/>" placeholder="Minimum 3 characters" required>
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" placeholder="Minimum 4 characters" required>
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Re-enter password" required>
                </div>
                <button type="submit" class="btn btn-block">CREATE ACCOUNT</button>
            </form>

            <p class="text-muted">
                Already registered? <a href="${pageContext.request.contextPath}/login" style="color:var(--rb-red);font-weight:700;">Sign in here</a>
            </p>
        </div>
    </div>
</div>
</body>
</html>
