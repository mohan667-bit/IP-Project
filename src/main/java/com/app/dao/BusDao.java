package com.app.dao;

import com.app.model.Bus;
import com.app.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;

/**
 * Handles database operations for the buses table.
 */
public class BusDao {

    public List<Bus> findAll() throws SQLException {
        String sql = "SELECT id, bus_no, bus_type, total_seats FROM buses ORDER BY id DESC";
        List<Bus> buses = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                buses.add(mapRow(rs));
            }
        }
        return buses;
    }

    public Bus findById(int id) throws SQLException {
        String sql = "SELECT id, bus_no, bus_type, total_seats FROM buses WHERE id = ?";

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

    /**
     * Adds a new bus. Returns false if bus_no already exists.
     */
    public boolean add(Bus bus) throws SQLException {
        String sql = "INSERT INTO buses (bus_no, bus_type, total_seats) VALUES (?, ?, ?)";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, bus.getBusNo());
            ps.setString(2, bus.getBusType());
            ps.setInt(3, bus.getTotalSeats());
            ps.executeUpdate();
            return true;
        } catch (SQLIntegrityConstraintViolationException e) {
            return false;
        }
    }

    /**
     * Updates an existing bus. Returns false if bus_no conflicts with another bus.
     */
    public boolean update(Bus bus) throws SQLException {
        String sql = "UPDATE buses SET bus_no = ?, bus_type = ?, total_seats = ? WHERE id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, bus.getBusNo());
            ps.setString(2, bus.getBusType());
            ps.setInt(3, bus.getTotalSeats());
            ps.setInt(4, bus.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLIntegrityConstraintViolationException e) {
            return false;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM buses WHERE id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Bus mapRow(ResultSet rs) throws SQLException {
        return new Bus(
                rs.getInt("id"),
                rs.getString("bus_no"),
                rs.getString("bus_type"),
                rs.getInt("total_seats")
        );
    }
}
