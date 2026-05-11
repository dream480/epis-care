<%@ page contentType="text/html;charset=UTF-8" %>
<% request.setAttribute("currentPage", "check"); %>
<%@ include file="common/header.jsp" %>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>DAILY CHECK</small>
      <h1>건강상태 기록</h1>
      <p>오늘의 컨디션을 부드럽게 기록해보세요.</p>
    </div>
  </div>

  <%-- 저장 성공 메시지 --%>
  <% if ("true".equals(request.getParameter("saved"))) { %>
  <div class="alert-success">✅ 오늘의 건강 상태가 저장되었습니다.</div>
  <% } %>

  <form action="${pageContext.request.contextPath}/api/check" method="post">
    <div class="card">
      <h2>오늘 기분은?</h2>
      <div class="grid">
        <button type="button" class="btn feeling" onclick="pick(this)" data-value="매우 좋음">😄 매우 좋음</button>
        <button type="button" class="btn feeling" onclick="pick(this)" data-value="좋음">🙂 좋음</button>
        <button type="button" class="btn feeling" onclick="pick(this)" data-value="보통">😐 보통</button>
        <button type="button" class="btn feeling" onclick="pick(this)" data-value="불편함">☹️ 불편함</button>
      </div>
      <input type="hidden" name="feeling" id="feelingVal" value="">
    </div>

    <div class="card">
      <h2>증상 점수</h2>
      <p>질병활성도 VAS <span class="range-val"></span></p>
      <input type="range" name="vas" min="0" max="100" value="30">
      <div class="range-label"><span>0</span><span>100</span></div>

      <p>피로감</p>
      <input type="range" name="fatigue" min="1" max="10" value="5">
      <div class="range-label"><span>1</span><span>10</span></div>

      <p>통증</p>
      <input type="range" name="pain" min="1" max="10" value="4">
      <div class="range-label"><span>1</span><span>10</span></div>
    </div>

    <div class="card">
      <h2>오늘 메모</h2>
      <textarea name="memo" rows="4" placeholder="예: 아침에 손목 통증이 있었고 오후에는 피로감이 있었어요."></textarea>
    </div>

    <button type="submit" class="btn primary">기록 저장</button>
  </form>
</div>

<script>
document.querySelector('form').addEventListener('submit', function () {
  var selected = document.querySelector('.feeling.selected');
  document.getElementById('feelingVal').value = selected ? selected.dataset.value : '';
});
</script>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
