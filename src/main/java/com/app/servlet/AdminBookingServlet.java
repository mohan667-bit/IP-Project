package com.app.servlet;

import com.app.dao.TicketDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Displays all passenger bookings and revenue summary for the admin.
 */
@WebServlet("/admin/bookings")
public class AdminBookingServlet extends HttpServlet {

    private final TicketDao ticketDao = new TicketDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            req.setAttribute("tickets", ticketDao.findAllWithDetails());
            req.setAttribute("bookedCount", ticketDao.getBookedTicketCount());
            req.setAttribute("totalRevenue", ticketDao.getTotalRevenue());
            req.getRequestDispatcher("/WEB-INF/views/admin_bookings.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load all bookings", e);
        }
    }
}
