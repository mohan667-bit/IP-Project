<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Ticket #<c:out value="${ticket.id}"/> - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="ticket-box">
        <h2>Bus E-Ticket</h2>
        <div class="ticket-row">
            <strong>Ticket ID</strong>
            <span>#<c:out value="${ticket.id}"/></span>
        </div>
        <div class="ticket-row">
            <strong>Status</strong>
            <span><c:out value="${ticket.status}"/></span>
        </div>
        <div class="ticket-row">
            <strong>Passenger Name</strong>
            <span><c:out value="${not empty ticket.passengerName ? ticket.passengerName : sessionScope.loggedUser.username}"/></span>
        </div>
        <div class="ticket-row">
            <strong>Route</strong>
            <span><c:out value="${ticket.source}"/> &rarr; <c:out value="${ticket.destination}"/></span>
        </div>
        <div class="ticket-row">
            <strong>Bus</strong>
            <span><c:out value="${ticket.busNo}"/> (<c:out value="${ticket.busType}"/>)</span>
        </div>
        <div class="ticket-row">
            <strong>Travel Date &amp; Time</strong>
            <span><c:out value="${ticket.travelDate}"/> at <c:out value="${ticket.departureTime}"/></span>
        </div>
        <div class="ticket-row">
            <strong>Seat(s)</strong>
            <span>
                <c:choose>
                    <c:when test="${ticket.status == 'CANCELLED'}">Released (Cancelled)</c:when>
                    <c:otherwise>
                        <c:forEach var="s" items="${ticket.seatNumbers}" varStatus="st">
                            S<c:out value="${s}"/><c:if test="${not st.last}">, </c:if>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </span>
        </div>
        <div class="ticket-row">
            <strong>Total Fare</strong>
            <span><strong>Rs. <c:out value="${ticket.totalFare}"/></strong></span>
        </div>
        <div class="ticket-row" style="border-bottom: none;">
            <strong>Booked On</strong>
            <span><c:out value="${ticket.bookedOn}"/></span>
        </div>

        <div class="no-print" style="margin-top: 20px; display: flex; gap: 10px;">
            <button type="button" class="btn" onclick="window.print()">Print Ticket</button>
            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/my-tickets">Back to My Tickets</a>
        </div>
    </div>
</div>
</body>
</html>
