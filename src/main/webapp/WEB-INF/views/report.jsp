<%@ page contentType="text/html;charset=UTF-8" %>
<% request.setAttribute("currentPage", "report"); %>
<%@ include file="common/header.jsp" %>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>MONTHLY REPORT</small>
      <h1>월간 리포트</h1>
      <p>진료 때 보여줄 수 있는 건강 요약입니다.</p>
    </div>
  </div>

  <div class="card">
    <h2>복약률</h2>
    <h1 style="font-size:48px;color:var(--mint);margin:0">${medRate != null ? medRate : "92%"}</h1>
    <div class="progress">
      <div class="bar" style="width:${medRate != null ? medRate : '92%'}"></div>
    </div>
    <p>이번 달 복약 기록이 안정적입니다.</p>
  </div>

  <div class="card">
    <h2>증상 변화</h2>
    <div class="chart">
      <div style="height:34%"></div>
      <div style="height:56%"></div>
      <div style="height:45%"></div>
      <div style="height:72%"></div>
      <div style="height:62%"></div>
      <div style="height:78%"></div>
      <div style="height:66%"></div>
    </div>
    <p>최근 피로감이 평균보다 높게 기록되었습니다.</p>
  </div>

  <div class="card">
    <h2>AI 진료 메모</h2>
    <p>피로감 증가와 수면 상태, 약 복용 후 변화를 다음 진료 때 상담해보세요.</p>
    <a href="${pageContext.request.contextPath}/api/report/pdf" class="btn gold" style="text-align:center;display:block;text-decoration:none">📄 PDF 리포트 다운로드</a>
  </div>
</div>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
