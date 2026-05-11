<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.episcare.model.Medication, java.util.List" %>
<% request.setAttribute("currentPage", "med"); %>
<%@ include file="common/header.jsp" %>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>MEDICATION</small>
      <h1>복약 관리</h1>
      <p>복약, 주사, 부작용을 일정과 함께 관리합니다.</p>
    </div>
  </div>

  <% if ("done".equals(request.getParameter("status"))) { %>
  <div class="alert-success">✅ 복약 완료로 기록되었습니다.</div>
  <% } %>
  <% if ("true".equals(request.getParameter("registered"))) { %>
  <div class="alert-success">✅ 복약 일정이 등록되었습니다.</div>
  <% } %>

  <%-- 복약 완료 / 부작용 기록 --%>
  <div class="card">
    <h2>오늘 복약 기록</h2>
    <form action="${pageContext.request.contextPath}/api/med" method="post" style="display:inline">
      <input type="hidden" name="action" value="complete">
      <button type="submit" class="btn gold">💊 복약 / 주사 완료</button>
    </form>
    <form action="${pageContext.request.contextPath}/api/med" method="post" style="display:inline">
      <input type="hidden" name="action" value="sideEffect">
      <button type="submit" class="btn">⚠️ 부작용 기록</button>
    </form>
  </div>

  <%-- 등록된 복약 목록 --%>
  <div class="card">
    <h2>등록된 복약 일정</h2>
    <%
      @SuppressWarnings("unchecked")
      List<Medication> allMeds = (List<Medication>) request.getAttribute("allMeds");
      if (allMeds == null || allMeds.isEmpty()) {
    %>
    <p style="color:var(--muted);text-align:center;padding:12px 0">등록된 복약이 없습니다.<br>아래에서 추가해보세요.</p>
    <%
      } else {
        for (Medication m : allMeds) {
    %>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:12px 0;border-bottom:1px solid #f0ebe3">
      <div>
        <b style="color:var(--navy)"><%= m.getMedName() %></b>
        <span style="margin-left:10px;color:var(--muted);font-size:13px">🕐 <%= m.getMedTime() != null ? m.getMedTime() : "-" %></span>
      </div>
      <form action="${pageContext.request.contextPath}/api/med" method="post" style="margin:0">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="medId"  value="<%= m.getId() %>">
        <button type="submit" class="btn"
                style="width:auto;padding:6px 14px;margin:0;background:#fdecea;color:#c0392b;font-size:12px"
                onclick="return confirm('삭제하시겠습니까?')">삭제</button>
      </form>
    </div>
    <%
        }
      }
    %>
  </div>

  <%-- 복약 등록 폼 --%>
  <div class="card">
    <h2>복약 일정 추가</h2>
    <form action="${pageContext.request.contextPath}/api/med" method="post">
      <input type="hidden" name="action" value="register">
      <input type="text"  name="medName" placeholder="약 이름 또는 제품명" style="margin-bottom:10px" required>
      <input type="time"  name="medTime" style="margin-bottom:10px">
      <button type="submit" class="btn primary">+ 추가</button>
    </form>
  </div>

  <%-- 이번 주 캘린더 --%>
  <div class="card">
    <h2>이번 주 복약 현황</h2>
    <%
      @SuppressWarnings("unchecked")
      java.util.Map<String,String> weekly = (java.util.Map<String,String>) request.getAttribute("weeklyStatus");
      if (weekly != null && !weekly.isEmpty()) {
    %>
    <div class="stat-grid" style="grid-template-columns:repeat(7,1fr)">
      <% for (java.util.Map.Entry<String,String> e : weekly.entrySet()) { %>
      <div class="stat">
        <b><%= e.getKey() %></b>
        <span style="font-size:10px"><%= e.getValue() %></span>
      </div>
      <% } %>
    </div>
    <% } %>
  </div>
</div>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
