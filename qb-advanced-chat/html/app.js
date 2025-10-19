const doc = document;
const chat = doc.getElementById('chat');
const messages = doc.getElementById('messages');
const input = doc.getElementById('input');
const proximity = doc.getElementById('proximity');
const pmTarget = doc.getElementById('pmTarget');
const sendBtn = doc.getElementById('send');
const closeBtn = doc.getElementById('close');
const channels = Array.from(doc.querySelectorAll('.channels button'));
let currentChannel = 'ic';

function appendMessage({ channel, author, text, proximity }) {
  const div = doc.createElement('div');
  div.className = `msg ${channel}`;
  const tag = doc.createElement('span');
  tag.className = 'tag';
  tag.textContent = channel.toUpperCase();
  const meta = doc.createElement('span');
  meta.className = 'meta';
  meta.textContent = author ? `${author}: ` : '';
  const body = doc.createElement('span');
  body.className = 'text';
  body.textContent = text;
  div.appendChild(tag);
  if (proximity && channel === 'ic') {
    const p = doc.createElement('span');
    p.className = 'tag';
    p.textContent = proximity;
    div.appendChild(p);
  }
  div.appendChild(meta);
  div.appendChild(body);
  messages.appendChild(div);
  messages.scrollTop = messages.scrollHeight;
}

function postNUI({ action, payload }) {
  const res = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'nui-resource';
  fetch(`https://${res}/${action}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(payload || {})
  });
}

window.addEventListener('message', (event) => {
  const { action, data } = event.data || {};
  if (action === 'open') {
    chat.classList.remove('hidden');
    input.focus();
  }
  if (action === 'message') {
    appendMessage(data);
  }
});

sendBtn.addEventListener('click', () => {
  const text = input.value.trim();
  if (!text) return;
  const payload = { channel: currentChannel, text };
  if (currentChannel === 'ic') payload.proximity = proximity.value;
  if (currentChannel === 'pm') payload.target = parseInt(pmTarget.value, 10) || undefined;
  postNUI({ action: 'sendMessage', payload });
  input.value = '';
});

input.addEventListener('keydown', (e) => {
  if (e.key === 'Enter') sendBtn.click();
  if (e.key === 'Escape') closeBtn.click();
});

closeBtn.addEventListener('click', () => {
  chat.classList.add('hidden');
  postNUI({ action: 'close' });
});

function updateComposerVisibility() {
  if (currentChannel === 'ic') {
    proximity.style.display = '';
    pmTarget.style.display = 'none';
  } else if (currentChannel === 'pm') {
    proximity.style.display = 'none';
    pmTarget.style.display = '';
  } else {
    proximity.style.display = 'none';
    pmTarget.style.display = 'none';
  }
}

channels.forEach((btn) => {
  btn.addEventListener('click', () => {
    channels.forEach((b) => b.classList.remove('active'));
    btn.classList.add('active');
    currentChannel = btn.dataset.chan;
    updateComposerVisibility();
    input.focus();
  });
});

updateComposerVisibility();
