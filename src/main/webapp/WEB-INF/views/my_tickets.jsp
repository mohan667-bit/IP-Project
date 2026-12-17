<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Tickets - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card">
        <h2>My Tickets</h2>

        <c:if test="${not empty param.booked}">
            <div class="alert alert-success">
                Ticket <strong>#<c:out value="${param.booked}"/></strong> booked successfully!
            </div>
        </c:if>
        <c:if test="${param.msg == 'cancelled'}">
            <div class="alert alert-success">
                Ticket cancelled and seats released.
            </div>
        </c:if>
        <c:if test="${param.err == 'notfound'}">
            <div class="alert alert-error">Ticket not found.</div>
        </c:if>
        <c:if test="${param.err == 'invalid'}">
            <div class="alert alert-error">Unable to cancel this ticket.</div>
        </c:if>

        <c:choose>
            <c:when test="${empty tickets}">
                <p class="text-muted">
                    You have not booked any tickets yet.
                    <a href="${pageContext.request.contextPath}/user/search">Search buses</a> to book one.
                </p>
            </c:when>
            <c:otherwise>
                <table>
                    <thead>
                        <tr>
                            <th>Ticket ID</th>
                            <th>Route</th>
                            <th>Bus</th>
                            <th>Date &amp; Time</th>
                            <th>Seats</th>
                            <th>Total Fare</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="t" items="${tickets}">
                            <tr>
                                <td>#<c:out value="${t.id}"/></td>
                                <td><c:out value="${t.source}"/> &rarr; <c:out value="${t.destination}"/></td>
                                <td><c:out value="${t.busNo}"/> (<c:out value="${t.busType}"/>)</td>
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
                                <td class="actions-cell">
                                    <a class="btn btn-sm btn-secondary"
                                       href="${pageContext.request.contextPath}/user/ticket?id=${t.id}">
                                        View
                                    </a>
                                    <c:if test="${t.status == 'BOOKED'}">
                                        <form action="${pageContext.request.contextPath}/user/cancel" method="post"
                                              onsubmit="return confirm('Cancel ticket #${t.id} and release seats?');">
                                            <input type="hidden" name="ticketId" value="${t.id}">
                                            <button type="submit" class="btn btn-danger">Cancel</button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </c:otherwise>
        </c:choose>
    </div>
</div>
</body>
</html>
