package com.episcare.dao;

import com.episcare.db.DBUtil;
import com.episcare.model.Medication;

import java.sql.*;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class MedicationDao {

    /** 복약 등록 */
    public void register(int userId, String medName, String medTime) throws SQLException {
        String sql = "INSERT INTO medications (user_id, med_name, med_time) VALUES (?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, medName);
            ps.setString(3, medTime);
            ps.executeUpdate();
        }
    }

    /** 복약 비활성화(삭제) — 자신의 약만 삭제 가능하도록 userId 조건 포함 */
    public void deactivate(int medId, int userId) throws SQLException {
        String sql = "UPDATE medications SET is_active = 0 WHERE id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, medId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    /** 활성 복약 전체 목록 (시간 오름차순) */
    public List<Medication> getAllActiveMeds(int userId) throws SQLException {
        String sql = "SELECT id, med_name, med_time FROM medications WHERE user_id = ? AND is_active = 1 ORDER BY med_time ASC";
        List<Medication> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Medication m = new Medication();
                    m.setId(rs.getInt("id"));
                    m.setUserId(userId);
                    m.setMedName(rs.getString("med_name"));
                    m.setMedTime(rs.getString("med_time"));
                    m.setActive(true);
                    list.add(m);
                }
            }
        }
        return list;
    }

    /**
     * 현재 시각 기준으로 가장 가까운 다음 복약을 반환.
     * 오늘 남은 복약이 없으면 가장 이른 시간(다음 날 첫 복약)을 반환.
     */
    public Medication getNearestMed(int userId) throws SQLException {
        List<Medication> all = getAllActiveMeds(userId);
        if (all.isEmpty()) return null;

        LocalTime now = LocalTime.now();
        // 현재 시각 이후 복약 중 가장 이른 것
        for (Medication m : all) {
            if (m.getMedTime() != null && !m.getMedTime().isBlank()) {
                try {
                    LocalTime t = LocalTime.parse(m.getMedTime());
                    if (!t.isBefore(now)) return m;
                } catch (Exception ignored) {}
            }
        }
        // 오늘 남은 복약 없으면 → 목록의 첫 번째(가장 이른 시간, 내일 복약)
        return all.get(0);
    }

    /** 복약 완료/부작용 로그 */
    public void logComplete(int userId, String status) throws SQLException {
        String sql = "INSERT INTO medication_logs (user_id, status) VALUES (?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, status);
            ps.executeUpdate();
        }
    }

    /** 이번 달 복약률 */
    public String medRateThisMonth(int userId) throws SQLException {
        String sql = "SELECT COUNT(*) AS total, SUM(status='done') AS done FROM medication_logs " +
                     "WHERE user_id = ? AND MONTH(taken_at) = MONTH(CURDATE()) AND YEAR(taken_at) = YEAR(CURDATE())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int total = rs.getInt("total");
                    int done  = rs.getInt("done");
                    if (total == 0) return "0%";
                    return (done * 100 / total) + "%";
                }
            }
        }
        return "0%";
    }

    /** 이번 주 요일별 복약 현황 */
    public Map<String, String> weeklyStatus(int userId) throws SQLException {
        String sql = "SELECT DAYOFWEEK(taken_at) AS dow, status FROM medication_logs " +
                     "WHERE user_id = ? AND taken_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
        Map<String, String> result = new LinkedHashMap<>();
        String[] days = {"일","월","화","수","목","금","토"};
        for (String d : days) result.put(d, "예정");

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int dow = rs.getInt("dow") - 1;
                    if (dow >= 0 && dow < days.length) {
                        result.put(days[dow], "done".equals(rs.getString("status")) ? "완료" : "미완료");
                    }
                }
            }
        }
        return result;
    }
}
