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
import java.util.List;

/**
 * Lists all tickets booked by the currently logged-in passenger.
 */
@WebServlet("/user/my-tickets")
public class MyTicketsServlet extends HttpServlet {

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

        try {
            List<Ticket> tickets = ticketDao.findByUser(user.getId());
            req.setAttribute("tickets", tickets);
            req.getRequestDispatcher("/WEB-INF/views/my_tickets.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load tickets", e);
        }
    }
}
