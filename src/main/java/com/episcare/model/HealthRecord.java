package com.episcare.model;

public class HealthRecord {

    private int id;
    private int userId;
    private String date;
    private String feeling;
    private int vas;
    private int fatigue;
    private int pain;
    private String memo;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getDate() { return date; }
    public void setDate(String date) { this.date = date; }

    public String getFeeling() { return feeling; }
    public void setFeeling(String feeling) { this.feeling = feeling; }

    public int getVas() { return vas; }
    public void setVas(int vas) { this.vas = vas; }

    public int getFatigue() { return fatigue; }
    public void setFatigue(int fatigue) { this.fatigue = fatigue; }

    public int getPain() { return pain; }
    public void setPain(int pain) { this.pain = pain; }

    public String getMemo() { return memo; }
    public void setMemo(String memo) { this.memo = memo; }
}
