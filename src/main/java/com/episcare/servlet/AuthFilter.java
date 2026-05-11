package com.episcare.servlet;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Set;

public class AuthFilter implements Filter {

    private static final Set<String> PUBLIC_PATHS = Set.of("/login", "/register");

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  hReq  = (HttpServletRequest)  req;
        HttpServletResponse hResp = (HttpServletResponse) resp;

        String path = hReq.getServletPath();
        String ctx  = hReq.getContextPath();

        if (PUBLIC_PATHS.contains(path) || path.startsWith("/css") || path.startsWith("/js")) {
            chain.doFilter(req, resp);
            return;
        }

        HttpSession session = hReq.getSession(false);
        if (session != null && session.getAttribute("loginUser") != null) {
            chain.doFilter(req, resp);
        } else {
            hResp.sendRedirect(ctx + "/login");
        }
    }
}
