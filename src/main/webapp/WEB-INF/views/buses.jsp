<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Buses - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card mb-24">
        <h2>
            <c:choose>
                <c:when test="${not empty editBus}">Edit Bus #<c:out value="${editBus.id}"/></c:when>
                <c:otherwise>Add Bus</c:otherwise>
            </c:choose>
        </h2>

        <c:if test="${param.msg == 'added'}">
            <div class="alert alert-success">Bus added successfully.</div>
        </c:if>
        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success">Bus updated successfully.</div>
        </c:if>
        <c:if test="${param.msg == 'deleted'}">
            <div class="alert alert-success">Bus deleted successfully.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/admin/buses" method="post" class="form-row">
            <c:choose>
                <c:when test="${not empty editBus}">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="id" value="${editBus.id}">
                </c:when>
                <c:otherwise>
                    <input type="hidden" name="action" value="add">
                </c:otherwise>
            </c:choose>

            <div class="form-group">
                <label for="busNo">Bus Number</label>
                <input type="text" id="busNo" name="busNo"
                       value="<c:out value='${editBus.busNo}'/>"
                       placeholder="e.g. MH-12-EF-4004" required>
            </div>
            <div class="form-group">
                <label for="busType">Bus Type</label>
                <select id="busType" name="busType" required>
                    <option value="AC Sleeper" <c:if test="${editBus.busType == 'AC Sleeper'}">selected</c:if>>AC Sleeper</option>
                    <option value="Non-AC Sleeper" <c:if test="${editBus.busType == 'Non-AC Sleeper'}">selected</c:if>>Non-AC Sleeper</option>
                    <option value="AC Seater" <c:if test="${editBus.busType == 'AC Seater'}">selected</c:if>>AC Seater</option>
                    <option value="Non-AC Seater" <c:if test="${editBus.busType == 'Non-AC Seater'}">selected</c:if>>Non-AC Seater</option>
                </select>
            </div>
            <div class="form-group">
                <label for="totalSeats">Total Seats</label>
                <input type="number" id="totalSeats" name="totalSeats" min="1" max="100"
                       value="${not empty editBus and editBus.totalSeats > 0 ? editBus.totalSeats : 32}" required>
            </div>
            <button type="submit" class="btn">
                <c:choose>
                    <c:when test="${not empty editBus}">Update Bus</c:when>
                    <c:otherwise>Add Bus</c:otherwise>
                </c:choose>
            </button>
            <c:if test="${not empty editBus}">
                <a class="btn btn-secondary" href="${pageContext.request.contextPath}/admin/buses">Cancel</a>
            </c:if>
        </form>
    </div>

    <div class="card">
        <h3>All Buses</h3>
        <c:choose>
            <c:when test="${empty buses}">
                <p class="text-muted">No buses found.</p>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Bus Number</th>
                                <th>Type</th>
                                <th>Total Seats</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="bus" items="${buses}">
                                <tr>
                                    <td><c:out value="${bus.id}"/></td>
                                    <td><c:out value="${bus.busNo}"/></td>
                                    <td><c:out value="${bus.busType}"/></td>
                                    <td><c:out value="${bus.totalSeats}"/></td>
                                    <td class="actions-cell">
                                        <a class="btn btn-edit"
                                           href="${pageContext.request.contextPath}/admin/buses?editId=${bus.id}">Edit</a>
                                        <form action="${pageContext.request.contextPath}/admin/buses" method="post"
                                              onsubmit="return confirm('Delete this bus and its schedules?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${bus.id}">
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
