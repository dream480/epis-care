package com.episcare.servlet;

import com.episcare.dao.MedicationDao;
import com.episcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

public class MedServlet extends HttpServlet {

    private final MedicationDao dao = new MedicationDao();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("loginUser");
        String action = req.getParameter("action");

        try {
            switch (nvl(action)) {
                case "complete":
                    dao.logComplete(user.getId(), "done");
                    resp.sendRedirect(req.getContextPath() + "/app/med?status=done");
                    break;

                case "sideEffect":
                    dao.logComplete(user.getId(), "sideEffect");
                    resp.sendRedirect(req.getContextPath() + "/app/check");
                    break;

                case "register":
                    String medName = req.getParameter("medName");
                    String medTime = req.getParameter("medTime");
                    if (medName != null && !medName.isBlank()) {
                        dao.register(user.getId(), medName, nvl(medTime));
                    }
                    resp.sendRedirect(req.getContextPath() + "/app/med?registered=true");
                    break;

                case "delete":
                    int medId = Integer.parseInt(req.getParameter("medId"));
                    dao.deactivate(medId, user.getId());
                    resp.sendRedirect(req.getContextPath() + "/app/med");
                    break;

                default:
                    resp.sendRedirect(req.getContextPath() + "/app/med");
            }
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/app/med?error=true");
        }
    }

    private String nvl(String s) { return s != null ? s : ""; }
}
