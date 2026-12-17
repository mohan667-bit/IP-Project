package com.app.servlet;

import com.app.dao.RouteDao;
import com.app.dao.ScheduleDao;
import com.app.model.Route;
import com.app.model.Schedule;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Lets passengers search buses with route suggestions, sorting, and pagination.
 */
@WebServlet("/user/search")
public class UserSearchServlet extends HttpServlet {

    private static final int PAGE_SIZE = 5;

    private final ScheduleDao scheduleDao = new ScheduleDao();
    private final RouteDao routeDao = new RouteDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String source = trim(req.getParameter("source"));
        String destination = trim(req.getParameter("destination"));
        String travelDateParam = trim(req.getParameter("travelDate"));
        String sortBy = trim(req.getParameter("sort"));
        if (sortBy.isEmpty()) {
            sortBy = "time_asc";
        }

        int page = 1;
        String pageParam = trim(req.getParameter("page"));
        if (!pageParam.isEmpty()) {
            try {
                page = Math.max(1, Integer.parseInt(pageParam));
            } catch (NumberFormatException ignored) {
            }
        }

        boolean anyFilter = !source.isEmpty() || !destination.isEmpty() || !travelDateParam.isEmpty();
        boolean allFilters = !source.isEmpty() && !destination.isEmpty() && !travelDateParam.isEmpty();

        req.setAttribute("source", source);
        req.setAttribute("destination", destination);
        req.setAttribute("travelDate", travelDateParam);
        req.setAttribute("sort", sortBy);

        try {
            loadCitySuggestions(req);

            int totalCount;
            List<Schedule> schedules;

            if (allFilters) {
                try {
                    Date travelDate = Date.valueOf(travelDateParam);
                    totalCount = scheduleDao.countSearch(source, destination, travelDate);
                    int totalPages = Math.max(1, (int) Math.ceil((double) totalCount / PAGE_SIZE));
                    page = Math.min(page, totalPages);
                    int offset = (page - 1) * PAGE_SIZE;

                    schedules = scheduleDao.searchPaginated(
                            source, destination, travelDate, sortBy, PAGE_SIZE, offset);
                    req.setAttribute("searched", Boolean.TRUE);
                    req.setAttribute("totalPages", totalPages);
                } catch (IllegalArgumentException e) {
                    req.setAttribute("error", "Please enter a valid travel date.");
                    totalCount = scheduleDao.countUpcoming();
                    int totalPages = Math.max(1, (int) Math.ceil((double) totalCount / PAGE_SIZE));
                    page = Math.min(page, totalPages);
                    schedules = scheduleDao.findUpcomingPaginated(sortBy, PAGE_SIZE, (page - 1) * PAGE_SIZE);
                    req.setAttribute("totalPages", totalPages);
                }
            } else {
                if (anyFilter) {
                    req.setAttribute("error", "Please fill in source, destination, and travel date.");
                }
                totalCount = scheduleDao.countUpcoming();
                int totalPages = Math.max(1, (int) Math.ceil((double) totalCount / PAGE_SIZE));
                page = Math.min(page, totalPages);
                schedules = scheduleDao.findUpcomingPaginated(sortBy, PAGE_SIZE, (page - 1) * PAGE_SIZE);
                req.setAttribute("totalPages", totalPages);
            }

            req.setAttribute("currentPage", page);
            req.setAttribute("totalCount", totalCount);
            req.setAttribute("schedules", schedules);
            req.getRequestDispatcher("/WEB-INF/views/search.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to search schedules", e);
        }
    }

    private void loadCitySuggestions(HttpServletRequest req) throws SQLException {
        List<Route> routes = routeDao.findAll();
        Set<String> sources = new LinkedHashSet<>();
        Set<String> destinations = new LinkedHashSet<>();
        for (Route r : routes) {
            sources.add(r.getSource());
            destinations.add(r.getDestination());
        }
        req.setAttribute("sourceCities", sources);
        req.setAttribute("destinationCities", destinations);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
