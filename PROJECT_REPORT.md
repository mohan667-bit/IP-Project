# Bus Ticket Booking System — Project Report & Viva Notes

## 1. Problem Statement & User Roles
Passengers often have to visit ticket counters to check bus timings, seat availability, and book tickets. This web application automates online bus search, visual seat selection, atomic multi-seat booking, printable e-tickets, and ticket cancellation.

### User Roles
* **ADMIN:** Manages buses, routes, schedules (full CRUD), views all passenger bookings, and monitors route-wise revenue/booking analytics on the dashboard.
* **USER (Passenger):** Registers/logs in, searches buses with sorting & pagination, selects seats from an interactive `2 + aisle + 2` bus layout, views/prints tickets, and cancels upcoming bookings.

---

## 2. Architecture (Layer Diagram)

```text
Browser (JSP + JSTL + CSS + Chart.js)
   │
   ▼  HTTP Request
AuthFilter (Session & Role Guard + Cache-Control)
   │
   ▼
Servlet Layer (com.app.servlet.*)  — Validation, Session, Redirect-After-POST
   │
   ▼
DAO Layer (com.app.dao.*)          — JDBC PreparedStatements & Transactions
   │
   ▼
MySQL Database (bus_booking)       — 6 Normalized Tables + UNIQUE Constraints
```

---

## 3. Database Schema & ER Diagram

### Tables (6)
1. `users(id PK, username UNIQUE, password, role)`
2. `buses(id PK, bus_no UNIQUE, bus_type, total_seats)`
3. `routes(id PK, source, destination, distance_km)`
4. `schedules(id PK, bus_id FK->buses, route_id FK->routes, travel_date, departure_time, fare)`
5. `tickets(id PK, user_id FK->users, schedule_id FK->schedules, booked_on, total_fare, status)`
6. `ticket_seats(id PK, ticket_id FK->tickets, schedule_id FK->schedules, seat_no, passenger_name, UNIQUE(schedule_id, seat_no))`

```mermaid
erDiagram
    users ||--o{ tickets : books
    buses ||--o{ schedules : runs
    routes ||--o{ schedules : covers
    schedules ||--o{ tickets : has
    tickets ||--o{ ticket_seats : reserves
    schedules ||--o{ ticket_seats : locks
```

---

## 4. Key Technical Problems Solved (For Viva)

1. **Preventing Double Booking Under Concurrent Requests**
   * *Problem:* Two passengers open the seat layout at the same time, see seat `S1` free, and both click "Confirm Booking".
   * *Solution:* `ticket_seats` enforces `UNIQUE(schedule_id, seat_no)` at the MySQL level. `TicketDao.bookSeats` runs inside a single JDBC transaction (`con.setAutoCommit(false)`). If a second user tries to insert the same `(schedule_id, seat_no)`, MySQL throws `SQLIntegrityConstraintViolationException`, the DAO calls `con.rollback()` so **no partial seats or orphan ticket rows are saved**, and the servlet displays `"One or more selected seats are already taken."`

2. **Releasing Seats Atomically on Cancellation**
   * *Problem:* Cancelling a ticket must mark the ticket `CANCELLED` for history while freeing the seats for new passengers.
   * *Solution:* `TicketDao.cancelTicket` runs both `UPDATE tickets SET status = 'CANCELLED'` (checking `user_id` ownership and `travel_date >= CURDATE()`) and `DELETE FROM ticket_seats WHERE ticket_id = ?` inside one JDBC transaction.

3. **Security & Browser Back-Button Protection**
   * *AuthFilter:* Protects `/admin/*` (requires `ADMIN` role) and `/user/*` (requires login), and sends `Cache-Control: no-cache, no-store, must-revalidate` so pressing Back after logout redirects to `/login`.
   * *Ownership Enforcement:* `TicketViewServlet` and `CancelTicketServlet` always filter by the session user's ID (`WHERE id = ? AND user_id = ?`), preventing URL ID tampering.
   * *XSS & Duplicate Submit Prevention:* All dynamic JSP output uses `<c:out>`, and all POST handlers use the Post-Redirect-Get (PRG) pattern.

---

## 5. Future Scope
* Online payment gateway integration (UPI/Card checkout)
* Per-seat passenger name & age details
* Email/SMS e-ticket notifications using JavaMail
* BCrypt password hashing & HikariCP connection pooling
