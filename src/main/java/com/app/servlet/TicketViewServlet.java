package com.app.servlet;

import com.app.dao.TicketDao;
import com.app.model.Ticket;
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
 * Displays a printable ticket only if it belongs to the logged-in passenger.
 */
@WebServlet("/user/ticket")
public class TicketViewServlet extends HttpServlet {

    private final TicketDao ticketDao = new TicketDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (user == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int ticketId;
        try {
            ticketId = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/user/my-tickets?err=notfound");
            return;
        }

        try {
            Ticket ticket = ticketDao.findByIdAndUser(ticketId, user.getId());
            if (ticket == null) {
                res.sendRedirect(req.getContextPath() + "/user/my-tickets?err=notfound");
                return;
            }
            req.setAttribute("ticket", ticket);
            req.getRequestDispatcher("/WEB-INF/views/ticket_view.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load ticket", e);
        }
    }
}
