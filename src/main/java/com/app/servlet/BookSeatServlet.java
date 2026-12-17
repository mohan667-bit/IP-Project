package com.app.servlet;

import com.app.dao.ScheduleDao;
import com.app.dao.TicketDao;
import com.app.model.Schedule;
import com.app.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Displays the seat layout for a schedule and books selected seats in one transaction.
 */
@WebServlet("/user/book")
public class BookSeatServlet extends HttpServlet {

    private final ScheduleDao scheduleDao = new ScheduleDao();
    private final TicketDao ticketDao = new TicketDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Schedule schedule = loadScheduleOrRedirect(req, res);
        if (schedule == null) {
            return;
        }
        renderSeats(req, res, schedule);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        Schedule schedule = loadScheduleOrRedirect(req, res);
        if (schedule == null) {
            return;
        }

        if (isPastSchedule(schedule)) {
            req.setAttribute("error", "Cannot book seats for a past travel date.");
            renderSeats(req, res, schedule);
            return;
        }

        String passengerName = req.getParameter("passengerName") != null
                ? req.getParameter("passengerName").trim()
                : "";
        String[] selectedSeats = req.getParameterValues("seat");

        req.setAttribute("passengerName", passengerName);

        if (passengerName.isEmpty()) {
            req.setAttribute("error", "Passenger name is required.");
            renderSeats(req, res, schedule);
            return;
        }
        if (selectedSeats == null || selectedSeats.length == 0) {
            req.setAttribute("error", "Please select at least one seat.");
            renderSeats(req, res, schedule);
            return;
        }

        Set<Integer> uniqueSeats = new LinkedHashSet<>();
        for (String raw : selectedSeats) {
            try {
                int seatNo = Integer.parseInt(raw);
                if (seatNo < 1 || seatNo > schedule.getTotalSeats()) {
                    req.setAttribute("error", "Invalid seat number selected.");
                    renderSeats(req, res, schedule);
                    return;
                }
                uniqueSeats.add(seatNo);
            } catch (NumberFormatException e) {
                req.setAttribute("error", "Invalid seat selection.");
                renderSeats(req, res, schedule);
                return;
            }
        }

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;
        if (user == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            List<Integer> seatNos = new ArrayList<>(uniqueSeats);
            int ticketId = ticketDao.bookSeats(user.getId(), schedule.getId(), seatNos, passengerName);
            if (ticketId == -1) {
                req.setAttribute("error", "One or more selected seats are already taken. Please choose other seats.");
                renderSeats(req, res, schedule);
                return;
            }
            if (ticketId == -2) {
                req.setAttribute("error", "Cannot book seats for a past travel date.");
                renderSeats(req, res, schedule);
                return;
            }

            res.sendRedirect(req.getContextPath() + "/user/my-tickets?booked=" + ticketId);
        } catch (SQLException e) {
            throw new ServletException("Unable to book seats", e);
        }
    }

    private Schedule loadScheduleOrRedirect(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String param = req.getParameter("scheduleId");
        if (param == null || param.trim().isEmpty()) {
            res.sendRedirect(req.getContextPath() + "/user/search");
            return null;
        }

        try {
            int scheduleId = Integer.parseInt(param.trim());
            Schedule schedule = scheduleDao.findByIdWithDetails(scheduleId);
            if (schedule == null) {
                res.sendRedirect(req.getContextPath() + "/user/search");
                return null;
            }
            return schedule;
        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/user/search");
            return null;
        } catch (SQLException e) {
            throw new ServletException("Unable to load schedule", e);
        }
    }

    private void renderSeats(HttpServletRequest req, HttpServletResponse res, Schedule schedule)
            throws ServletException, IOException {
        try {
            Set<Integer> booked = ticketDao.findBookedSeatsBySchedule(schedule.getId());
            boolean[] seatTaken = new boolean[schedule.getTotalSeats() + 1];
            for (int seatNo : booked) {
                if (seatNo >= 1 && seatNo <= schedule.getTotalSeats()) {
                    seatTaken[seatNo] = true;
                }
            }

            req.setAttribute("schedule", schedule);
            req.setAttribute("seatTaken", seatTaken);
            req.setAttribute("isPast", isPastSchedule(schedule));
            req.getRequestDispatcher("/WEB-INF/views/select_seats.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("Unable to load seat layout", e);
        }
    }

    private boolean isPastSchedule(Schedule schedule) {
        return schedule.getTravelDate().toLocalDate().isBefore(LocalDate.now());
    }
}
