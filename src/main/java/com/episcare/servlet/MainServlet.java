package com.episcare.servlet;

import com.episcare.dao.HealthRecordDao;
import com.episcare.dao.MedicationDao;
import com.episcare.model.HealthRecord;
import com.episcare.model.Medication;
import com.episcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class MainServlet extends HttpServlet {

    private static final Set<String> VALID_VIEWS = Set.of(
            "home", "check", "med", "edu", "disease", "ai", "report"
    );

    private final HealthRecordDao healthDao = new HealthRecordDao();
    private final MedicationDao   medDao    = new MedicationDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        String view = "home";
        if (pathInfo != null && pathInfo.length() > 1) {
            view = pathInfo.substring(1).split("/")[0];
        }
        if (!VALID_VIEWS.contains(view)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        User user = (User) req.getSession().getAttribute("loginUser");
        req.setAttribute("currentPage", view);

        try {
            if ("home".equals(view) || "report".equals(view)) {
                List<HealthRecord> records = healthDao.findByUserId(user.getId(), 30);
                String medRate = medDao.medRateThisMonth(user.getId());

                // 홈: 현재 시각 기준 가장 가까운 복약만 표시
                Medication nearest = medDao.getNearestMed(user.getId());

                req.setAttribute("healthRecords", records);
                req.setAttribute("medRate", medRate.isEmpty() ? "0%" : medRate);
                if (nearest != null) {
                    req.setAttribute("medName",     nearest.getMedName());
                    req.setAttribute("nextMedTime", nearest.getMedTime());
                }
                if (!records.isEmpty()) {
                    HealthRecord latest = records.get(0);
                    req.setAttribute("lastVas",     latest.getVas());
                    req.setAttribute("lastFatigue", latest.getFatigue());
                }
            }

            if ("check".equals(view)) {
                List<HealthRecord> records = healthDao.findByUserId(user.getId(), 10);
                req.setAttribute("healthRecords", records);
            }

            if ("med".equals(view)) {
                // 복약 관리: 등록된 전체 목록
                List<Medication> allMeds = medDao.getAllActiveMeds(user.getId());
                Map<String, String> weekly = medDao.weeklyStatus(user.getId());
                req.setAttribute("allMeds",      allMeds);
                req.setAttribute("weeklyStatus", weekly);
            }
        } catch (Exception e) {
            req.setAttribute("dbError", e.getMessage());
        }

        req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
    }
}
