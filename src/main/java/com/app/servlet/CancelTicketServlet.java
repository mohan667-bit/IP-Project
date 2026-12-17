package com.app.servlet;

import com.app.dao.TicketDao;
import com.app.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Cancels a booked ticket belonging to the logged-in passenger and frees its seats.
 */
@WebServlet("/user/cancel")
public class CancelTicketServlet extends HttpServlet {

    private final TicketDao ticketDao = new TicketDao();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (user == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int ticketId;
        try {
            ticketId = Integer.parseInt(req.getParameter("ticketId"));
        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/user/my-tickets?err=invalid");
            return;
        }

        try {
            boolean cancelled = ticketDao.cancelTicket(ticketId, user.getId());
            if (cancelled) {
                res.sendRedirect(req.getContextPath() + "/user/my-tickets?msg=cancelled");
            } else {
                res.sendRedirect(req.getContextPath() + "/user/my-tickets?err=invalid");
            }
        } catch (SQLException e) {
            throw new ServletException("Unable to cancel ticket", e);
        }
    }
}
