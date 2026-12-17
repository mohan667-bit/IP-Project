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
    <div class="card">
        <h2>Select Seats</h2>

        <div class="trip-summary">
            <div><strong>Route:</strong> <c:out value="${schedule.source}"/> &rarr; <c:out value="${schedule.destination}"/></div>
            <div><strong>Bus:</strong> <c:out value="${schedule.busNo}"/> (<c:out value="${schedule.busType}"/>)</div>
            <div><strong>Date:</strong> <c:out value="${schedule.travelDate}"/></div>
            <div><strong>Time:</strong> <c:out value="${schedule.departureTime}"/></div>
            <div><strong>Fare / Seat:</strong> Rs. <c:out value="${schedule.fare}"/></div>
        </div>

        <c:if test="${isPast}">
            <div class="alert alert-error">This trip has already departed. Booking is closed.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <div class="seat-legend">
            <div class="legend-item"><span class="legend-box available"></span> Available</div>
            <div class="legend-item"><span class="legend-box selected"></span> Selected</div>
            <div class="legend-item"><span class="legend-box booked"></span> Already Booked</div>
        </div>

        <form action="${pageContext.request.contextPath}/user/book" method="post">
            <input type="hidden" name="scheduleId" value="${schedule.id}">

            <div class="form-group" style="max-width: 340px;">
                <label for="passengerName">Passenger Name</label>
                <input type="text" id="passengerName" name="passengerName"
                       value="<c:out value='${not empty passengerName ? passengerName : sessionScope.loggedUser.username}'/>"
                       <c:if test="${isPast}">disabled</c:if>
                       required>
            </div>

            <div class="bus-cabin">
                <div class="bus-front">Front / Driver &rarr;</div>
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

            <div class="booking-summary">
                Selected Seats: <strong id="selectedList">None</strong>
                &nbsp;|&nbsp;
                Total Fare: <strong>Rs. <span id="totalFare">0.00</span></strong>
            </div>

            <button type="submit" class="btn" <c:if test="${isPast}">disabled</c:if>>Confirm Booking</button>
            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/search">Back to Search</a>
        </form>
    </div>
</div>

<script>
    const farePerSeat = Number("${schedule.fare}");
    function updateSummary() {
        const checked = Array.from(document.querySelectorAll('input[name="seat"]:checked'))
            .map(cb => cb.value);
        document.getElementById("selectedList").textContent =
            checked.length > 0 ? checked.map(s => "S" + s).join(", ") : "None";
        document.getElementById("totalFare").textContent =
            (checked.length * farePerSeat).toFixed(2);
    }
</script>
</body>
</html>
