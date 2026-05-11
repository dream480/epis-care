package com.episcare.dao;

import com.episcare.db.DBUtil;
import com.episcare.model.HealthRecord;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class HealthRecordDao {

    public void save(HealthRecord r) throws SQLException {
        String sql = "INSERT INTO health_records (user_id, record_date, feeling, vas, fatigue, pain, memo) VALUES (?,?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, r.getUserId());
            ps.setString(2, r.getDate());
            ps.setString(3, r.getFeeling());
            ps.setInt(4, r.getVas());
            ps.setInt(5, r.getFatigue());
            ps.setInt(6, r.getPain());
            ps.setString(7, r.getMemo());
            ps.executeUpdate();
        }
    }

    public List<HealthRecord> findByUserId(int userId, int limit) throws SQLException {
        String sql = "SELECT * FROM health_records WHERE user_id = ? ORDER BY record_date DESC LIMIT ?";
        List<HealthRecord> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    HealthRecord r = new HealthRecord();
                    r.setId(rs.getInt("id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setDate(rs.getString("record_date"));
                    r.setFeeling(rs.getString("feeling"));
                    r.setVas(rs.getInt("vas"));
                    r.setFatigue(rs.getInt("fatigue"));
                    r.setPain(rs.getInt("pain"));
                    r.setMemo(rs.getString("memo"));
                    list.add(r);
                }
            }
        }
        return list;
    }

    public double avgFatigue(int userId) throws SQLException {
        String sql = "SELECT AVG(fatigue) FROM health_records WHERE user_id = ? AND record_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getDouble(1) : 0;
            }
        }
    }
}
