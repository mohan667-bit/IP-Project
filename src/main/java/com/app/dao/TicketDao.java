package com.app.dao;

import com.app.model.RouteStat;
import com.app.model.Ticket;
import com.app.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Handles atomic ticket booking, listing, cancellation, and admin analytics.
 */
public class TicketDao {

    private static final String BASE_TICKET_SELECT =
            "SELECT t.id, t.user_id, t.schedule_id, t.booked_on, t.total_fare, t.status, " +
            "u.username, s.travel_date, s.departure_time, b.bus_no, b.bus_type, r.source, r.destination " +
            "FROM tickets t " +
            "JOIN users u ON t.user_id = u.id " +
            "JOIN schedules s ON t.schedule_id = s.id " +
            "JOIN buses b ON s.bus_id = b.id " +
            "JOIN routes r ON s.route_id = r.id ";

    public Set<Integer> findBookedSeatsBySchedule(int scheduleId) throws SQLException {
        String sql = "SELECT seat_no FROM ticket_seats WHERE schedule_id = ?";
        Set<Integer> booked = new HashSet<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, scheduleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    booked.add(rs.getInt("seat_no"));
                }
            }
        }
        return booked;
    }

    /**
     * Books all requested seats in a single transaction.
     *
     * @return generated ticket ID, -1 if any seat was already booked, or -2 if travel date is in the past.
     */
    public int bookSeats(int userId, int scheduleId, List<Integer> seatNos, String passengerName)
            throws SQLException {

        String scheduleSql = "SELECT fare, travel_date FROM schedules WHERE id = ?";
        String insertTicketSql =
                "INSERT INTO tickets (user_id, schedule_id, total_fare, status) VALUES (?, ?, ?, 'BOOKED')";
        String insertSeatSql =
                "INSERT INTO ticket_seats (ticket_id, schedule_id, seat_no, passenger_name) VALUES (?, ?, ?, ?)";

        Connection con = null;
        try {
            con = DBUtil.getConnection();
            con.setAutoCommit(false);

            BigDecimal fare;
            Date travelDate;
            try (PreparedStatement ps = con.prepareStatement(scheduleSql)) {
                ps.setInt(1, scheduleId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        throw new SQLException("Schedule not found: " + scheduleId);
                    }
                    fare = rs.getBigDecimal("fare");
                    travelDate = rs.getDate("travel_date");
                }
            }

            if (travelDate.toLocalDate().isBefore(LocalDate.now())) {
                con.rollback();
                return -2;
            }

            BigDecimal totalFare = fare.multiply(BigDecimal.valueOf(seatNos.size()));
            int ticketId;

            try (PreparedStatement ps = con.prepareStatement(insertTicketSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, userId);
                ps.setInt(2, scheduleId);
                ps.setBigDecimal(3, totalFare);
                ps.executeUpdate();

                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        con.rollback();
                        throw new SQLException("Failed to retrieve generated ticket ID.");
                    }
                    ticketId = keys.getInt(1);
                }
            }

            try (PreparedStatement ps = con.prepareStatement(insertSeatSql)) {
                for (int seatNo : seatNos) {
                    ps.setInt(1, ticketId);
                    ps.setInt(2, scheduleId);
                    ps.setInt(3, seatNo);
                    ps.setString(4, passengerName);
                    ps.executeUpdate();
                }
            }

            con.commit();
            return ticketId;
        } catch (SQLIntegrityConstraintViolationException e) {
            if (con != null) {
                con.rollback();
            }
            return -1;
        } catch (SQLException e) {
            if (con != null) {
                con.rollback();
            }
            throw e;
        } finally {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        }
    }

    public List<Ticket> findByUser(int userId) throws SQLException {
        String sql = BASE_TICKET_SELECT + "WHERE t.user_id = ? ORDER BY t.booked_on DESC, t.id DESC";
        List<Ticket> tickets = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Ticket ticket = mapTicketRow(rs);
                    loadSeatDetails(con, ticket);
                    tickets.add(ticket);
                }
            }
        }
        return tickets;
    }

    public List<Ticket> findAllWithDetails() throws SQLException {
        String sql = BASE_TICKET_SELECT + "ORDER BY t.booked_on DESC, t.id DESC";
        List<Ticket> tickets = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Ticket ticket = mapTicketRow(rs);
                loadSeatDetails(con, ticket);
                tickets.add(ticket);
            }
        }
        return tickets;
    }

    public Ticket findByIdAndUser(int ticketId, int userId) throws SQLException {
        String sql = BASE_TICKET_SELECT + "WHERE t.id = ? AND t.user_id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ticketId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Ticket ticket = mapTicketRow(rs);
                    loadSeatDetails(con, ticket);
                    return ticket;
                }
            }
        }
        return null;
    }

    /**
     * Cancels a BOOKED ticket for an upcoming trip and deletes its seat rows in one transaction.
     */
    public boolean cancelTicket(int ticketId, int userId) throws SQLException {
        String updateTicketSql =
                "UPDATE tickets t " +
                "JOIN schedules s ON t.schedule_id = s.id " +
                "SET t.status = 'CANCELLED' " +
                "WHERE t.id = ? AND t.user_id = ? AND t.status = 'BOOKED' AND s.travel_date >= CURDATE()";
        String deleteSeatsSql = "DELETE FROM ticket_seats WHERE ticket_id = ?";

        Connection con = null;
        try {
            con = DBUtil.getConnection();
            con.setAutoCommit(false);

            int updated;
            try (PreparedStatement ps = con.prepareStatement(updateTicketSql)) {
                ps.setInt(1, ticketId);
                ps.setInt(2, userId);
                updated = ps.executeUpdate();
            }

            if (updated != 1) {
                con.rollback();
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(deleteSeatsSql)) {
                ps.setInt(1, ticketId);
                ps.executeUpdate();
            }

            con.commit();
            return true;
        } catch (SQLException e) {
            if (con != null) {
                con.rollback();
            }
            throw e;
        } finally {
            if (con != null) {
                con.setAutoCommit(true);
                con.close();
            }
        }
    }

    public int getBookedTicketCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM tickets WHERE status = 'BOOKED'";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public BigDecimal getTotalRevenue() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total_fare), 0) FROM tickets WHERE status = 'BOOKED'";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }

    public List<RouteStat> getRouteStats() throws SQLException {
        String sql =
                "SELECT CONCAT(r.source, ' -> ', r.destination) AS route_label, " +
                "COUNT(t.id) AS booking_count, " +
                "COALESCE(SUM(t.total_fare), 0) AS revenue " +
                "FROM routes r " +
                "LEFT JOIN schedules s ON s.route_id = r.id " +
                "LEFT JOIN tickets t ON t.schedule_id = s.id AND t.status = 'BOOKED' " +
                "GROUP BY r.id, r.source, r.destination " +
                "ORDER BY booking_count DESC, r.id ASC";
        List<RouteStat> stats = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                stats.add(new RouteStat(
                        rs.getString("route_label"),
                        rs.getInt("booking_count"),
                        rs.getBigDecimal("revenue")
                ));
            }
        }
        return stats;
    }

    private Ticket mapTicketRow(ResultSet rs) throws SQLException {
        Ticket t = new Ticket();
        t.setId(rs.getInt("id"));
        t.setUserId(rs.getInt("user_id"));
        t.setScheduleId(rs.getInt("schedule_id"));
        t.setBookedOn(rs.getTimestamp("booked_on"));
        t.setTotalFare(rs.getBigDecimal("total_fare"));
        t.setStatus(rs.getString("status"));
        t.setUsername(rs.getString("username"));
        t.setTravelDate(rs.getDate("travel_date"));
        t.setDepartureTime(rs.getTime("departure_time"));
        t.setBusNo(rs.getString("bus_no"));
        t.setBusType(rs.getString("bus_type"));
        t.setSource(rs.getString("source"));
        t.setDestination(rs.getString("destination"));
        return t;
    }

    private void loadSeatDetails(Connection con, Ticket ticket) throws SQLException {
        String sql = "SELECT seat_no, passenger_name FROM ticket_seats WHERE ticket_id = ? ORDER BY seat_no ASC";
        List<Integer> seats = new ArrayList<>();

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ticket.getId());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    seats.add(rs.getInt("seat_no"));
                    if (ticket.getPassengerName() == null) {
                        ticket.setPassengerName(rs.getString("passenger_name"));
                    }
                }
            }
        }
        ticket.setSeatNumbers(seats);
    }
}
