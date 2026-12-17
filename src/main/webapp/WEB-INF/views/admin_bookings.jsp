<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>All Bookings - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card mb-24">
        <h2>All Passenger Bookings</h2>
        <p>
            Active Tickets: <strong><c:out value="${bookedCount}"/></strong>
            &nbsp;|&nbsp;
            Total Confirmed Revenue: <strong>Rs. <c:out value="${totalRevenue}"/></strong>
        </p>
    </div>

    <div class="card">
        <c:choose>
            <c:when test="${empty tickets}">
                <p class="text-muted">No bookings found yet.</p>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ticket ID</th>
                                <th>User</th>
                                <th>Passenger</th>
                                <th>Route</th>
                                <th>Bus</th>
                                <th>Travel Date</th>
                                <th>Seats</th>
                                <th>Fare</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="t" items="${tickets}">
                                <tr>
                                    <td>#<c:out value="${t.id}"/></td>
                                    <td><c:out value="${t.username}"/></td>
                                    <td>
                                        <c:out value="${not empty t.passengerName ? t.passengerName : '-'}"/>
                                    </td>
                                    <td><c:out value="${t.source}"/> &rarr; <c:out value="${t.destination}"/></td>
                                    <td><c:out value="${t.busNo}"/></td>
                                    <td><c:out value="${t.travelDate}"/> <c:out value="${t.departureTime}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${t.status == 'CANCELLED'}">
                                                <span class="text-muted">Released</span>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="s" items="${t.seatNumbers}" varStatus="st">
                                                    S<c:out value="${s}"/><c:if test="${not st.last}">, </c:if>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>Rs. <c:out value="${t.totalFare}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${t.status == 'BOOKED'}">
                                                <span class="badge badge-booked">BOOKED</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-cancelled"><c:out value="${t.status}"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>
</body>
</html>
