<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Bookings - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="results-header">
        <h2 style="margin:0;">My Bookings</h2>
        <a class="btn btn-sm" href="${pageContext.request.contextPath}/user/search">+ Book Another Bus</a>
    </div>

    <c:if test="${not empty param.booked}">
        <div class="alert alert-success">
            Booking confirmed! Your Ticket ID is <strong>#<c:out value="${param.booked}"/></strong>.
        </div>
    </c:if>
    <c:if test="${param.msg == 'cancelled'}">
        <div class="alert alert-success">
            Ticket cancelled and seats released successfully.
        </div>
    </c:if>
    <c:if test="${param.err == 'notfound'}">
        <div class="alert alert-error">Ticket not found.</div>
    </c:if>
    <c:if test="${param.err == 'invalid'}">
        <div class="alert alert-error">Unable to cancel this ticket (already cancelled or past travel date).</div>
    </c:if>

    <c:choose>
        <c:when test="${empty tickets}">
            <div class="card">
                <p class="text-muted" style="margin:0;">
                    You have no bookings yet.
                    <a href="${pageContext.request.contextPath}/user/search" style="color:var(--rb-red);font-weight:700;">Search buses</a> to book your first trip.
                </p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="ticket-cards">
                <c:forEach var="t" items="${tickets}">
                    <div class="ticket-card ${t.status == 'CANCELLED' ? 'cancelled' : ''}">
                        <div>
                            <div style="display:flex;align-items:center;gap:10px;margin-bottom:6px;">
                                <strong style="font-size:17px;">
                                    <c:out value="${t.source}"/> &rarr; <c:out value="${t.destination}"/>
                                </strong>
                                <c:choose>
                                    <c:when test="${t.status == 'BOOKED'}">
                                        <span class="badge badge-booked">CONFIRMED</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-cancelled"><c:out value="${t.status}"/></span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="text-muted" style="margin:0;">
                                Ticket <strong>#<c:out value="${t.id}"/></strong>
                                &nbsp;&bull;&nbsp;
                                <c:out value="${t.busNo}"/> (<c:out value="${t.busType}"/>)
                                &nbsp;&bull;&nbsp;
                                <c:out value="${t.travelDate}"/> at <c:out value="${t.departureTime}"/>
                            </div>
                            <div style="margin-top:8px;">
                                <c:choose>
                                    <c:when test="${t.status == 'CANCELLED'}">
                                        <span class="text-muted">Seats Released</span>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="s" items="${t.seatNumbers}">
                                            <span class="seat-chip">S<c:out value="${s}"/></span>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <div style="text-align:right;">
                            <div class="fare-amount" style="margin-bottom:8px;">&#8377;<c:out value="${t.totalFare}"/></div>
                            <div class="actions-cell" style="justify-content:flex-end;">
                                <a class="btn btn-sm btn-outline"
                                   href="${pageContext.request.contextPath}/user/ticket?id=${t.id}">
                                    View / Print
                                </a>
                                <c:if test="${t.status == 'BOOKED'}">
                                    <form action="${pageContext.request.contextPath}/user/cancel" method="post"
                                          onsubmit="return confirm('Cancel ticket #${t.id} and release seats?');">
                                        <input type="hidden" name="ticketId" value="${t.id}">
                                        <button type="submit" class="btn btn-danger">Cancel</button>
                                    </form>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
