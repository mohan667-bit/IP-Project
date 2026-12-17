package com.app.servlet;

import com.app.dao.BusDao;
import com.app.dao.RouteDao;
import com.app.dao.ScheduleDao;
import com.app.model.Schedule;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Time;

/**
 * Admin CRUD servlet for managing bus schedules (add, edit, delete).
 */
@WebServlet("/admin/schedules")
public class AdminScheduleServlet extends HttpServlet {

    private final ScheduleDao scheduleDao = new ScheduleDao();
    private final BusDao busDao = new BusDao();
    private final RouteDao routeDao = new RouteDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String editIdParam = req.getParameter("editId");
        if (editIdParam != null && !editIdParam.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdParam.trim());
                Schedule editSchedule = scheduleDao.findByIdWithDetails(editId);
                if (editSchedule != null) {
                    req.setAttribute("editSchedule", editSchedule);
                }
            } catch (NumberFormatException ignored) {
            } catch (SQLException e) {
                throw new ServletException("Unable to load schedule for editing", e);
            }
        }
        renderPage(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        try {
            if ("delete".equals(action)) {
                handleDelete(req, res);
            } else if ("update".equals(action)) {
                handleSave(req, res, true);
            } else {
                handleSave(req, res, false);
            }
        } catch (SQLException e) {
            throw new ServletException("Schedule operation failed", e);
        }
    }

    private void handleSave(HttpServletRequest req, HttpServletResponse res, boolean isUpdate)
            throws SQLException, ServletException, IOException {

        int id = 0;
        if (isUpdate) {
            try {
                id = Integer.parseInt(req.getParameter("id"));
            } catch (NumberFormatException e) {
                req.setAttribute("error", "Invalid schedule ID.");
                renderPage(req, res);
                return;
            }
        }

        String busIdParam = req.getParameter("busId");
        String routeIdParam = req.getParameter("routeId");
        String dateParam = req.getParameter("travelDate");
        String timeParam = req.getParameter("departureTime");
        String fareParam = req.getParameter("fare");

        if (isBlank(busIdParam) || isBlank(routeIdParam) || isBlank(dateParam)
                || isBlank(timeParam) || isBlank(fareParam)) {
            req.setAttribute("error", "All schedule fields are required.");
            renderPage(req, res);
            return;
        }

        try {
            int busId = Integer.parseInt(busIdParam.trim());
            int routeId = Integer.parseInt(routeIdParam.trim());
            Date travelDate = Date.valueOf(dateParam.trim());
            String normalizedTime = timeParam.trim().length() == 5
                    ? timeParam.trim() + ":00"
                    : timeParam.trim();
            Time departureTime = Time.valueOf(normalizedTime);
            BigDecimal fare = new BigDecimal(fareParam.trim());

            if (fare.compareTo(BigDecimal.ZERO) <= 0) {
                req.setAttribute("error", "Fare must be greater than 0.");
                renderPage(req, res);
                return;
            }

            Schedule schedule = new Schedule();
            schedule.setId(id);
            schedule.setBusId(busId);
            schedule.setRouteId(routeId);
            schedule.setTravelDate(travelDate);
            schedule.setDepartureTime(departureTime);
            schedule.setFare(fare);

            if (isUpdate) {
                scheduleDao.update(schedule);
                res.sendRedirect(req.getContextPath() + "/admin/schedules?msg=updated");
            } else {
                scheduleDao.add(schedule);
                res.sendRedirect(req.getContextPath() + "/admin/schedules?msg=added");
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", "Invalid date, time, or numeric value.");
            renderPage(req, res);
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {

        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Invalid schedule ID.");
            renderPage(req, res);
            return;
        }

        try {
            scheduleDao.delete(id);
            res.sendRedirect(req.getContextPath() + "/admin/schedules?msg=deleted");
        } catch (SQLIntegrityConstraintViolationException e) {
            req.setAttribute("error", "Cannot delete schedule because tickets are booked on it.");
            renderPage(req, res);
        }
    }

    private void renderPage(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            req.setAttribute("schedules", scheduleDao.findAllWithDetails());
            req.setAttribute("buses", busDao.findAll());
            req.setAttribute("routes", routeDao.findAll());
            req.getRequestDispatcher("/WEB-INF/views/schedules.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load schedules", e);
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
