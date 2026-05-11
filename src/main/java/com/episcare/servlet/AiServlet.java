package com.episcare.servlet;

import com.episcare.dao.AiTopicDao;
import com.episcare.model.AiTopic;
import com.episcare.model.User;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class AiServlet extends HttpServlet {

    private final AiTopicDao dao = new AiTopicDao();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("loginUser");
        String message = nvl(req.getParameter("message"), "");

        boolean isDisease = containsDisease(message);
        boolean isSymptom = containsSymptom(message);

        JsonObject result = new JsonObject();
        try {
            List<AiTopic> topics = dao.search(message);

            boolean hasInfo = topics.stream().anyMatch(t -> "정보".equals(t.getCategory()));

            String replyText;
            if (topics.isEmpty()) {
                replyText = "관련 정보를 찾지 못했어요. 다른 키워드로 질문해 보세요.";
            } else if (isDisease) {
                replyText = "질환 관련 정보 메뉴를 안내해 드릴게요. 아래에서 원하는 항목을 선택해 주세요.";
            } else if (isSymptom && hasInfo) {
                replyText = "증상과 관련된 기록 메뉴와 치료 정보를 함께 안내해 드릴게요.";
            } else if (isSymptom) {
                replyText = "증상을 기록해두면 진료 때 도움이 돼요. 아래 메뉴를 확인해 주세요.";
            } else {
                replyText = "아래 메뉴에서 원하시는 항목을 선택해 주세요.";
            }

            result.addProperty("reply", replyText);

            JsonArray arr = new JsonArray();
            for (AiTopic t : topics) {
                JsonObject item = new JsonObject();
                item.addProperty("title", t.getTitle());
                item.addProperty("description", t.getDescription());
                item.addProperty("url", t.getMenuUrl());
                arr.add(item);
            }
            result.add("topics", arr);

            // 채팅 로그 저장
            if (user != null) {
                dao.saveLog(user.getId(), message, replyText);
            }

        } catch (Exception e) {
            result.addProperty("reply", "오류가 발생했습니다. 잠시 후 다시 시도해 주세요.");
            result.add("topics", new JsonArray());
        }

        resp.setContentType("application/json;charset=UTF-8");
        resp.getWriter().write(new Gson().toJson(result));
    }

    private static final String[] SYMPTOM_WORDS =
        {"피로","피곤","통증","아프","쑤시","저리","욱신","기분","컨디션","몸","부작용",
         "두통","발열","열","오한","구토","메스꺼움","발진","붓","붓기","가려움"};

    private boolean containsSymptom(String msg) {
        if (msg == null) return false;
        for (String w : SYMPTOM_WORDS) {
            if (msg.contains(w)) return true;
        }
        return false;
    }

    private static final String[] DISEASE_WORDS =
        {"질환","병","정보","치료","자가면역","류마티스","관절","크론","눈","안과",
         "암","종양","혈액","림프","바이오","척추","피부","염증","알고싶","알려"};

    private boolean containsDisease(String msg) {
        if (msg == null) return false;
        for (String w : DISEASE_WORDS) {
            if (msg.contains(w)) return true;
        }
        return false;
    }

    private String nvl(String s, String def) { return s != null ? s : def; }
}
