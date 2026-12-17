<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Search Buses - Bus Ticket Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="container">
    <div class="card mb-24">
        <h2>Search Buses</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/user/search" method="get" class="form-row">
            <div class="form-group">
                <label for="source">From (Source)</label>
                <input type="text" id="source" name="source" list="sourceList"
                       value="<c:out value='${source}'/>" placeholder="e.g. Pune">
                <datalist id="sourceList">
                    <c:forEach var="city" items="${sourceCities}">
                        <option value="<c:out value='${city}'/>"/>
                    </c:forEach>
                </datalist>
            </div>
            <div class="form-group">
                <label for="destination">To (Destination)</label>
                <input type="text" id="destination" name="destination" list="destList"
                       value="<c:out value='${destination}'/>" placeholder="e.g. Mumbai">
                <datalist id="destList">
                    <c:forEach var="city" items="${destinationCities}">
                        <option value="<c:out value='${city}'/>"/>
                    </c:forEach>
                </datalist>
            </div>
            <div class="form-group">
                <label for="travelDate">Travel Date</label>
                <input type="date" id="travelDate" name="travelDate" value="<c:out value='${travelDate}'/>">
            </div>
            <div class="form-group">
                <label for="sort">Sort By</label>
                <select id="sort" name="sort">
                    <option value="time_asc" <c:if test="${sort == 'time_asc'}">selected</c:if>>Earliest Departure</option>
                    <option value="fare_asc" <c:if test="${sort == 'fare_asc'}">selected</c:if>>Fare: Low to High</option>
                    <option value="fare_desc" <c:if test="${sort == 'fare_desc'}">selected</c:if>>Fare: High to Low</option>
                    <option value="seats_desc" <c:if test="${sort == 'seats_desc'}">selected</c:if>>Most Seats Left</option>
                </select>
            </div>
            <button type="submit" class="btn">Search</button>
            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/search">Reset</a>
        </form>
    </div>

    <div class="card">
        <h3>
            <c:choose>
                <c:when test="${searched}">Matching Buses</c:when>
                <c:otherwise>Upcoming Buses</c:otherwise>
            </c:choose>
        </h3>

        <c:choose>
            <c:when test="${empty schedules}">
                <p class="text-muted">No buses found for the selected route and date.</p>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Bus</th>
                                <th>Route</th>
                                <th>Date</th>
                                <th>Departure</th>
                                <th>Fare</th>
                                <th>Available Seats</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="s" items="${schedules}">
                                <tr>
                                    <td><c:out value="${s.busNo}"/> (<c:out value="${s.busType}"/>)</td>
                                    <td><c:out value="${s.source}"/> &rarr; <c:out value="${s.destination}"/></td>
                                    <td><c:out value="${s.travelDate}"/></td>
                                    <td><c:out value="${s.departureTime}"/></td>
                                    <td>Rs. <c:out value="${s.fare}"/></td>
                                    <td><c:out value="${s.availableSeats}"/> / <c:out value="${s.totalSeats}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.availableSeats > 0}">
                                                <a class="btn btn-sm"
                                                   href="${pageContext.request.contextPath}/user/book?scheduleId=${s.id}">
                                                    Select Seats
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted">Sold Out</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <c:if test="${totalPages > 1}">
                    <div class="pagination">
                        <div>
                            Page <strong><c:out value="${currentPage}"/></strong> of
                            <strong><c:out value="${totalPages}"/></strong>
                            (<c:out value="${totalCount}"/> schedules)
                        </div>
                        <div class="actions-cell">
                            <c:if test="${currentPage > 1}">
                                <c:url var="prevUrl" value="/user/search">
                                    <c:param name="source" value="${source}"/>
                                    <c:param name="destination" value="${destination}"/>
                                    <c:param name="travelDate" value="${travelDate}"/>
                                    <c:param name="sort" value="${sort}"/>
                                    <c:param name="page" value="${currentPage - 1}"/>
                                </c:url>
                                <a class="btn btn-sm btn-secondary" href="${prevUrl}">&laquo; Previous</a>
                            </c:if>
                            <c:if test="${currentPage < totalPages}">
                                <c:url var="nextUrl" value="/user/search">
                                    <c:param name="source" value="${source}"/>
                                    <c:param name="destination" value="${destination}"/>
                                    <c:param name="travelDate" value="${travelDate}"/>
                                    <c:param name="sort" value="${sort}"/>
                                    <c:param name="page" value="${currentPage + 1}"/>
                                </c:url>
                                <a class="btn btn-sm btn-secondary" href="${nextUrl}">Next &raquo;</a>
                            </c:if>
                        </div>
                    </div>
                </c:if>
            </c:otherwise>
        </c:choose>
    </div>
</div>
</body>
</html>
