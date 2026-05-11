<%@ page contentType="text/html;charset=UTF-8" %>
<% request.setAttribute("currentPage", "ai"); %>
<%@ include file="common/header.jsp" %>

<div class="screen">
  <div class="hero">
    <div class="brand">
      <small>AI COACH</small>
      <h1>AI 코치</h1>
      <p>궁금한 점을 입력하면 관련 메뉴를 안내해 드립니다.</p>
    </div>
  </div>

  <div class="chat" id="chatBox" style="max-height:420px;overflow-y:auto;padding:4px 0">
    <div class="bubble ai-bubble">
      <b>EPIS AI</b><br>
      안녕하세요, <b><%= loginUser != null ? loginUser.getName() : "" %></b>님!<br>
      증상, 복약, 질환 정보 등 궁금한 점을 입력해 주세요.
    </div>
  </div>

  <div style="margin-top:14px;display:flex;gap:8px">
    <input id="aiInput" placeholder="예: 피로감이 심해요" style="flex:1;margin:0">
    <button id="aiSendBtn" class="btn primary" style="width:auto;padding:15px 20px;margin:0">전송</button>
  </div>
</div>

<script>
var contextPath = '${pageContext.request.contextPath}';
var chatBox = document.getElementById('chatBox');
var aiInput = document.getElementById('aiInput');

document.getElementById('aiSendBtn').addEventListener('click', sendMessage);
aiInput.addEventListener('keydown', function(e){ if(e.key==='Enter') sendMessage(); });

function topicIcon(t) {
  var u = t.url || '';
  if (u.includes('autoimmune'))  return '🦴';
  if (u.includes('ophthalmic'))  return '👁';
  if (u.includes('oncology'))    return '🎗';
  if (u.includes('hematology'))  return '🩸';
  if (u.includes('/edu'))        return '🧬';
  if (u.includes('/med'))        return '💊';
  if (u.includes('/check'))      return '🩺';
  if (u.includes('/report'))     return '📊';
  if (u.includes('/ai'))         return '✨';
  return '📋';
}

function sendMessage() {
  var msg = aiInput.value.trim();
  if (!msg) return;

  appendBubble('me-bubble', msg);
  aiInput.value = '';

  fetch(contextPath + '/api/ai', {
    method: 'POST',
    headers: {'Content-Type':'application/x-www-form-urlencoded'},
    body: 'message=' + encodeURIComponent(msg)
  })
  .then(function(r){ return r.json(); })
  .then(function(data) {
    appendBubble('ai-bubble', '<b>EPIS AI</b><br>' + data.reply);

    if (data.topics && data.topics.length > 0) {
      var wrapper = document.createElement('div');
      wrapper.className = 'topic-list';
      data.topics.forEach(function(t) {
        var a = document.createElement('a');
        a.className = 'topic-card';
        a.href = contextPath + t.url;
        a.innerHTML =
          '<div class="topic-icon">' + topicIcon(t) + '</div>' +
          '<div><div class="topic-title">' + t.title + '</div>' +
          '<div class="topic-desc">' + t.description + '</div></div>';
        wrapper.appendChild(a);
      });
      chatBox.appendChild(wrapper);
    }

    chatBox.scrollTop = chatBox.scrollHeight;
  })
  .catch(function(){
    appendBubble('ai-bubble', '<b>EPIS AI</b><br>잠시 후 다시 시도해 주세요.');
  });

  chatBox.scrollTop = chatBox.scrollHeight;
}

function appendBubble(cls, html) {
  var el = document.createElement('div');
  el.className = 'bubble ' + cls;
  el.innerHTML = html;
  chatBox.appendChild(el);
}
</script>

<%@ include file="common/nav.jsp" %>
<%@ include file="common/footer.jsp" %>
