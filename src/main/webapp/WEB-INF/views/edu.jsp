<%@ page contentType="text/html;charset=UTF-8" %>
<% request.setAttribute("currentPage", "edu"); %>
<%@ include file="common/header.jsp" %>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>THERAPY AREA</small>
      <h1>치료 정보</h1>
      <p>바이오시밀러 치료 영역을 환자 눈높이에 맞게 안내합니다.</p>
    </div>
  </div>

  <div class="list">
    <a class="item" href="${pageContext.request.contextPath}/app/disease?type=autoimmune">
      <div class="icon">🦴</div>
      <div><b>자가면역 질환</b><p>염증, 관절, 장 질환 정보</p></div>
    </a>
    <a class="item" href="${pageContext.request.contextPath}/app/disease?type=ophthalmic">
      <div class="icon">👁</div>
      <div><b>안과 질환</b><p>눈 건강과 치료 여정</p></div>
    </a>
    <a class="item" href="${pageContext.request.contextPath}/app/disease?type=oncology">
      <div class="icon">🎗</div>
      <div><b>종양 질환</b><p>항암 치료 과정 이해</p></div>
    </a>
    <a class="item" href="${pageContext.request.contextPath}/app/disease?type=hematology">
      <div class="icon">🩸</div>
      <div><b>혈액 질환</b><p>검사와 치료 관리</p></div>
    </a>
  </div>

  <div class="card">
    <h2>바이오시밀러 이해</h2>
    <p>치료 영역, 투여 방법, 정기 검사, 이상반응 확인 포인트를 쉽게 안내합니다.</p>
  </div>
</div>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
