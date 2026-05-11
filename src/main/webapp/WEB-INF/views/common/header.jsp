<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.episcare.model.User" %>
<%
  User loginUser = (User) session.getAttribute("loginUser");
  String userName = (loginUser != null) ? loginUser.getName() : "";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>EPIS care Premium</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app">
<div class="top-bar">
  <span class="top-user">👤 <%= userName %></span>
  <a href="${pageContext.request.contextPath}/logout" class="top-logout">로그아웃</a>
</div>
