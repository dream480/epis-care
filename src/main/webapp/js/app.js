// 감정 버튼 선택
function pick(btn) {
  document.querySelectorAll('.feeling').forEach(b => b.classList.remove('selected'));
  btn.classList.add('selected');
}

// range 슬라이더 실시간 표시
document.addEventListener('DOMContentLoaded', function () {
  document.querySelectorAll('input[type=range]').forEach(function (el) {
    var label = el.previousElementSibling;
    if (label && label.tagName === 'P') {
      var display = document.createElement('span');
      display.className = 'range-val';
      display.textContent = el.value;
      label.appendChild(display);
      el.addEventListener('input', function () {
        display.textContent = el.value;
      });
    }
  });

  // AI 채팅 전송
  var aiInput = document.getElementById('aiInput');
  var chatBox = document.getElementById('chatBox');
  var aiBtn = document.getElementById('aiSendBtn');
  if (aiBtn && aiInput && chatBox) {
    aiBtn.addEventListener('click', function () {
      var msg = aiInput.value.trim();
      if (!msg) return;

      var meBubble = document.createElement('div');
      meBubble.className = 'bubble me-bubble';
      meBubble.textContent = msg;
      chatBox.appendChild(meBubble);
      aiInput.value = '';

      fetch(contextPath + '/api/ai', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'message=' + encodeURIComponent(msg)
      })
        .then(function (r) { return r.json(); })
        .then(function (data) {
          var aiBubble = document.createElement('div');
          aiBubble.className = 'bubble ai-bubble';
          aiBubble.innerHTML = '<b>EPIS AI</b><br>' + data.reply;
          chatBox.appendChild(aiBubble);
          chatBox.scrollTop = chatBox.scrollHeight;
        })
        .catch(function () {
          var aiBubble = document.createElement('div');
          aiBubble.className = 'bubble ai-bubble';
          aiBubble.innerHTML = '<b>EPIS AI</b><br>잠시 후 다시 시도해 주세요.';
          chatBox.appendChild(aiBubble);
        });

      chatBox.scrollTop = chatBox.scrollHeight;
    });
  }
});
