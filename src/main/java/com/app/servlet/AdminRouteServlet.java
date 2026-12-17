package com.app.servlet;

import com.app.dao.RouteDao;
import com.app.model.Route;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

/**
 * Admin CRUD servlet for managing travel routes (add, edit, delete).
 */
@WebServlet("/admin/routes")
public class AdminRouteServlet extends HttpServlet {

    private final RouteDao routeDao = new RouteDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String editIdParam = req.getParameter("editId");
        if (editIdParam != null && !editIdParam.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdParam.trim());
                Route editRoute = routeDao.findById(editId);
                if (editRoute != null) {
                    req.setAttribute("editRoute", editRoute);
                }
            } catch (NumberFormatException ignored) {
            } catch (SQLException e) {
                throw new ServletException("Unable to load route for editing", e);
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
            throw new ServletException("Route operation failed", e);
        }
    }

    private void handleSave(HttpServletRequest req, HttpServletResponse res, boolean isUpdate)
            throws SQLException, ServletException, IOException {

        int id = 0;
        if (isUpdate) {
            try {
                id = Integer.parseInt(req.getParameter("id"));
            } catch (NumberFormatException e) {
                req.setAttribute("error", "Invalid route ID.");
                renderPage(req, res);
                return;
            }
        }

        String source = trim(req.getParameter("source"));
        String destination = trim(req.getParameter("destination"));
        String distanceParam = trim(req.getParameter("distanceKm"));

        Route draft = new Route(id, source, destination, 0);
        if (isUpdate) {
            req.setAttribute("editRoute", draft);
        }

        if (source.isEmpty() || destination.isEmpty() || distanceParam.isEmpty()) {
            req.setAttribute("error", "All route fields are required.");
            renderPage(req, res);
            return;
        }
        if (source.equalsIgnoreCase(destination)) {
            req.setAttribute("error", "Source and destination cannot be the same.");
            renderPage(req, res);
            return;
        }

        int distanceKm;
        try {
            distanceKm = Integer.parseInt(distanceParam);
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Distance must be a valid number.");
            renderPage(req, res);
            return;
        }
        draft.setDistanceKm(distanceKm);

        if (distanceKm <= 0) {
            req.setAttribute("error", "Distance must be greater than 0.");
            renderPage(req, res);
            return;
        }

        if (isUpdate) {
            routeDao.update(draft);
            res.sendRedirect(req.getContextPath() + "/admin/routes?msg=updated");
        } else {
            routeDao.add(draft);
            res.sendRedirect(req.getContextPath() + "/admin/routes?msg=added");
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {

        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Invalid route ID.");
            renderPage(req, res);
            return;
        }

        try {
            routeDao.delete(id);
            res.sendRedirect(req.getContextPath() + "/admin/routes?msg=deleted");
        } catch (SQLIntegrityConstraintViolationException e) {
            req.setAttribute("error", "Cannot delete route because it has booked tickets.");
            renderPage(req, res);
        }
    }

    private void renderPage(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            req.setAttribute("routes", routeDao.findAll());
            req.getRequestDispatcher("/WEB-INF/views/routes.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load routes", e);
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
