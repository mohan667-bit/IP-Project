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

<section class="rb-hero">
    <h1>Book Bus Tickets Online</h1>
    <p>Compare buses, check live seat availability, and book your journey in seconds.</p>
</section>

<div class="rb-search-shell">
    <form action="${pageContext.request.contextPath}/user/search" method="get" class="rb-search-bar">
        <div class="form-group">
            <label for="source">From</label>
            <input type="text" id="source" name="source" list="sourceList"
                   value="<c:out value='${source}'/>" placeholder="Source city (e.g. Pune)">
            <datalist id="sourceList">
                <c:forEach var="city" items="${sourceCities}">
                    <option value="<c:out value='${city}'/>"/>
                </c:forEach>
            </datalist>
        </div>

        <button type="button" class="swap-btn" title="Swap cities" onclick="swapCities()">&#8644;</button>

        <div class="form-group">
            <label for="destination">To</label>
            <input type="text" id="destination" name="destination" list="destList"
                   value="<c:out value='${destination}'/>" placeholder="Destination (e.g. Mumbai)">
            <datalist id="destList">
                <c:forEach var="city" items="${destinationCities}">
                    <option value="<c:out value='${city}'/>"/>
                </c:forEach>
            </datalist>
        </div>

        <div class="form-group">
            <label for="travelDate">Date of Journey</label>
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

        <button type="submit" class="btn">SEARCH BUSES</button>
        <a class="btn btn-outline" href="${pageContext.request.contextPath}/user/search">Reset</a>
    </form>
</div>

<div class="container" style="margin-top:16px;">
    <c:if test="${not empty error}">
        <div class="alert alert-error"><c:out value="${error}"/></div>
    </c:if>

    <div class="results-header">
        <h2 style="margin:0;">
            <c:choose>
                <c:when test="${searched}">Matching Buses</c:when>
                <c:otherwise>Available Upcoming Buses</c:otherwise>
            </c:choose>
        </h2>
        <span class="text-muted" style="margin:0;">
            <strong><c:out value="${totalCount}"/></strong> bus(es) found
        </span>
    </div>

    <c:choose>
        <c:when test="${empty schedules}">
            <div class="card">
                <p class="text-muted" style="margin:0;">No buses found for this route and date. Try clicking Reset to view all upcoming buses.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="bus-list">
                <c:forEach var="s" items="${schedules}">
                    <div class="bus-card">
                        <div>
                            <div class="bus-operator"><c:out value="${s.busNo}"/></div>
                            <span class="bus-type-pill"><c:out value="${s.busType}"/></span>
                            <span class="bus-type-pill"><c:out value="${s.distanceKm}"/> km</span>
                        </div>

                        <div class="route-visual">
                            <div class="city-block">
                                <div class="time"><c:out value="${s.departureTime}"/></div>
                                <div class="city"><c:out value="${s.source}"/></div>
                            </div>
                            <div class="route-line">
                                <div class="meta"><c:out value="${s.travelDate}"/></div>
                                <div class="dots"></div>
                                <div class="meta">Direct</div>
                            </div>
                            <div class="city-block" style="text-align:right;">
                                <div class="time">&rarr;</div>
                                <div class="city"><c:out value="${s.destination}"/></div>
                            </div>
                        </div>

                        <div class="fare-block">
                            <div class="fare-sub">Starts from</div>
                            <div class="fare-amount">&#8377;<c:out value="${s.fare}"/></div>
                        </div>

                        <div class="seat-cta">
                            <div>
                                <c:choose>
                                    <c:when test="${s.availableSeats == 0}">
                                        <span class="seats-pill sold">Sold Out</span>
                                    </c:when>
                                    <c:when test="${s.availableSeats <= 8}">
                                        <span class="seats-pill low"><c:out value="${s.availableSeats}"/> Seats Left</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="seats-pill"><c:out value="${s.availableSeats}"/> / <c:out value="${s.totalSeats}"/> Seats</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <c:if test="${s.availableSeats > 0}">
                                <a class="btn btn-sm" href="${pageContext.request.contextPath}/user/book?scheduleId=${s.id}">
                                    VIEW SEATS
                                </a>
                            </c:if>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <c:if test="${totalPages > 1}">
                <div class="pagination card" style="padding:14px 20px;">
                    <div>
                        Page <strong><c:out value="${currentPage}"/></strong> of
                        <strong><c:out value="${totalPages}"/></strong>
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
                            <a class="btn btn-sm btn-outline" href="${prevUrl}">&laquo; Previous</a>
                        </c:if>
                        <c:if test="${currentPage < totalPages}">
                            <c:url var="nextUrl" value="/user/search">
                                <c:param name="source" value="${source}"/>
                                <c:param name="destination" value="${destination}"/>
                                <c:param name="travelDate" value="${travelDate}"/>
                                <c:param name="sort" value="${sort}"/>
                                <c:param name="page" value="${currentPage + 1}"/>
                            </c:url>
                            <a class="btn btn-sm btn-outline" href="${nextUrl}">Next &raquo;</a>
                        </c:if>
                    </div>
                </div>
            </c:if>
        </c:otherwise>
    </c:choose>
</div>

<script>
    function swapCities() {
        const src = document.getElementById("source");
        const dst = document.getElementById("destination");
        const tmp = src.value;
        src.value = dst.value;
        dst.value = tmp;
    }
</script>
</body>
</html>
