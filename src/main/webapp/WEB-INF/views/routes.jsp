<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Routes - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card mb-24">
        <h2>
            <c:choose>
                <c:when test="${not empty editRoute}">Edit Route #<c:out value="${editRoute.id}"/></c:when>
                <c:otherwise>Add Route</c:otherwise>
            </c:choose>
        </h2>

        <c:if test="${param.msg == 'added'}">
            <div class="alert alert-success">Route added successfully.</div>
        </c:if>
        <c:if test="${param.msg == 'updated'}">
            <div class="alert alert-success">Route updated successfully.</div>
        </c:if>
        <c:if test="${param.msg == 'deleted'}">
            <div class="alert alert-success">Route deleted successfully.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/admin/routes" method="post" class="form-row">
            <c:choose>
                <c:when test="${not empty editRoute}">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="id" value="${editRoute.id}">
                </c:when>
                <c:otherwise>
                    <input type="hidden" name="action" value="add">
                </c:otherwise>
            </c:choose>

            <div class="form-group">
                <label for="source">Source City</label>
                <input type="text" id="source" name="source"
                       value="<c:out value='${editRoute.source}'/>"
                       placeholder="e.g. Pune" required>
            </div>
            <div class="form-group">
                <label for="destination">Destination City</label>
                <input type="text" id="destination" name="destination"
                       value="<c:out value='${editRoute.destination}'/>"
                       placeholder="e.g. Goa" required>
            </div>
            <div class="form-group">
                <label for="distanceKm">Distance (km)</label>
                <input type="number" id="distanceKm" name="distanceKm" min="1"
                       value="${not empty editRoute and editRoute.distanceKm > 0 ? editRoute.distanceKm : ''}"
                       placeholder="e.g. 450" required>
            </div>
            <button type="submit" class="btn">
                <c:choose>
                    <c:when test="${not empty editRoute}">Update Route</c:when>
                    <c:otherwise>Add Route</c:otherwise>
                </c:choose>
            </button>
            <c:if test="${not empty editRoute}">
                <a class="btn btn-secondary" href="${pageContext.request.contextPath}/admin/routes">Cancel</a>
            </c:if>
        </form>
    </div>

    <div class="card">
        <h3>All Routes</h3>
        <c:choose>
            <c:when test="${empty routes}">
                <p class="text-muted">No routes found.</p>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Source</th>
                                <th>Destination</th>
                                <th>Distance (km)</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="route" items="${routes}">
                                <tr>
                                    <td><c:out value="${route.id}"/></td>
                                    <td><c:out value="${route.source}"/></td>
                                    <td><c:out value="${route.destination}"/></td>
                                    <td><c:out value="${route.distanceKm}"/></td>
                                    <td class="actions-cell">
                                        <a class="btn btn-edit"
                                           href="${pageContext.request.contextPath}/admin/routes?editId=${route.id}">Edit</a>
                                        <form action="${pageContext.request.contextPath}/admin/routes" method="post"
                                              onsubmit="return confirm('Delete this route and its schedules?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${route.id}">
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
