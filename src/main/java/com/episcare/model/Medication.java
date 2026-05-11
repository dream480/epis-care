package com.episcare.model;

public class Medication {
    private int id;
    private int userId;
    private String medName;
    private String medTime;  // HH:mm 형식
    private boolean active;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getMedName() { return medName; }
    public void setMedName(String medName) { this.medName = medName; }

    public String getMedTime() { return medTime; }
    public void setMedTime(String medTime) { this.medTime = medTime; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}
