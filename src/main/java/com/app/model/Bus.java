package com.app.model;

/**
 * Represents a bus in the fleet.
 */
public class Bus {

    private int id;
    private String busNo;
    private String busType;
    private int totalSeats;

    public Bus() {
    }

    public Bus(int id, String busNo, String busType, int totalSeats) {
        this.id = id;
        this.busNo = busNo;
        this.busType = busType;
        this.totalSeats = totalSeats;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getBusNo() {
        return busNo;
    }

    public void setBusNo(String busNo) {
        this.busNo = busNo;
    }

    public String getBusType() {
        return busType;
    }

    public void setBusType(String busType) {
        this.busType = busType;
    }

    public int getTotalSeats() {
        return totalSeats;
    }

    public void setTotalSeats(int totalSeats) {
        this.totalSeats = totalSeats;
    }
}
