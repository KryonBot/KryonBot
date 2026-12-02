const channels = [
  { key: 'ooc',  label: 'OOC' },
  { key: 'me',   label: '/me' },
  { key: 'do',   label: '/do' },
  { key: 'tw',   label: 'Tw' },
  { key: 'ad',   label: 'Ad' },
  { key: '911',  label: '911' },
  { key: '311',  label: '311' },
  { key: 'job',  label: 'Trabajo' },
  { key: 'staff',label: 'Staff' },
];

let currentChannel = 'ooc';
const elChannels = document.getElementById('channels');
const elMessages = document.getElementById('messages');
const elTextbox = document.getElementById('textbox');
const elSend = document.getElementById('send');
const elPrefix = document.getElementById('prefix');

function renderChannels(){
  elChannels.innerHTML = '';
  channels.forEach(c => {
    const pill = document.createElement('div');
    pill.className = 'channel-pill' + (c.key === currentChannel ? ' active' : '');
    pill.textContent = c.label;
    pill.addEventListener('click', () => setChannel(c.key));
    elChannels.appendChild(pill);
  });
  elPrefix.textContent = '/' + currentChannel;
}

function setChannel(key){ currentChannel = key; renderChannels(); }

function mkTime(ts){
  const d = new Date((ts || Date.now()) * 1000);
  return d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
}

function appendMessage({ channel, author, message, color, time, extra }){
  const row = document.createElement('div');
  row.className = 'message-row';
  const top = document.createElement('div'); top.className = 'top';
  const badge = document.createElement('span'); badge.className = 'badge'; badge.style.background = color || '#fff'; badge.textContent = channel.toUpperCase();
  const authorEl = document.createElement('span'); authorEl.className = 'author'; authorEl.textContent = author || '';
  const meta = document.createElement('span'); meta.className = 'meta'; meta.textContent = mkTime(time);
  top.appendChild(badge); top.appendChild(authorEl); top.appendChild(meta);

  const content = document.createElement('div'); content.className = 'content'; content.textContent = message;

  row.appendChild(top); row.appendChild(content);
  elMessages.appendChild(row);
  elMessages.scrollTop = elMessages.scrollHeight;
}

window.addEventListener('message', (e) => {
  const data = e.data || {};
  if (data.action === 'push') {
    appendMessage(data.payload);
  } else if (data.action === 'open') {
    document.querySelector('.chat').style.display = 'flex';
    setChannel(data.channel || 'ooc');
    elTextbox.focus();
  } else if (data.action === 'close') {
    document.querySelector('.chat').style.display = 'none';
  } else if (data.action === 'notify') {
    appendMessage({ channel: 'system', author: 'Sistema', message: data.message, color: '#94a3b8', time: Date.now()/1000 });
  } else if (data.action === 'clear') {
    elMessages.innerHTML = '';
  }
});

function send(){
  const text = elTextbox.value.trim();
  if (!text) return;
  fetch(`https://${GetParentResourceName()}/send`, {
    method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify({ channel: currentChannel, text })
  });
  elTextbox.value = '';
}

elSend.addEventListener('click', send);

elTextbox.addEventListener('keydown', (e) => {
  if (e.key === 'Enter') {
    e.preventDefault();
    send();
  } else if (e.key === 'Escape') {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
  }
});

renderChannels();
// start hidden
setTimeout(() => { document.querySelector('.chat').style.display = 'none'; }, 0);
