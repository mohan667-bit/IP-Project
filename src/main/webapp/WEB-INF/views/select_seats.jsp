<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Select Seats - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="trip-banner">
        <div>
            <h2><c:out value="${schedule.source}"/> &rarr; <c:out value="${schedule.destination}"/></h2>
            <div class="meta">
                <c:out value="${schedule.busNo}"/> (<c:out value="${schedule.busType}"/>)
                &nbsp;&bull;&nbsp;
                <c:out value="${schedule.travelDate}"/> at <c:out value="${schedule.departureTime}"/>
            </div>
        </div>
        <div style="text-align:right;">
            <div style="font-size:12px;color:#d1d5db;">Fare per seat</div>
            <div style="font-size:22px;font-weight:800;">&#8377;<c:out value="${schedule.fare}"/></div>
        </div>
    </div>

    <c:if test="${isPast}">
        <div class="alert alert-error">This trip has already departed. Booking is closed.</div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-error"><c:out value="${error}"/></div>
    </c:if>

    <form action="${pageContext.request.contextPath}/user/book" method="post">
        <input type="hidden" name="scheduleId" value="${schedule.id}">

        <div class="seat-workspace">
            <div class="card">
                <h3>Choose Your Seats</h3>
                <div class="seat-legend">
                    <div class="legend-item"><span class="legend-box available"></span> Available</div>
                    <div class="legend-item"><span class="legend-box selected"></span> Selected</div>
                    <div class="legend-item"><span class="legend-box booked"></span> Booked</div>
                </div>

                <div class="bus-cabin">
                    <div class="bus-front">
                        <span>Entry</span>
                        <span style="display:inline-flex;align-items:center;gap:6px;">
                            Driver
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2"/>
                                <path d="M12 14v7M3.6 9h16.8"/>
                            </svg>
                        </span>
                    </div>
                    <div class="seat-grid">
                        <c:forEach var="seatNo" begin="1" end="${schedule.totalSeats}">
                            <div class="seat-option ${seatNo % 4 == 2 ? 'seat-aisle-right' : ''}">
                                <input type="checkbox"
                                       id="seat-${seatNo}"
                                       name="seat"
                                       value="${seatNo}"
                                       onchange="updateSummary()"
                                       <c:if test="${seatTaken[seatNo] or isPast}">disabled</c:if>>
                                <label class="seat-label" for="seat-${seatNo}">S<c:out value="${seatNo}"/></label>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>

            <div class="card">
                <h3>Passenger &amp; Fare Summary</h3>

                <div class="form-group">
                    <label for="passengerName">Primary Passenger Name</label>
                    <input type="text" id="passengerName" name="passengerName"
                           value="<c:out value='${not empty passengerName ? passengerName : sessionScope.loggedUser.username}'/>"
                           <c:if test="${isPast}">disabled</c:if>
                           required>
                </div>

                <div class="booking-summary">
                    <div class="summary-line">
                        <span>Selected Seats</span>
                        <strong id="selectedList">None</strong>
                    </div>
                    <div class="summary-line">
                        <span>Seat Count</span>
                        <strong id="seatCount">0</strong>
                    </div>
                    <div class="summary-line">
                        <span>Price per Seat</span>
                        <span>&#8377;<c:out value="${schedule.fare}"/></span>
                    </div>
                    <div class="summary-line summary-total">
                        <span>Total Amount</span>
                        <span style="color:var(--rb-red);">&#8377;<span id="totalFare">0.00</span></span>
                    </div>
                </div>

                <button type="submit" class="btn btn-block" <c:if test="${isPast}">disabled</c:if>>
                    PROCEED TO BOOK
                </button>
                <a class="btn btn-outline btn-block" style="margin-top:10px;"
                   href="${pageContext.request.contextPath}/user/search">
                    &larr; Back to Bus List
                </a>
            </div>
        </div>
    </form>
</div>

<script>
    const farePerSeat = Number("${schedule.fare}");
    function updateSummary() {
        const checked = Array.from(document.querySelectorAll('input[name="seat"]:checked'))
            .map(cb => cb.value);
        document.getElementById("selectedList").textContent =
            checked.length > 0 ? checked.map(s => "S" + s).join(", ") : "None";
        document.getElementById("seatCount").textContent = checked.length;
        document.getElementById("totalFare").textContent =
            (checked.length * farePerSeat).toFixed(2);
    }
</script>
</body>
</html>
