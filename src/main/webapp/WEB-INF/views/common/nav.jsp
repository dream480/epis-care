<%@ page contentType="text/html;charset=UTF-8" %>
<%
  String cp = request.getContextPath();
  String cur = (String) request.getAttribute("currentPage");
  if (cur == null) cur = "home";
%>
<nav class="nav">
  <a href="<%= cp %>/app/home"    class="<%= cur.equals("home")   ? "active" : "" %>"><span>🏠</span>홈</a>
  <a href="<%= cp %>/app/check"   class="<%= cur.equals("check")  ? "active" : "" %>"><span>🩺</span>기록</a>
  <a href="<%= cp %>/app/edu"     class="<%= cur.equals("edu") || cur.equals("disease") ? "active" : "" %>"><span>🧬</span>정보</a>
  <a href="<%= cp %>/app/ai"      class="<%= cur.equals("ai")     ? "active" : "" %>"><span>✨</span>AI</a>
  <a href="<%= cp %>/app/report"  class="<%= cur.equals("report") ? "active" : "" %>"><span>📊</span>리포트</a>
</nav>
