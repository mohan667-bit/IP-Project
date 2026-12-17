package com.app.servlet;

import com.app.dao.BusDao;
import com.app.dao.RouteDao;
import com.app.dao.ScheduleDao;
import com.app.dao.TicketDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Displays the admin home dashboard with live KPI counts and route revenue stats.
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final BusDao busDao = new BusDao();
    private final RouteDao routeDao = new RouteDao();
    private final ScheduleDao scheduleDao = new ScheduleDao();
    private final TicketDao ticketDao = new TicketDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            req.setAttribute("busCount", busDao.findAll().size());
            req.setAttribute("routeCount", routeDao.findAll().size());
            req.setAttribute("scheduleCount", scheduleDao.findAllWithDetails().size());
            req.setAttribute("bookedCount", ticketDao.getBookedTicketCount());
            req.setAttribute("totalRevenue", ticketDao.getTotalRevenue());
            req.setAttribute("routeStats", ticketDao.getRouteStats());
            req.getRequestDispatcher("/WEB-INF/views/admin_dashboard.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load dashboard stats", e);
        }
    }
}
