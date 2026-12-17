package com.app.model;

import java.math.BigDecimal;

/**
 * Holds aggregated booking count and revenue per route for the admin dashboard chart.
 */
public class RouteStat {

    private String routeLabel;
    private int bookingCount;
    private BigDecimal revenue;

    public RouteStat(String routeLabel, int bookingCount, BigDecimal revenue) {
        this.routeLabel = routeLabel;
        this.bookingCount = bookingCount;
        this.revenue = revenue;
    }

    public String getRouteLabel() {
        return routeLabel;
    }

    public int getBookingCount() {
        return bookingCount;
    }

    public BigDecimal getRevenue() {
        return revenue;
    }
}
