<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card mb-24">
        <h2>Admin Dashboard</h2>
        <p>Welcome, <strong><c:out value="${sessionScope.loggedUser.username}"/></strong>. Overview of fleet, schedules, and bookings.</p>

        <div class="grid">
            <div class="menu-box">
                <h3>Buses</h3>
                <div class="stat-number"><c:out value="${busCount}"/></div>
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/admin/buses">Manage Buses</a>
            </div>
            <div class="menu-box">
                <h3>Routes</h3>
                <div class="stat-number"><c:out value="${routeCount}"/></div>
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/admin/routes">Manage Routes</a>
            </div>
            <div class="menu-box">
                <h3>Schedules</h3>
                <div class="stat-number"><c:out value="${scheduleCount}"/></div>
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/admin/schedules">Manage Schedules</a>
            </div>
            <div class="menu-box">
                <h3>Active Bookings</h3>
                <div class="stat-number"><c:out value="${bookedCount}"/></div>
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/admin/bookings">View Bookings</a>
            </div>
            <div class="menu-box">
                <h3>Total Revenue</h3>
                <div class="stat-number">Rs. <c:out value="${totalRevenue}"/></div>
                <span class="text-muted">Confirmed bookings</span>
            </div>
        </div>
    </div>

    <div class="card">
        <h3>Bookings &amp; Revenue by Route</h3>
        <c:choose>
            <c:when test="${empty routeStats}">
                <p class="text-muted">No routes available yet.</p>
            </c:when>
            <c:otherwise>
                <div class="chart-wrap">
                    <canvas id="routeChart"></canvas>
                </div>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Route</th>
                                <th>Confirmed Tickets</th>
                                <th>Revenue</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="st" items="${routeStats}">
                                <tr>
                                    <td><c:out value="${st.routeLabel}"/></td>
                                    <td><c:out value="${st.bookingCount}"/></td>
                                    <td>Rs. <c:out value="${st.revenue}"/></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<c:if test="${not empty routeStats}">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        if (typeof Chart !== "undefined") {
            const labels = [
                <c:forEach var="st" items="${routeStats}" varStatus="loop">
                    "<c:out value='${st.routeLabel}'/>"<c:if test="${not loop.last}">,</c:if>
                </c:forEach>
            ];
            const counts = [
                <c:forEach var="st" items="${routeStats}" varStatus="loop">
                    ${st.bookingCount}<c:if test="${not loop.last}">,</c:if>
                </c:forEach>
            ];
            new Chart(document.getElementById("routeChart"), {
                type: "bar",
                data: {
                    labels: labels,
                    datasets: [{
                        label: "Confirmed Bookings",
                        data: counts,
                        backgroundColor: "#2563eb",
                        borderRadius: 5
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: { beginAtZero: true, ticks: { stepSize: 1 } }
                    }
                }
            });
        }
    </script>
</c:if>
</body>
</html>
