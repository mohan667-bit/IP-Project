<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>E-Ticket #<c:out value="${ticket.id}"/> - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="ticket-box">
        <div class="ticket-pass-head">
            <div>
                <h2>Bus E-Ticket</h2>
                <div style="font-size:13px;opacity:0.9;">Ticket #<c:out value="${ticket.id}"/></div>
            </div>
            <span class="badge" style="background:#fff;color:var(--rb-red);">
                <c:out value="${ticket.status}"/>
            </span>
        </div>

        <div class="ticket-pass-body">
            <div class="ticket-row">
                <strong>Passenger Name</strong>
                <span><c:out value="${not empty ticket.passengerName ? ticket.passengerName : sessionScope.loggedUser.username}"/></span>
            </div>
            <div class="ticket-row">
                <strong>Route</strong>
                <span><strong><c:out value="${ticket.source}"/> &rarr; <c:out value="${ticket.destination}"/></strong></span>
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
                                <span class="seat-chip">S<c:out value="${s}"/></span>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </span>
            </div>
            <div class="ticket-row">
                <strong>Total Fare Paid</strong>
                <span style="font-size:18px;font-weight:800;color:var(--rb-red);">&#8377;<c:out value="${ticket.totalFare}"/></span>
            </div>
            <div class="ticket-row" style="border-bottom: none;">
                <strong>Booked On</strong>
                <span><c:out value="${ticket.bookedOn}"/></span>
            </div>

            <div class="no-print" style="margin-top: 22px; display: flex; gap: 10px;">
                <button type="button" class="btn" onclick="window.print()">Print E-Ticket</button>
                <a class="btn btn-outline" href="${pageContext.request.contextPath}/user/my-tickets">Back to My Bookings</a>
            </div>
        </div>
    </div>
</div>
</body>
</html>
