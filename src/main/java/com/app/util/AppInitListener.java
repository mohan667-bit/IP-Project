package com.app.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Ensures all required tables exist on startup and seeds initial sample data
 * when the users table is empty (useful for fresh cloud deployments like Railway).
 */
@WebListener
public class AppInitListener implements ServletContextListener {

    private static final String[] DDL_STATEMENTS = {
            "CREATE TABLE IF NOT EXISTS users ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY, "
                    + "username VARCHAR(50) NOT NULL UNIQUE, "
                    + "password VARCHAR(255) NOT NULL, "
                    + "role VARCHAR(20) NOT NULL DEFAULT 'USER')",

            "CREATE TABLE IF NOT EXISTS buses ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY, "
                    + "bus_no VARCHAR(30) NOT NULL UNIQUE, "
                    + "bus_type VARCHAR(50) NOT NULL, "
                    + "total_seats INT NOT NULL)",

            "CREATE TABLE IF NOT EXISTS routes ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY, "
                    + "source VARCHAR(100) NOT NULL, "
                    + "destination VARCHAR(100) NOT NULL, "
                    + "distance_km INT NOT NULL)",

            "CREATE TABLE IF NOT EXISTS schedules ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY, "
                    + "bus_id INT NOT NULL, "
                    + "route_id INT NOT NULL, "
                    + "travel_date DATE NOT NULL, "
                    + "departure_time TIME NOT NULL, "
                    + "fare DECIMAL(10, 2) NOT NULL, "
                    + "CONSTRAINT fk_schedule_bus FOREIGN KEY (bus_id) REFERENCES buses(id) ON DELETE CASCADE, "
                    + "CONSTRAINT fk_schedule_route FOREIGN KEY (route_id) REFERENCES routes(id) ON DELETE CASCADE)",

            "CREATE TABLE IF NOT EXISTS tickets ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY, "
                    + "user_id INT NOT NULL, "
                    + "schedule_id INT NOT NULL, "
                    + "booked_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, "
                    + "total_fare DECIMAL(10, 2) NOT NULL, "
                    + "status VARCHAR(20) NOT NULL DEFAULT 'BOOKED', "
                    + "CONSTRAINT fk_ticket_user FOREIGN KEY (user_id) REFERENCES users(id), "
                    + "CONSTRAINT fk_ticket_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id))",

            "CREATE TABLE IF NOT EXISTS ticket_seats ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY, "
                    + "ticket_id INT NOT NULL, "
                    + "schedule_id INT NOT NULL, "
                    + "seat_no INT NOT NULL, "
                    + "passenger_name VARCHAR(100) NOT NULL, "
                    + "CONSTRAINT fk_seat_ticket FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE, "
                    + "CONSTRAINT fk_seat_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE, "
                    + "CONSTRAINT uq_schedule_seat UNIQUE (schedule_id, seat_no))"
    };

    private static final String[] SEED_STATEMENTS = {
            "INSERT INTO users (username, password, role) VALUES "
                    + "('admin', SHA2('admin123', 256), 'ADMIN'), "
                    + "('john', SHA2('john123', 256), 'USER')",

            "INSERT INTO buses (bus_no, bus_type, total_seats) VALUES "
                    + "('MH-12-AB-1001', 'AC Sleeper', 32), "
                    + "('MH-12-CD-2002', 'Non-AC Seater', 40), "
                    + "('DL-01-XY-3003', 'AC Seater', 36)",

            "INSERT INTO routes (source, destination, distance_km) VALUES "
                    + "('Pune', 'Mumbai', 150), "
                    + "('Pune', 'Bangalore', 840), "
                    + "('Delhi', 'Jaipur', 280)",

            "INSERT INTO schedules (bus_id, route_id, travel_date, departure_time, fare) VALUES "
                    + "(1, 1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '08:00:00', 550.00), "
                    + "(2, 1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '14:30:00', 350.00), "
                    + "(1, 2, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '21:00:00', 1400.00), "
                    + "(3, 3, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '07:15:00', 650.00)"
    };

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try (Connection con = DBUtil.getConnection();
             Statement st = con.createStatement()) {

            for (String ddl : DDL_STATEMENTS) {
                st.executeUpdate(ddl);
            }

            boolean emptyUsers;
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM users")) {
                emptyUsers = rs.next() && rs.getInt(1) == 0;
            }

            if (emptyUsers) {
                for (String seed : SEED_STATEMENTS) {
                    st.executeUpdate(seed);
                }
            }
        } catch (SQLException e) {
            System.err.println("AppInitListener: skipped auto-init (" + e.getMessage() + ")");
        }
    }
}
