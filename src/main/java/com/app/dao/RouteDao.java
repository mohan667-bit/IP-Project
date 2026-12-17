package com.app.dao;

import com.app.model.Route;
import com.app.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Handles database operations for the routes table.
 */
public class RouteDao {

    public List<Route> findAll() throws SQLException {
        String sql = "SELECT id, source, destination, distance_km FROM routes ORDER BY id DESC";
        List<Route> routes = new ArrayList<>();

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                routes.add(mapRow(rs));
            }
        }
        return routes;
    }

    public Route findById(int id) throws SQLException {
        String sql = "SELECT id, source, destination, distance_km FROM routes WHERE id = ?";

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

    public void add(Route route) throws SQLException {
        String sql = "INSERT INTO routes (source, destination, distance_km) VALUES (?, ?, ?)";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, route.getSource());
            ps.setString(2, route.getDestination());
            ps.setInt(3, route.getDistanceKm());
            ps.executeUpdate();
        }
    }

    public boolean update(Route route) throws SQLException {
        String sql = "UPDATE routes SET source = ?, destination = ?, distance_km = ? WHERE id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, route.getSource());
            ps.setString(2, route.getDestination());
            ps.setInt(3, route.getDistanceKm());
            ps.setInt(4, route.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM routes WHERE id = ?";

        try (Connection con = DBUtil.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Route mapRow(ResultSet rs) throws SQLException {
        return new Route(
                rs.getInt("id"),
                rs.getString("source"),
                rs.getString("destination"),
                rs.getInt("distance_km")
        );
    }
}
