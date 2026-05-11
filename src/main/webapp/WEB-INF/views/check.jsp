<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.episcare.model.HealthRecord, java.util.List" %>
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

  <% if ("true".equals(request.getParameter("saved"))) { %>
  <div class="alert-success">✅ 오늘의 건강 상태가 저장되었습니다.</div>
  <% } %>

  <%-- 기록 폼 --%>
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
      <p>질병활성도 VAS</p>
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

  <%-- 이전 기록 히스토리 --%>
  <%
    @SuppressWarnings("unchecked")
    List<HealthRecord> records = (List<HealthRecord>) request.getAttribute("healthRecords");
    if (records != null && !records.isEmpty()) {
  %>
  <div style="margin-top:8px">
    <h2 style="color:var(--navy);font-size:18px;margin:0 0 12px;display:flex;align-items:center;gap:8px">
      📋 이전 기록 <span style="font-size:13px;color:var(--muted);font-weight:400">최근 <%= records.size() %>건</span>
    </h2>
    <div class="list">
    <%
      for (HealthRecord r : records) {
        String feelingEmoji = "😐";
        if      ("매우 좋음".equals(r.getFeeling())) feelingEmoji = "😄";
        else if ("좋음".equals(r.getFeeling()))     feelingEmoji = "🙂";
        else if ("불편함".equals(r.getFeeling()))   feelingEmoji = "☹️";

        // VAS 색상 (낮을수록 초록, 높을수록 빨강)
        String vasColor = r.getVas() < 30 ? "#5bb6a8" : r.getVas() < 60 ? "#c79a47" : "#d98989";

        // 피로/통증 색상 (1-4: mint, 5-7: gold, 8-10: rose)
        String fatColor  = r.getFatigue() <= 4 ? "#5bb6a8" : r.getFatigue() <= 7 ? "#c79a47" : "#d98989";
        String painColor = r.getPain()    <= 4 ? "#5bb6a8" : r.getPain()    <= 7 ? "#c79a47" : "#d98989";

        boolean hasMemo = r.getMemo() != null && !r.getMemo().isBlank();
        String recordId = "rec-" + r.getId();
    %>
    <div class="history-card" onclick="toggleMemo('<%= recordId %>')">
      <div class="history-top">
        <div style="display:flex;align-items:center;gap:10px">
          <span style="font-size:26px"><%= feelingEmoji %></span>
          <div>
            <div style="font-weight:700;color:var(--navy);font-size:14px"><%= r.getDate() %></div>
            <div style="font-size:12px;color:var(--muted)"><%= r.getFeeling() != null && !r.getFeeling().isEmpty() ? r.getFeeling() : "기분 미기록" %></div>
          </div>
        </div>
        <div class="history-scores">
          <div class="score-badge" style="border-color:<%= vasColor %>">
            <span style="color:<%= vasColor %>">VAS</span>
            <b style="color:<%= vasColor %>"><%= r.getVas() %></b>
          </div>
          <div class="score-badge" style="border-color:<%= fatColor %>">
            <span style="color:<%= fatColor %>">피로</span>
            <b style="color:<%= fatColor %>"><%= r.getFatigue() %></b>
          </div>
          <div class="score-badge" style="border-color:<%= painColor %>">
            <span style="color:<%= painColor %>">통증</span>
            <b style="color:<%= painColor %>"><%= r.getPain() %></b>
          </div>
        </div>
      </div>
      <%-- VAS 바 --%>
      <div style="margin:10px 0 0;height:6px;background:#ede7dc;border-radius:999px;overflow:hidden">
        <div style="height:100%;width:<%= r.getVas() %>%;background:<%= vasColor %>;border-radius:999px;transition:.3s"></div>
      </div>
      <%-- 메모 (토글) --%>
      <% if (hasMemo) { %>
      <div id="<%= recordId %>" style="display:none;margin-top:10px;padding:10px 12px;background:#f8f5ef;border-radius:14px;font-size:13px;color:var(--ink);line-height:1.6">
        <%= r.getMemo() %>
      </div>
      <div style="text-align:right;margin-top:6px">
        <span style="font-size:11px;color:var(--muted)"><%= hasMemo ? "메모 있음 ▾" : "" %></span>
      </div>
      <% } %>
    </div>
    <% } %>
    </div>
  </div>
  <% } else if (records != null) { %>
  <div class="card" style="text-align:center;padding:24px">
    <p style="color:var(--muted);margin:0">아직 기록이 없어요.<br>위에서 첫 번째 기록을 남겨보세요!</p>
  </div>
  <% } %>
</div>

<style>
.history-card{
  background:var(--card);border-radius:24px;padding:16px;
  box-shadow:0 10px 28px rgba(47,39,30,.07);
  border:1px solid rgba(23,32,51,.05);cursor:pointer;
  transition:.2s
}
.history-card:hover{transform:translateY(-2px);box-shadow:0 14px 34px rgba(47,39,30,.11)}
.history-top{display:flex;justify-content:space-between;align-items:center}
.history-scores{display:flex;gap:6px}
.score-badge{
  display:flex;flex-direction:column;align-items:center;
  padding:4px 8px;border-radius:12px;border:1.5px solid;
  min-width:38px
}
.score-badge span{font-size:9px;font-weight:700;letter-spacing:.3px}
.score-badge b{font-size:14px}
</style>

<script>
document.querySelector('form').addEventListener('submit', function () {
  var selected = document.querySelector('.feeling.selected');
  document.getElementById('feelingVal').value = selected ? selected.dataset.value : '';
});
function toggleMemo(id) {
  var el = document.getElementById(id);
  if (el) el.style.display = el.style.display === 'none' ? 'block' : 'none';
}
</script>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
