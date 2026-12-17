package com.app.servlet;

import com.app.dao.BusDao;
import com.app.model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

/**
 * Admin CRUD servlet for managing buses (add, edit, delete).
 */
@WebServlet("/admin/buses")
public class AdminBusServlet extends HttpServlet {

    private final BusDao busDao = new BusDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String editIdParam = req.getParameter("editId");
        if (editIdParam != null && !editIdParam.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdParam.trim());
                Bus editBus = busDao.findById(editId);
                if (editBus != null) {
                    req.setAttribute("editBus", editBus);
                }
            } catch (NumberFormatException ignored) {
            } catch (SQLException e) {
                throw new ServletException("Unable to load bus for editing", e);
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
            throw new ServletException("Bus operation failed", e);
        }
    }

    private void handleSave(HttpServletRequest req, HttpServletResponse res, boolean isUpdate)
            throws SQLException, ServletException, IOException {

        int id = 0;
        if (isUpdate) {
            try {
                id = Integer.parseInt(req.getParameter("id"));
            } catch (NumberFormatException e) {
                req.setAttribute("error", "Invalid bus ID.");
                renderPage(req, res);
                return;
            }
        }

        String busNo = trim(req.getParameter("busNo"));
        String busType = trim(req.getParameter("busType"));
        String seatsParam = trim(req.getParameter("totalSeats"));

        Bus draft = new Bus(id, busNo, busType, 0);
        if (isUpdate) {
            req.setAttribute("editBus", draft);
        }

        if (busNo.isEmpty() || busType.isEmpty() || seatsParam.isEmpty()) {
            req.setAttribute("error", "All bus fields are required.");
            renderPage(req, res);
            return;
        }

        int totalSeats;
        try {
            totalSeats = Integer.parseInt(seatsParam);
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Total seats must be a valid number.");
            renderPage(req, res);
            return;
        }
        draft.setTotalSeats(totalSeats);

        if (totalSeats < 1 || totalSeats > 100) {
            req.setAttribute("error", "Total seats must be between 1 and 100.");
            renderPage(req, res);
            return;
        }

        boolean ok = isUpdate ? busDao.update(draft) : busDao.add(draft);
        if (!ok) {
            req.setAttribute("error", "Bus number already exists.");
            renderPage(req, res);
            return;
        }

        res.sendRedirect(req.getContextPath() + "/admin/buses?msg=" + (isUpdate ? "updated" : "added"));
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {

        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Invalid bus ID.");
            renderPage(req, res);
            return;
        }

        try {
            busDao.delete(id);
            res.sendRedirect(req.getContextPath() + "/admin/buses?msg=deleted");
        } catch (SQLIntegrityConstraintViolationException e) {
            req.setAttribute("error", "Cannot delete bus because it has booked tickets.");
            renderPage(req, res);
        }
    }

    private void renderPage(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            req.setAttribute("buses", busDao.findAll());
            req.getRequestDispatcher("/WEB-INF/views/buses.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load buses", e);
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
