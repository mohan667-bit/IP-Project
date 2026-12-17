<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Schedules - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card mb-24">
        <h2>
            <c:choose>
                <c:when test="${not empty editSchedule}">Edit Schedule #<c:out value="${editSchedule.id}"/></c:when>
                <c:otherwise>Add Schedule</c:otherwise>
            </c:choose>
        </h2>

        <c:if test="${param.msg == 'added'}">
            <div class="alert alert-success">Schedule added successfully.</div>
        </c:if>
        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success">Schedule updated successfully.</div>
        </c:if>
        <c:if test="${param.msg == 'deleted'}">
            <div class="alert alert-success">Schedule deleted successfully.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <c:choose>
            <c:when test="${empty buses or empty routes}">
                <p class="text-muted">Please add at least one bus and one route before creating a schedule.</p>
            </c:when>
            <c:otherwise>
                <form action="${pageContext.request.contextPath}/admin/schedules" method="post" class="form-row">
                    <c:choose>
                        <c:when test="${not empty editSchedule}">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="id" value="${editSchedule.id}">
                        </c:when>
                        <c:otherwise>
                            <input type="hidden" name="action" value="add">
                        </c:otherwise>
                    </c:choose>

                    <div class="form-group">
                        <label for="busId">Bus</label>
                        <select id="busId" name="busId" required>
                            <c:forEach var="bus" items="${buses}">
                                <option value="${bus.id}"
                                        <c:if test="${not empty editSchedule and editSchedule.busId == bus.id}">selected</c:if>>
                                    <c:out value="${bus.busNo}"/> (<c:out value="${bus.busType}"/>, <c:out value="${bus.totalSeats}"/> seats)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="routeId">Route</label>
                        <select id="routeId" name="routeId" required>
                            <c:forEach var="route" items="${routes}">
                                <option value="${route.id}"
                                        <c:if test="${not empty editSchedule and editSchedule.routeId == route.id}">selected</c:if>>
                                    <c:out value="${route.source}"/> &rarr; <c:out value="${route.destination}"/> (<c:out value="${route.distanceKm}"/> km)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="travelDate">Travel Date</label>
                        <input type="date" id="travelDate" name="travelDate"
                               value="${editSchedule.travelDate}" required>
                    </div>
                    <div class="form-group">
                        <label for="departureTime">Departure Time</label>
                        <input type="time" id="departureTime" name="departureTime"
                               value="${editSchedule.departureTime}" required>
                    </div>
                    <div class="form-group">
                        <label for="fare">Fare (Rs.)</label>
                        <input type="number" id="fare" name="fare" step="0.01" min="1"
                               value="${editSchedule.fare}" placeholder="500" required>
                    </div>
                    <button type="submit" class="btn">
                        <c:choose>
                            <c:when test="${not empty editSchedule}">Update Schedule</c:when>
                            <c:otherwise>Add Schedule</c:otherwise>
                        </c:choose>
                    </button>
                    <c:if test="${not empty editSchedule}">
                        <a class="btn btn-secondary" href="${pageContext.request.contextPath}/admin/schedules">Cancel</a>
                    </c:if>
                </form>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="card">
        <h3>All Schedules</h3>
        <c:choose>
            <c:when test="${empty schedules}">
                <p class="text-muted">No schedules found.</p>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Bus</th>
                                <th>Route</th>
                                <th>Date</th>
                                <th>Departure</th>
                                <th>Fare</th>
                                <th>Available</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="s" items="${schedules}">
                                <tr>
                                    <td><c:out value="${s.id}"/></td>
                                    <td><c:out value="${s.busNo}"/> (<c:out value="${s.busType}"/>)</td>
                                    <td><c:out value="${s.source}"/> &rarr; <c:out value="${s.destination}"/></td>
                                    <td><c:out value="${s.travelDate}"/></td>
                                    <td><c:out value="${s.departureTime}"/></td>
                                    <td>Rs. <c:out value="${s.fare}"/></td>
                                    <td><c:out value="${s.availableSeats}"/> / <c:out value="${s.totalSeats}"/></td>
                                    <td class="actions-cell">
                                        <a class="btn btn-edit"
                                           href="${pageContext.request.contextPath}/admin/schedules?editId=${s.id}">Edit</a>
                                        <form action="${pageContext.request.contextPath}/admin/schedules" method="post"
                                              onsubmit="return confirm('Delete this schedule?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${s.id}">
                                            <button type="submit" class="btn btn-danger">Delete</button>
                                        </form>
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
