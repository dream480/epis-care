<%@ page contentType="text/html;charset=UTF-8" %>
<% request.setAttribute("currentPage", "home"); %>
<%@ include file="common/header.jsp" %>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>PREMIUM AI CARE</small>
      <h1>EPIS care</h1>
      <p>치료 기록, 증상 변화, 진료 준비를 우아하게 정리하는 AI 환자 케어 플랫폼</p>
    </div>
    <div class="doctor-panel">
      <div class="doctor-art">👩‍⚕️</div>
      <div>
        <b>오늘의 케어를 시작할까요?</b>
        <p style="color:rgba(255,255,255,.86);margin:6px 0 0">복약, 컨디션, 증상 변화를 1분 안에 기록해요.</p>
      </div>
    </div>
  </div>

  <div class="card float">
    <span class="pill">💉 오늘의 일정</span>
    <h2 style="margin-top:14px">다음 복약 / 주사</h2>
    <% if (request.getAttribute("nextMedTime") != null) { %>
    <h1 class="time">${nextMedTime}</h1>
    <p style="color:var(--navy);font-weight:700;margin:4px 0 8px">${medName}</p>
    <% } else { %>
    <h1 class="time" style="font-size:24px;color:var(--muted)">등록 없음</h1>
    <p><a href="${pageContext.request.contextPath}/app/med" style="color:var(--navy);font-weight:700">복약 일정 등록하기 →</a></p>
    <% } %>
    <div class="stat-grid">
      <div class="stat"><b>${medRate != null ? medRate : "92%"}</b><span>복약률</span></div>
      <div class="stat"><b>${lastVas != null ? lastVas : "30"}</b><span>VAS</span></div>
      <div class="stat"><b>${lastFatigue != null ? lastFatigue : "5"}</b><span>피로감</span></div>
    </div>
  </div>

  <div class="grid" style="padding:0 0 0 0">
    <a class="tile" href="${pageContext.request.contextPath}/app/check"><span>🩺</span>상태 기록</a>
    <a class="tile" href="${pageContext.request.contextPath}/app/med"><span>💊</span>복약 관리</a>
    <a class="tile" href="${pageContext.request.contextPath}/app/edu"><span>🧬</span>치료 정보</a>
    <a class="tile" href="${pageContext.request.contextPath}/app/ai"><span>✨</span>AI 코치</a>
  </div>

  <div class="card">
    <h2>이번 달 인사이트</h2>
    <p><b>복약률 ${medRate != null ? medRate : "92%"}</b>로 안정적으로 관리되고 있어요.</p>
    <div class="progress"><div class="bar" style="width:${medRate != null ? medRate : '92%'}"></div></div>
    <p>피로감이 증가하는 날에는 수면 시간이 짧은 경향이 있어요. 다음 진료 때 함께 상담해보세요.</p>
  </div>
</div>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
