package com.episcare.dao;

import com.episcare.db.DBUtil;
import com.episcare.model.AiTopic;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AiTopicDao {

    private static final String[] DISEASE_SIGNALS =
        {"질환","병","정보","치료","자가면역","류마티스","관절","크론","눈","안과",
         "암","종양","혈액","림프","바이오","척추","피부","염증","알고싶","알려"};

    /**
     * 2단계 검색:
     *  1단계 — 전체 토픽에서 키워드 매칭 (최대 4개)
     *  2단계 — 증상 카테고리 결과가 있고 정보 카테고리가 없으면,
     *           메시지에 맞는 정보 토픽을 1개 자동 추가
     */
    public List<AiTopic> search(String message) throws SQLException {
        boolean diseaseQuery = containsAnyKeyword(message, String.join(",", DISEASE_SIGNALS));

        // 질환 관련이면 정보 카테고리를 먼저 정렬
        String sql = diseaseQuery
            ? "SELECT * FROM ai_topics ORDER BY CASE WHEN category='정보' THEN 0 ELSE 1 END, display_order"
            : "SELECT * FROM ai_topics ORDER BY display_order";

        List<AiTopic> matched = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next() && matched.size() < 4) {
                if (containsAnyKeyword(message, rs.getString("keywords"))) {
                    matched.add(mapRow(rs));
                }
            }
        }

        // 2단계: 증상 결과는 있는데 정보 결과가 없으면 → 관련 정보 토픽 추가
        boolean hasSymptom = matched.stream().anyMatch(t -> "증상".equals(t.getCategory()));
        boolean hasInfo    = matched.stream().anyMatch(t -> "정보".equals(t.getCategory()));
        if (hasSymptom && !hasInfo && matched.size() < 4) {
            AiTopic infoTopic = findBestInfoTopic(message);
            if (infoTopic != null) matched.add(infoTopic);
        }

        // 매칭 없으면 폴백
        if (matched.isEmpty()) {
            String fallbackSql = diseaseQuery
                ? "SELECT * FROM ai_topics WHERE category = '정보' ORDER BY display_order LIMIT 3"
                : "SELECT * FROM ai_topics WHERE category = '일반' LIMIT 3";
            try (Connection conn = DBUtil.getConnection();
                 PreparedStatement ps = conn.prepareStatement(fallbackSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) matched.add(mapRow(rs));
            }
        }

        return matched;
    }

    /**
     * 메시지 내용에 따라 가장 관련성 높은 정보 토픽 1개 반환.
     * 특정 질환 신호가 없으면 일반 치료 정보 안내('/app/edu')를 반환.
     */
    private AiTopic findBestInfoTopic(String message) throws SQLException {
        // 질환별 URL 우선순위 매핑
        String[][] priority = {
            {"자가면역,류마티스,관절,크론,강직,베체트,루푸스,IBD,장,건선,피부,염증,척추", "/app/disease?type=autoimmune"},
            {"안과,눈,시력,황반,망막,안질환",                                              "/app/disease?type=ophthalmic"},
            {"암,종양,항암,림프,다발골수종,백혈병,고형암",                                  "/app/disease?type=oncology"},
            {"혈액,빈혈,혈소판,혈우병",                                                    "/app/disease?type=hematology"},
        };
        for (String[] entry : priority) {
            if (containsAnyKeyword(message, entry[0])) {
                return fetchByUrl(entry[1]);
            }
        }
        // 특이 질환 신호 없으면 일반 치료 정보 안내
        return fetchByUrl("/app/edu");
    }

    private AiTopic fetchByUrl(String url) throws SQLException {
        String sql = "SELECT * FROM ai_topics WHERE menu_url = ? LIMIT 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, url);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public void saveLog(int userId, String message, String response) throws SQLException {
        String sql = "INSERT INTO ai_chat_log (user_id, message, response) VALUES (?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, message);
            ps.setString(3, response);
            ps.executeUpdate();
        }
    }

    private boolean containsAnyKeyword(String message, String keywords) {
        if (message == null || keywords == null) return false;
        for (String kw : keywords.split(",")) {
            if (!kw.isBlank() && message.contains(kw.trim())) return true;
        }
        return false;
    }

    private AiTopic mapRow(ResultSet rs) throws SQLException {
        AiTopic t = new AiTopic();
        t.setId(rs.getInt("id"));
        t.setCategory(rs.getString("category"));
        t.setKeywords(rs.getString("keywords"));
        t.setTitle(rs.getString("title"));
        t.setDescription(rs.getString("description"));
        t.setMenuUrl(rs.getString("menu_url"));
        t.setDisplayOrder(rs.getInt("display_order"));
        return t;
    }
}
