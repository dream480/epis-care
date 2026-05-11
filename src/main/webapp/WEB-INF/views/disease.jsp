<%@ page contentType="text/html;charset=UTF-8" %>
<% request.setAttribute("currentPage", "disease"); %>
<%@ include file="common/header.jsp" %>
<%
  String type = request.getParameter("type");
  String title = "치료 여정";
  String subtitle = "질환 이해부터 진료 전 체크리스트까지 단계별로 확인합니다.";
  if ("autoimmune".equals(type)) {
    title = "자가면역 질환";
    subtitle = "염증, 관절, 장 질환의 치료 여정을 단계별로 안내합니다.";
  } else if ("ophthalmic".equals(type)) {
    title = "안과 질환";
    subtitle = "눈 건강과 치료 여정을 단계별로 안내합니다.";
  } else if ("oncology".equals(type)) {
    title = "종양 질환";
    subtitle = "항암 치료 과정을 단계별로 이해합니다.";
  } else if ("hematology".equals(type)) {
    title = "혈액 질환";
    subtitle = "검사와 치료 관리를 단계별로 안내합니다.";
  }
%>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>CARE JOURNEY</small>
      <h1><%= title %></h1>
      <p><%= subtitle %></p>
    </div>
  </div>

  <div class="card">
    <div class="timeline">
      <div class="step"><b>1. 질환 이해</b><p>원인, 주요 증상, 치료 목표를 쉽게 설명합니다.</p></div>
      <div class="step"><b>2. 치료 시작</b><p>투여 일정, 복약 주의사항, 검사 일정을 확인합니다.</p></div>
      <div class="step"><b>3. 상태 기록</b><p>증상 변화, 피로감, 부작용을 꾸준히 기록합니다.</p></div>
      <div class="step"><b>4. 진료 준비</b><p>AI가 진료 전 질문과 요약 리포트를 정리합니다.</p></div>
    </div>
  </div>

  <a class="btn primary" href="${pageContext.request.contextPath}/app/edu" style="text-align:center;display:block;text-decoration:none">← 치료 정보로 돌아가기</a>
</div>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
