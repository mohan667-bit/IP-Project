package com.app.dao;

import com.app.model.Schedule;
import com.app.util.DBUtil;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Handles database operations for the schedules table, including sorted/paginated search.
 */
public class ScheduleDao {

    private static final String BASE_JOIN_SELECT =
            "SELECT s.id, s.bus_id, s.route_id, s.travel_date, s.departure_time, s.fare, " +
            "b.bus_no, b.bus_type, b.total_seats, r.source, r.destination, r.distance_km, " +
            "(b.total_seats - (SELECT COUNT(*) FROM ticket_seats ts WHERE ts.schedule_id = s.id)) AS available_seats " +
            "FROM schedules s " +
            "JOIN buses b ON s.bus_id = b.id " +
            "JOIN routes r ON s.route_id = r.id ";

    public List<Schedule> findAllWithDetails() throws SQLException {
        String sql = BASE_JOIN_SELECT + "ORDER BY s.travel_date DESC, s.departure_time ASC";
        List<Schedule> schedules = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                schedules.add(mapRow(rs));
            }
        }
        return schedules;
    }

    public int countUpcoming() throws SQLException {
        String sql = "SELECT COUNT(*) FROM schedules WHERE travel_date >= CURDATE()";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public List<Schedule> findUpcomingPaginated(String sortBy, int limit, int offset) throws SQLException {
        String sql = BASE_JOIN_SELECT +
                     "WHERE s.travel_date >= CURDATE() " +
                     orderByClause(sortBy) +
                     " LIMIT ? OFFSET ?";
        List<Schedule> schedules = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    schedules.add(mapRow(rs));
                }
            }
        }
        return schedules;
    }

    public int countSearch(String source, String destination, Date travelDate) throws SQLException {
        String sql = "SELECT COUNT(*) FROM schedules s " +
                     "JOIN routes r ON s.route_id = r.id " +
                     "WHERE LOWER(r.source) = LOWER(?) AND LOWER(r.destination) = LOWER(?) AND s.travel_date = ?";
        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, source);
            ps.setString(2, destination);
            ps.setDate(3, travelDate);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public List<Schedule> searchPaginated(
            String source, String destination, Date travelDate, String sortBy, int limit, int offset)
            throws SQLException {

        String sql = BASE_JOIN_SELECT +
                     "WHERE LOWER(r.source) = LOWER(?) AND LOWER(r.destination) = LOWER(?) AND s.travel_date = ? " +
                     orderByClause(sortBy) +
                     " LIMIT ? OFFSET ?";
        List<Schedule> schedules = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, source);
            ps.setString(2, destination);
            ps.setDate(3, travelDate);
            ps.setInt(4, limit);
            ps.setInt(5, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    schedules.add(mapRow(rs));
                }
            }
        }
        return schedules;
    }

    public Schedule findByIdWithDetails(int id) throws SQLException {
        String sql = BASE_JOIN_SELECT + "WHERE s.id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public void add(Schedule schedule) throws SQLException {
        String sql = "INSERT INTO schedules (bus_id, route_id, travel_date, departure_time, fare) " +
                     "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, schedule.getBusId());
            ps.setInt(2, schedule.getRouteId());
            ps.setDate(3, schedule.getTravelDate());
            ps.setTime(4, schedule.getDepartureTime());
            ps.setBigDecimal(5, schedule.getFare());
            ps.executeUpdate();
        }
    }

    public boolean update(Schedule schedule) throws SQLException {
        String sql = "UPDATE schedules SET bus_id = ?, route_id = ?, travel_date = ?, " +
                     "departure_time = ?, fare = ? WHERE id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, schedule.getBusId());
            ps.setInt(2, schedule.getRouteId());
            ps.setDate(3, schedule.getTravelDate());
            ps.setTime(4, schedule.getDepartureTime());
            ps.setBigDecimal(5, schedule.getFare());
            ps.setInt(6, schedule.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM schedules WHERE id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private String orderByClause(String sortBy) {
        if ("fare_asc".equals(sortBy)) {
            return "ORDER BY s.fare ASC, s.departure_time ASC";
        }
        if ("fare_desc".equals(sortBy)) {
            return "ORDER BY s.fare DESC, s.departure_time ASC";
        }
        if ("seats_desc".equals(sortBy)) {
            return "ORDER BY available_seats DESC, s.departure_time ASC";
        }
        return "ORDER BY s.travel_date ASC, s.departure_time ASC";
    }

    private Schedule mapRow(ResultSet rs) throws SQLException {
        Schedule s = new Schedule();
        s.setId(rs.getInt("id"));
        s.setBusId(rs.getInt("bus_id"));
        s.setRouteId(rs.getInt("route_id"));
        s.setTravelDate(rs.getDate("travel_date"));
        s.setDepartureTime(rs.getTime("departure_time"));
        s.setFare(rs.getBigDecimal("fare"));
        s.setBusNo(rs.getString("bus_no"));
        s.setBusType(rs.getString("bus_type"));
        s.setTotalSeats(rs.getInt("total_seats"));
        s.setSource(rs.getString("source"));
        s.setDestination(rs.getString("destination"));
        s.setDistanceKm(rs.getInt("distance_km"));
        s.setAvailableSeats(rs.getInt("available_seats"));
        return s;
    }
}
