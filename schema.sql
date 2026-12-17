CREATE DATABASE IF NOT EXISTS bus_booking;
USE bus_booking;

DROP TABLE IF EXISTS ticket_seats;
DROP TABLE IF EXISTS tickets;
DROP TABLE IF EXISTS schedules;
DROP TABLE IF EXISTS routes;
DROP TABLE IF EXISTS buses;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'USER'
);

CREATE TABLE buses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_no VARCHAR(30) NOT NULL UNIQUE,
    bus_type VARCHAR(50) NOT NULL,
    total_seats INT NOT NULL
);

CREATE TABLE routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    source VARCHAR(100) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    distance_km INT NOT NULL
);

CREATE TABLE schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id INT NOT NULL,
    route_id INT NOT NULL,
    travel_date DATE NOT NULL,
    departure_time TIME NOT NULL,
    fare DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_schedule_bus FOREIGN KEY (bus_id) REFERENCES buses(id) ON DELETE CASCADE,
    CONSTRAINT fk_schedule_route FOREIGN KEY (route_id) REFERENCES routes(id) ON DELETE CASCADE
);

CREATE TABLE tickets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    schedule_id INT NOT NULL,
    booked_on TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_fare DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'BOOKED',
    CONSTRAINT fk_ticket_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_ticket_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id)
);

CREATE TABLE ticket_seats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id INT NOT NULL,
    schedule_id INT NOT NULL,
    seat_no INT NOT NULL,
    passenger_name VARCHAR(100) NOT NULL,
    CONSTRAINT fk_seat_ticket FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE,
    CONSTRAINT fk_seat_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE,
    CONSTRAINT uq_schedule_seat UNIQUE (schedule_id, seat_no)
);

-- Seed users (passwords stored as SHA-256 hex: admin123, john123)
INSERT INTO users (username, password, role) VALUES
('admin', SHA2('admin123', 256), 'ADMIN'),
('john', SHA2('john123', 256), 'USER');

-- Seed buses
INSERT INTO buses (bus_no, bus_type, total_seats) VALUES
('MH-12-AB-1001', 'AC Sleeper', 32),
('MH-12-CD-2002', 'Non-AC Seater', 40),
('DL-01-XY-3003', 'AC Seater', 36);

-- Seed routes
INSERT INTO routes (source, destination, distance_km) VALUES
('Pune', 'Mumbai', 150),
('Pune', 'Bangalore', 840),
('Delhi', 'Jaipur', 280);

-- Seed upcoming schedules
INSERT INTO schedules (bus_id, route_id, travel_date, departure_time, fare) VALUES
(1, 1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '08:00:00', 550.00),
(2, 1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '14:30:00', 350.00),
(1, 2, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '21:00:00', 1400.00),
(3, 3, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '07:15:00', 650.00);
