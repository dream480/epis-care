<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>EPIS care - 로그인</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app" style="display:flex;flex-direction:column;justify-content:center;min-height:100vh;padding:30px 20px">

  <div style="text-align:center;margin-bottom:32px">
    <div style="font-size:56px;margin-bottom:12px">👩‍⚕️</div>
    <h1 style="margin:0;color:var(--navy);font-size:28px;letter-spacing:-.5px">EPIS care</h1>
    <p style="color:var(--muted);margin:6px 0 0">AI 환자 케어 플랫폼</p>
  </div>

  <% if ("true".equals(request.getParameter("registered"))) { %>
  <div class="alert-success" style="margin-bottom:12px">✅ 회원가입이 완료되었습니다. 로그인해주세요.</div>
  <% } %>

  <% if (request.getAttribute("error") != null) { %>
  <div style="background:#fdecea;border:1px solid #f5c6cb;color:#c0392b;border-radius:16px;padding:12px 16px;margin-bottom:12px;font-size:14px">
    ⚠️ ${error}
  </div>
  <% } %>

  <div class="card">
    <h2>로그인</h2>
    <form action="${pageContext.request.contextPath}/login" method="post">
      <input type="text"     name="username" placeholder="아이디" required style="margin-bottom:10px">
      <input type="password" name="password" placeholder="비밀번호" required style="margin-bottom:10px">
      <button type="submit" class="btn primary">로그인</button>
    </form>
  </div>

  <p style="text-align:center;margin-top:16px">
    계정이 없으신가요?
    <a href="${pageContext.request.contextPath}/register" style="color:var(--navy);font-weight:700">회원가입</a>
  </p>
</div>
</body>
</html>
