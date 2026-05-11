package com.episcare.servlet;

import com.episcare.dao.HealthRecordDao;
import com.episcare.model.HealthRecord;
import com.episcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;

public class CheckServlet extends HttpServlet {

    private final HealthRecordDao dao = new HealthRecordDao();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("loginUser");

        HealthRecord record = new HealthRecord();
        record.setUserId(user.getId());
        record.setDate(LocalDate.now().toString());
        record.setFeeling(nvl(req.getParameter("feeling"), ""));
        record.setVas(parseIntSafe(req.getParameter("vas"), 30));
        record.setFatigue(parseIntSafe(req.getParameter("fatigue"), 5));
        record.setPain(parseIntSafe(req.getParameter("pain"), 4));
        record.setMemo(nvl(req.getParameter("memo"), ""));

        try {
            dao.save(record);
        } catch (Exception e) {
            req.setAttribute("error", "저장 실패: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/check.jsp").forward(req, resp);
            return;
        }

        resp.sendRedirect(req.getContextPath() + "/app/check?saved=true");
    }

    private int parseIntSafe(String val, int def) {
        try { return Integer.parseInt(val); } catch (Exception e) { return def; }
    }

    private String nvl(String val, String def) {
        return (val != null) ? val : def;
    }
}
