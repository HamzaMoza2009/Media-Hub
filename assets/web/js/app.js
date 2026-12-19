/* Media Hub — shell, router, state, actions, assistant */

const ICONS = {
  aperture:'<circle cx="12" cy="12" r="9"/><path d="M12 3v9l7.5 4.5M12 12 4.5 16.5M12 12l7.5-4.5"/>',
  home:'<path d="M3 10.5 12 3l9 7.5"/><path d="M5 9.5V21h14V9.5"/>',
  tasks:'<rect x="3" y="4" width="18" height="17" rx="3"/><path d="M8 3v3M16 3v3M7.5 11h4M7.5 16h9"/>',
  library:'<rect x="3" y="3" width="8" height="8" rx="2"/><rect x="13" y="3" width="8" height="8" rx="2"/><rect x="3" y="13" width="8" height="8" rx="2"/><rect x="13" y="13" width="8" height="8" rx="2"/>',
  users:'<circle cx="9" cy="8" r="3.2"/><path d="M3 20c0-3.3 2.7-5.5 6-5.5s6 2.2 6 5.5"/><path d="M16 5.2A3.2 3.2 0 0 1 16 11"/><path d="M17.5 14.8c2.1.6 3.5 2.3 3.5 4.7"/>',
  sparkle:'<path d="M12 3l1.8 4.9L19 9.7l-5.2 1.8L12 16.4l-1.8-4.9L5 9.7l5.2-1.8z"/><path d="M18.5 15.5l.9 2.3 2.3.9-2.3.9-.9 2.3-.9-2.3-2.3-.9 2.3-.9z"/>',
  shield:'<path d="M12 3l7.5 3v6c0 4.4-3.1 7.9-7.5 9-4.4-1.1-7.5-4.6-7.5-9V6z"/><path d="M9 12l2.2 2.2L15.5 10"/>',
  search:'<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>',
  bell:'<path d="M6 9a6 6 0 0 1 12 0c0 4 1.5 5.5 1.5 5.5H4.5S6 13 6 9z"/><path d="M10 18a2 2 0 0 0 4 0"/>',
  chevR:'<path d="M9 5l7 7-7 7"/>',
  arrowLeft:'<path d="M15 5l-7 7 7 7"/>',
  arrowUp:'<path d="M12 19V5M6 11l6-6 6 6"/>',
  arrowDown:'<path d="M12 5v14M6 13l6 6 6-6"/>',
  arrowRight:'<path d="M5 12h14M13 6l6 6-6 6"/>',
  swipe:'<path d="M9 11.5V7a1.7 1.7 0 0 1 3.4 0v4"/><path d="M12.4 11V9.6a1.6 1.6 0 0 1 3.2 0V12"/><path d="M15.6 12v-1a1.5 1.5 0 0 1 3 0v4.6A4.4 4.4 0 0 1 14.2 20h-1.3a3.8 3.8 0 0 1-3-1.5l-2.4-3.2a1.6 1.6 0 0 1 2.5-2l1.6 1.7"/>',
  check:'<path d="M4.5 12.5l5 5 10-11"/>',
  checkCircle:'<circle cx="12" cy="12" r="9"/><path d="M8.5 12.2l2.4 2.4 4.6-5"/>',
  plus:'<path d="M12 5v14M5 12h14"/>',
  clock:'<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  file:'<path d="M6 3h8l5 5v13H6z"/><path d="M14 3v5h5"/>',
  upload:'<path d="M12 16V4M7 9l5-5 5 5"/><path d="M4 16v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3"/>',
  download:'<path d="M12 4v12M7 11l5 5 5-5"/><path d="M4 20h16"/>',
  folder:'<path d="M3 7a2 2 0 0 1 2-2h4l2 2.5h6a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
  send:'<path d="M4 12l16-8-6 16-3-6z"/><path d="M14 14l-3-2"/>',
  share:'<path d="M12 15V4M8 8l4-4 4 4"/><path d="M5 13v6a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-6"/>',
  play:'<path d="M8 5l11 7-11 7z"/>',
  camera:'<path d="M3 8.5A2 2 0 0 1 5 6.5h2l1.5-2h7L17 6.5h2a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><circle cx="12" cy="13" r="3.5"/>',
  film:'<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 4v16M17 4v16M3 9h4M3 15h4M17 9h4M17 15h4"/>',
  pen:'<path d="M4 20h4L20 8l-4-4L4 16z"/><path d="M14 6l4 4"/>',
  userPlus:'<circle cx="9.5" cy="8" r="3.2"/><path d="M3 20c0-3.4 2.9-5.6 6.5-5.6 1 0 2 .2 2.8.5"/><path d="M18 13v7M14.5 16.5h7"/>',
  x:'<path d="M6 6l12 12M18 6L6 18"/>',
  mail:'<rect x="3" y="5" width="18" height="14" rx="2.5"/><path d="M3.5 7l8.5 6 8.5-6"/>',
  message:'<path d="M4 5h16v11H9l-5 4z"/>',
  copy:'<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M15 6.5A2.5 2.5 0 0 0 12.5 4H6a2 2 0 0 0-2 2v6.5A2.5 2.5 0 0 0 6.5 15"/>',
  sun:'<circle cx="12" cy="12" r="4.2"/><path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.2 5.2l1.6 1.6M17.2 17.2l1.6 1.6M18.8 5.2l-1.6 1.6M6.8 17.2l-1.6 1.6"/>',
  moon:'<path d="M20 14.2A8.4 8.4 0 1 1 9.8 4a6.7 6.7 0 0 0 10.2 10.2z"/>',
  lock:'<rect x="4" y="10" width="16" height="11" rx="2.5"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/>',
  eye:'<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
  instagram:'<rect x="4" y="4" width="16" height="16" rx="4.5"/><circle cx="12" cy="12" r="3.6"/><circle cx="17" cy="7" r="1" fill="currentColor" stroke="none"/>',
  facebook:'<path d="M14.5 21v-7.5h2.6l.4-3h-3V8.9c0-.9.3-1.4 1.4-1.4h1.7V4.8c-.3 0-1.3-.1-2.4-.1-2.4 0-4 1.5-4 4.1v1.7H8.5v3h2.7V21z"/>',
  tiktok:'<path d="M14 4v9.8a3.4 3.4 0 1 1-3-3.4"/><path d="M14 4.5c.6 2.6 2.2 4.2 4.8 4.4"/>',
  xsocial:'<path d="M4.5 4.5l15 15M19.5 4.5l-15 15"/>'
};

function icon(name, cls) {
  return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" class="${cls || ''}">${ICONS[name] || ''}</svg>`;
}

const CAPS = {
  guest:  { tasks:false, createTask:false, library:false, manageLibrary:false, team:false, admin:false, course:true },
  member: { tasks:true,  createTask:false, library:true,  manageLibrary:false, team:'own',  admin:false },
  lead:   { tasks:true,  createTask:true,  library:true,  manageLibrary:false, team:'own',  admin:false },
  admin:  { tasks:true,  createTask:true,  library:true,  manageLibrary:true,  team:'all',  admin:true }
};

const state = {
  user: null,
  route: '/signin',
  filter: 'all',
  team: 'all',
  cat: 'All',
  query: '',
  chat: [],
  requests: DATA.requests.slice(),
  course: {},
  applyTeam: 'design',
  applied: false,
  share: null,
  focus: null,
  loading: false,
  theme: 'dark',
  taskSheet: null,
  notifOpen: false,
  notifRead: false,
  compose: null,     // create-task form state
  libTab: 'drive'    // library area: 'drive' | 'assets'
};

function applyTheme(t, persist) {
  state.theme = t;
  document.documentElement.dataset.theme = t;
  if (persist) { try { localStorage.setItem('mh-theme', t); } catch (e) {} }
}

function P(id) {
  if (!id) return { id: '', name: 'Unassigned', initials: '—', title: 'Unassigned', team: '', color: '#8a8a95', role: '' };
  return DATA.people.find(p => p.id === id) || { id, name: id, initials: '?', title: '', team: 'design', color: '#8a8a95' };
}
function currentUser() { return state.user ? P(state.user) : null; }
function caps(u) { return CAPS[(u && u.role) || 'guest']; }
function myTeam(u) { return u.role === 'admin' || u.role === 'guest' ? null : DATA.teams[u.team]; }

/* ---------------- navigation ---------------- */
function navFor(u) {
  if (!u) return [];
  if (u.role === 'guest') return [
    { path:'/course', label:'Course', icon:'play' },
    { path:'/status', label:'Status', icon:'file' },
    { path:'/assistant', label:'Ask', icon:'sparkle' }
  ];
  const base = [
    { path:'/home', label:'Home', icon:'home' },
    { path:'/tasks', label:'Tasks', icon:'tasks' }
  ];
  if (u.role === 'admin') base.push({ path:'/requests', label:'Approvals', icon:'userPlus' });
  base.push({ path:'/library', label:'Library', icon:'library' });
  if (u.role !== 'admin') base.push({ path:'/team', label:'Team', icon:'users' });
  base.push({ path:'/assistant', label:'Ask', icon:'sparkle' });
  return base.slice(0, 5);
}

const ROUTES = {
  guest: ['/home','/course','/status','/apply','/assistant','/profile'],
  member: ['/home','/tasks','/library','/team','/assistant','/profile'],
  lead: ['/home','/tasks','/library','/team','/assistant','/profile'],
  admin: ['/home','/tasks','/library','/team','/assistant','/admin','/requests','/profile']
};

function canVisit(path) {
  const u = currentUser();
  if (!u) return path === '/signin';
  if (path === '/signin') return true;
  const list = ROUTES[u.role] || [];
  const base = path.startsWith('/tasks/') ? '/tasks' : path;
  return list.includes(base);
}

function pageTitle(path) {
  if (path.startsWith('/tasks/')) return 'Task detail';
  return { '/home':'Home', '/tasks':'Tasks', '/library':'Library', '/team':'Team', '/assistant':'Assistant',
    '/admin':'Overview', '/requests':'Approvals', '/course':'Course', '/status':'Application', '/apply':'Application', '/profile':'Profile' }[path] || 'Media Hub';
}

/* Closing every open sheet/modal. Called on any route change so a sheet can never
   float on top of a screen it does not belong to. */
function closeOverlays() {
  state.compose = null;
  state.share = null;
  state.notifOpen = false;
  state.taskSheet = null;
  renderOverlays();
}

function go(path) {
  if (!canVisit(path)) path = currentUser() && currentUser().role === 'guest' ? '/course' : '/home';
  state.route = path;
  if (location.hash !== '#' + path) {
    try { history.replaceState(null, '', '#' + path); }
    catch (e) { location.hash = path; }
  }
  state.focus = null;
  closeOverlays();
  state.loading = true;
  render();
  window.scrollTo(0, 0);
  clearTimeout(loadTimer);
  loadTimer = setTimeout(() => { state.loading = false; render(); }, 330);
}
let loadTimer = null;

/* ---------------- shell ---------------- */
function brand() {
  return `<div class="logo">${icon('aperture')}</div><div class="word">Media<em>Hub</em></div>`;
}

function topAction(path, u) {
  const c = caps(u);
  if (path === '/tasks' && c.createTask) return `<button class="btn primary sm" data-act="new">${icon('plus')} New task</button>`;
  if (path === '/library' && (c.manageLibrary || c.createTask)) return `<button class="btn sm" data-act="upload">${icon('upload')} Upload</button>`;
  return '';
}

function shell(inner) {
  const u = currentUser();
  const nav = navFor(u);
  const path = state.route;
  const isActive = p => p === '/tasks' ? path.startsWith('/tasks') : path === p;

  const sideNav = nav.map(n => `<a class="nav-item ${isActive(n.path) ? 'active' : ''}" data-nav="${n.path}">
      ${icon(n.icon)}<span>${n.label}</span>
      ${n.path === '/requests' && state.requests.length ? `<span class="count">${state.requests.length}</span>` : ''}
      ${n.path === '/tasks' ? `<span class="count">${taskScope().length}</span>` : ''}
    </a>`).join('');

  const tabs = nav.map(n => `<button class="tab ${isActive(n.path) ? 'on' : ''}" data-nav="${n.path}">
      ${icon(n.icon)}<span class="lb">${n.label}</span>
    </button>`).join('');

  return `
  <aside class="sidebar">
    <div class="brand">${brand()}</div>
    <div class="side-id">
      ${av(u, 'sm')}
      <div style="min-width:0"><div class="nm">${u.name.split(' ')[0]}</div><div class="rl">${u.title}</div></div>
      <button class="icon-btn" style="width:28px;height:28px;border:0;background:none;margin-left:auto" data-nav="/profile" aria-label="Open profile">${icon('chevR')}</button>
    </div>
    ${u.team && DATA.teams[u.team] ? `<div class="side-team"><i></i>${DATA.teams[u.team].name}</div>` : ''}
    <div class="nav-list">${sideNav}</div>
    <div class="side-foot">
      <div class="side-user">
        <div style="flex:1;min-width:0"><div class="rl">Prototype build · mock data</div></div>
    </div>
  </aside>
  <div class="main">
    <header class="topbar">
      <div class="brand">${brand()}</div>
      <div class="top-title">${pageTitle(path)}</div>
      <div class="top-actions">
        ${topAction(path, u)}
        <button class="theme-sw" data-act="theme" data-id="toggle" aria-label="Switch theme">${icon(state.theme === 'dark' ? 'sun' : 'moon')}</button>
      <button class="icon-btn" data-act="notif">${icon('bell')}${state.notifRead ? '' : '<span class="dot"></span>'}</button>
        <button class="avatar-btn" type="button" data-nav="/profile" aria-label="Open profile">${av(u, 'sm')}</button>
      </div>
    </header>
    ${inner}
  </div>
  <nav class="tabbar">${tabs}</nav>`;
}

/* ---------------- router ---------------- */
function render() {
  const u = currentUser();
  const app = document.getElementById('app');
  if (!u) { app.innerHTML = signinView(); return; }

  let inner = '';
  const path = state.route;
  if (state.loading) inner = skeletonView();
  else if (path === '/home') inner = homeView();
  else if (path === '/tasks') inner = tasksView();
  else if (path.startsWith('/tasks/')) {
    const tid = path.split('/')[2];
    if (window.innerWidth >= 1000) inner = taskView(tid);
    else { inner = tasksView(); state.taskSheet = tid; }
  }
  else if (path === '/library') inner = libraryView();
  else if (path === '/team') inner = teamView();
  else if (path === '/assistant') inner = assistantView();
  else if (path === '/admin') inner = adminView();
  else if (path === '/requests') inner = requestsView();
  else if (path === '/course') inner = courseView();
  else if (path === '/status') inner = statusView();
  else if (path === '/apply') inner = applyView();
  else if (path === '/profile') inner = profileView();
  else inner = homeView();

  const wrapped = inner.includes('class="screen') ? inner : `<div class="screen">${inner}</div>`;
  app.innerHTML = shell(wrapped);
  document.body.classList.toggle('chat-lock', path === '/assistant');
  if (path === '/assistant') window.scrollTo(0, 0);

  if (state.focus === 'libSearch') {
    const el = document.getElementById('libSearch');
    if (el) { el.focus(); el.setSelectionRange(el.value.length, el.value.length); }
  }
  if (state.focus === 'chatInput') {
    const el = document.getElementById('chatInput');
    if (el) el.focus();
  }
  const chatBox = document.querySelector('.chat-screen .chat');
  if (chatBox) chatBox.scrollTop = chatBox.scrollHeight;
  renderOverlays();
  markImages(document);
}

/* ---------------- skeleton ---------------- */
function skeletonView() {
  return `<div class="screen" aria-busy="true">
    <div style="padding:22px 18px 0">
      <div class="sk sk-h"></div>
      <div class="sk sk-sub"></div>
    </div>
    <div style="padding:0 18px">
      <div class="sk sk-hero" style="height:300px;border-radius:28px"></div>
      <div class="sk-mosaic"><i></i><i></i><i></i><i></i><i></i></div>
      <div class="sk-card"><div class="sk-row"><div class="sk sk-av"></div>
        <div class="sk-lines"><div class="sk sk-l1"></div><div class="sk sk-l2"></div></div>
        <div class="sk sk-pill"></div></div></div>
      <div class="sk-card"><div class="sk-row"><div class="sk sk-av"></div>
        <div class="sk-lines"><div class="sk sk-l1" style="width:58%"></div><div class="sk sk-l2" style="width:36%"></div></div>
        <div class="sk sk-pill"></div></div></div>
      <div class="sk-card"><div class="sk-row"><div class="sk sk-av"></div>
        <div class="sk-lines"><div class="sk sk-l1" style="width:66%"></div><div class="sk sk-l2" style="width:41%"></div></div>
        <div class="sk sk-pill"></div></div></div>
    </div>
  </div>`;
}

/* ---------------- overlays ---------------- */
/* ---------------- create task ---------------- */
const esc = (v) => String(v == null ? '' : v).replace(/[&<>"]/g, (m) => ({ '&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;' }[m]));

function fmtDue(iso) {
  if (!iso) return 'No deadline';
  const d = new Date(iso + 'T12:00:00');
  if (isNaN(d.getTime())) return 'No deadline';
  const wd = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'][d.getDay()];
  const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getMonth()];
  return `${wd} ${d.getDate()} ${mo}`;
}

/* Claiming from the open pool. The card animates out, then the lists re-render. */
function claimTask(id) {
  const t = DATA.tasks.find((x) => x.id === id);
  const u = currentUser();
  if (!t || !u || t.assignee) return;
  const card = document.querySelector(`.pool-card[data-pool="${id}"]`);
  if (card) card.classList.add('claimed');
  setTimeout(() => {
    t.assignee = u.id;
    if (t.status === 'todo') t.status = 'progress';
    toast(`Claimed — ${t.title.split('—')[0].trim()} is yours`);
    render();
  }, 200);
}

function releaseTask(id) {
  const t = DATA.tasks.find((x) => x.id === id);
  const u = currentUser();
  if (!t || !u) return;
  if (t.assignee !== u.id && u.role !== 'admin') return;
  t.assignee = null;
  toast('Released to the open pool');
  go('/tasks');
}

function openCompose() {
  const u = currentUser();
  state.compose = {
    title: '', desc: '', type: 'normal',
    team: u && u.team && DATA.teams[u.team] ? u.team : 'design',
    due: ''
  };
  renderOverlays();
}

function createTask() {
  const c = state.compose;
  if (!c || !c.title.trim()) return;
  const id = 't' + (DATA.tasks.length + 30);
  DATA.tasks.unshift({
    id,
    type: c.type,
    team: c.team,
    title: c.title.trim(),
    desc: c.desc.trim() || 'No description yet.',
    assignee: null,   // tasks are created unowned and claimed from the pool
    status: 'todo',
    priority: 'medium',
    deadline: fmtDue(c.due),
    due: c.due || '',
    image: 'assets/img/shoot-bookfair.jpg',
    subtasks: c.type === 'tree' ? [] : undefined,
    comments: [],
    attachments: []
  });
  state.compose = null;
  state.taskSheet = null;
  state.filter = 'all';
  toast(c.type === 'tree' ? 'Tree task created — add its first subtask' : 'Task created');
  go('/tasks');
}

function renderCompose(box) {
  const c = state.compose;
  const teams = ['design', 'photo', 'edit'];
  const members = DATA.people.filter((p) => p.team === c.team && p.role !== 'admin' && p.role !== 'guest');
  box.innerHTML = `
  <div class="overlay" data-act="composecancel"></div>
  <div class="sheet compose-sheet">
    <div class="grab"></div>
    <div class="sheet-head">
      <div>
        <div class="eyebrow">New</div>
        <h2>Create task</h2>
      </div>
      <button class="icon-btn" data-act="composecancel" aria-label="Close">${icon('x')}</button>
    </div>

    <div class="cs-body">
      <label class="fl" for="cTitle">Title</label>
      <input class="fi" id="cTitle" data-act="ctitle" placeholder="e.g. Courtside set, second half" value="${esc(c.title)}" autocomplete="off" />

      <label class="fl" for="cDesc">Description</label>
      <textarea class="fi ta" id="cDesc" data-act="cdesc" placeholder="What needs to be done — add links, sizes or notes for the owner">${esc(c.desc)}</textarea>

      <label class="fl">Task type</label>
      <div class="type-cards">
        <button class="type-card ${c.type === 'normal' ? 'on' : ''}" data-act="composetype" data-id="normal" aria-pressed="${c.type === 'normal'}">
          <span class="tc-ic">${icon('file')}</span>
          <span class="tc-t">Normal task</span>
          <span class="tc-d">One clear job with one status.</span>
          <span class="tc-check">${icon('check')}</span>
        </button>
        <button class="type-card ${c.type === 'tree' ? 'on' : ''}" data-act="composetype" data-id="tree" aria-pressed="${c.type === 'tree'}">
          <span class="tc-ic">${icon('tasks')}</span>
          <span class="tc-t">Tree task</span>
          <span class="tc-d">A big job that splits into subtasks with a progress bar.</span>
          <span class="tc-check">${icon('check')}</span>
        </button>
      </div>
      ${c.type === 'tree'
        ? `<div class="hint">${icon('tasks')} This task gets a progress bar and holds subtasks. Add the first one after it is created.</div>`
        : `<div class="hint">${icon('file')} One owner, one status. Best for a single deliverable.</div>`}

      <label class="fl" for="cTeam">Team</label>
      <select class="fi" id="cTeam" data-act="composeteam">
        ${teams.map((k) => `<option value="${k}" ${c.team === k ? 'selected' : ''}>${DATA.teams[k].name}</option>`).join('')}
      </select>

      <div class="hint" style="margin-top:14px">${icon('users')} This task starts unowned. It lands in the open pool and anyone on the team can claim it.</div>

      <label class="fl" for="cDue">Due date <span class="opt">optional</span></label>
      <input class="fi" id="cDue" type="date" data-act="composedue" value="${c.due}" />
      <div class="hint">Leave it empty if the task has no deadline.</div>
    </div>

    <div class="cs-actions">
      <button class="btn" data-act="composecancel">Cancel</button>
      <button class="btn primary" id="cCreate" data-act="composecreate" ${c.title.trim() ? '' : 'disabled'}>Create task</button>
    </div>
  </div>`;
}

function renderOverlays() {
  const box = document.getElementById('sheet');
  if (!box) return;
  if (state.compose) { renderCompose(box); return; }
  if (state.share) { renderSheet(); markImages(box); return; }
  if (state.notifOpen) { renderNotif(box); return; }
  if (state.taskSheet && !state.loading) { renderTaskSheet(box); markImages(box); return; }
  box.innerHTML = '';
}

function notifs() {
  return [
    ['tasks', 'Omar assigned you “Basketball semifinal gallery”', '12 min ago', true],
    ['message', 'Salma commented on “Team portrait retouch — batch 2”', '1 hour ago', true],
    ['clock', '“Instagram carousel — semifinal result” is due today', '3 hours ago', false],
    ['userPlus', 'Laila Ibrahim applied to join Photography', 'yesterday', false]
  ];
}

function renderNotif(box) {
  const list = state.notifRead ? [] : notifs();
  box.innerHTML = `
    <div class="overlay" data-act="closenotif"></div>
    <div class="sheet" style="max-height:82vh">
      <div class="grab"></div>
      <div class="sheet-head">
        <div><div class="eyebrow">Inbox</div><h2>Notifications</h2></div>
        <button class="icon-btn" data-act="closenotif">${icon('x')}</button>
      </div>
      ${list.length ? `
        <div style="margin-top:8px">
          ${list.map(([ic, t, m, unread]) => `<div class="notif ${unread ? 'unread' : ''}">
            <div class="ic">${icon(ic)}</div>
            <div style="flex:1"><div class="t">${t}</div><div class="m">${m}</div></div>
            ${unread ? '<div class="unread-dot"></div>' : ''}
          </div>`).join('')}
        </div>
        <button class="btn block" style="margin-top:14px" data-act="markread">Mark all as read</button>`
      : `<div class="empty" style="margin-top:14px;border:0;background:none">
          <div class="ic">${icon('bell')}</div>
          <div class="t">You're all caught up</div>
          <div class="d">New comments, assignments and deadlines land here.</div>
        </div>`}
    </div>`;
}

function renderTaskSheet(box) {
  const t = DATA.tasks.find(x => x.id === state.taskSheet);
  if (!t) { box.innerHTML = ''; return; }
  box.innerHTML = `
    <div class="sheet-backdrop" data-act="closetask"></div>
    <div class="sheet task-sheet" id="taskSheet">
      <div class="grab" id="tsGrab"></div>
      <div class="ts-head">
        <div class="t">${DATA.teams[t.team].name} · ${t.type === 'tree' ? 'Tree task' : 'Normal task'}</div>
        <button class="icon-btn" data-act="closetask">${icon('x')}</button>
      </div>
      <div class="ts-scroll">${taskView(t.id, true)}</div>
    </div>`;
}

function closeTaskSheet() {
  state.taskSheet = null;
  go('/tasks');
}

/* ---------------- toast ---------------- */
let toastTimer = null;
function toast(msg) {
  const el = document.getElementById('toast');
  el.textContent = msg;
  el.classList.add('on');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.classList.remove('on'), 2200);
}

/* ---------------- share sheet ---------------- */
function draftCaption(kind, item) {
  if (kind === 'task') {
    const team = DATA.teams[item.team].name;
    return `${item.title} — ${team} team, Media Hub.\nShot, cut and graded by the school media team this week. #MediaHub #SchoolMedia`;
  }
  return `${item.name} from our ${item.cat} library.\nEverything the Media Hub team shoots and edits lives here. #MediaHub #SchoolMedia`;
}

function openShare(kind, id) {
  const item = kind === 'task' ? DATA.tasks.find(t => t.id === id) : DATA.library.find(a => a.id === id);
  if (!item) return;
  const img = kind === 'task' ? (item.image || 'assets/img/shoot-track.jpg') : item.img;
  const isVideo = kind === 'asset' ? item.type === 'vid' : item.type === 'tree';
  state.share = {
    kind, id, img, isVideo,
    title: kind === 'task' ? item.title : item.name,
    res: isVideo ? '1920 × 1080' : '2400 × 1600',
    dur: isVideo ? (DURATIONS[item.id] || '00:42') : '',
    caption: draftCaption(kind, item),
    sent: null
  };
  renderOverlays();
}

function closeShare() {
  state.share = null;
  renderOverlays();
}

function renderSheet() {
  const box = document.getElementById('sheet');
  if (!box || !state.share) return;
  const s = state.share;
  const len = s.caption.length;
  box.innerHTML = `
    <div class="overlay" data-act="closeshare"></div>
    <div class="sheet">
      <div class="grab"></div>
      <div class="sheet-head">
        <div>
          <div class="eyebrow">Share to social</div>
          <h2>${s.title}</h2>
        </div>
        <button class="icon-btn" data-act="closeshare">${icon('x')}</button>
      </div>

      <div class="share-prev">
        <img src="${s.img}" alt="">
        <div class="vf"><i></i><i></i><i></i><i></i></div>
        ${s.isVideo ? `<div class="play sm">${icon('play')}</div>` : ''}
        <span class="mchip res">${s.res}</span>
        ${s.dur ? `<span class="mchip dur">${s.dur}</span>` : ''}
      </div>

      <label>Caption</label>
      <textarea id="shareCaption" data-act="caption">${s.caption}</textarea>
      <div class="share-row">
        <span id="capCount">${len} characters</span>
        <button class="btn sm" id="copyBtn" data-act="copy">${icon('copy')} Copy caption</button>
      </div>

      ${s.sent ? `<div class="sent">${icon('checkCircle')} Shared to ${s.sent}</div>` : ''}

      <div class="share-actions">
        <button class="btn primary" data-act="sharesheet">${icon('share')} Share sheet</button>
        <button class="btn" data-act="download">${icon('download')} Download</button>
      </div>

      <div class="share-apps">
        ${[['Instagram','instagram'],['Facebook','facebook'],['TikTok','tiktok'],['X','xsocial']].map(([n,i]) =>
          `<button class="share-app" data-act="platform" data-id="${n}">${icon(i)}<span>${n}</span></button>`).join('')}
      </div>
      <div class="fine" style="text-align:center;font-size:10px;color:var(--dim);margin-top:12px">
        Prototype · copy and download are real, the platform shortcuts are simulated.
      </div>
    </div>`;
}

function downloadShareImage() {
  const s = state.share;
  if (!s) return;
  const a = document.createElement('a');
  a.href = s.img;
  a.download = (s.title || 'media-hub').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') + '.jpg';
  document.body.appendChild(a);
  a.click();
  a.remove();
  toast('Image downloaded');
}

async function nativeShare() {
  const s = state.share;
  if (!s) return;
  const payload = { title: s.title, text: s.caption, url: location.href };
  if (navigator.share) {
    try { await navigator.share(payload); toast('Shared'); return; }
    catch (e) { if (e && e.name === 'AbortError') return; }
  }
  try { await navigator.clipboard.writeText(s.caption); } catch (e) {}
  toast('Share sheet opens on a phone — caption copied');
}

/* ---------------- assistant ---------------- */
function seedChat(u) {
  if (u.role === 'guest') {
    return [
      { role:'user', html:'Summarise the course for me' },
      { role:'ai', html: aiReply('summarise the course', u) },
      { role:'user', html:'What do I need to apply?' },
      { role:'ai', html: aiReply('what do i need to apply', u) }
    ];
  }
  if (u.role === 'admin') {
    return [
      { role:'user', html:'Who is behind this week?' },
      { role:'ai', html: aiReply('who is behind this week', u) },
      { role:'user', html:'What is overdue?' },
      { role:'ai', html: aiReply('what is overdue', u) }
    ];
  }
  return [
    { role:'user', html:'What’s overdue for me?' },
    { role:'ai', html: aiReply('what is overdue for me', u) },
    { role:'user', html:'What’s left on Sports Day?' },
    { role:'ai', html: aiReply('what is left on sports day', u) }
  ];
}

function srcLine(txt) {
  return `<div class="src">${icon('tasks')} ${txt}</div>`;
}

function aiReply(q, u) {
  const ql = q.toLowerCase();
  const scope = taskScope();
  const overdue = scope.filter(t => String(t.deadline).startsWith('Overdue'));
  const mine = scope.filter(t => t.assignee === u.id || (t.subtasks || []).some(s => s.assignee === u.id));

  if (u.role === 'guest' && !(ql.includes('course') || ql.includes('apply') || ql.includes('module') || ql.includes('join') || ql.includes('team do'))) {
    return `I can help with the course and your application, but the team's work stays inside the team. Finish Media Team Foundations and the application opens.${srcLine('Guest access · course and application only')}`;
  }

  if (ql.includes('overdue')) {
    if (u.role === 'admin') {
      return `Three tasks are past their date, one on each team.<ul>
        <li><b>Archive October footage</b> — Kareem, 2 days late</li>
        <li><b>Backdrop + lighting test</b> — Ali, 1 day late</li>
        <li><b>Book fair poster</b> — Salma, 1 day late</li></ul>
        Editing has the oldest one. Want me to nudge Kareem?${srcLine('Tasks · all teams · just now')}`;
    }
    if (!overdue.length) {
      return `Nothing of yours is overdue. Two things are due today:<ul>
        <li><b>Instagram carousel — semifinal result</b> (in review)</li>
        <li><b>Basketball gallery</b> (waiting on Nour)</li></ul>${srcLine('Tasks · ' + DATA.teams[u.team].name + ' · just now')}`;
    }
    return `One thing is overdue on your team:<ul>
      <li><b>${overdue[0].title}</b> · ${P(overdue[0].assignee).name.split(' ')[0]} · ${overdue[0].deadline.replace('Overdue ', '')} late, still ${overdue[0].status === 'progress' ? 'in progress' : 'to do'}</li></ul>
      Two more are due today. Nothing else is slipping.${srcLine('Tasks · ' + DATA.teams[u.team].name + ' · just now')}`;
  }

  if (ql.includes('sports day') || ql.includes('left on')) {
    const t = DATA.tasks.find(x => x.id === 't1');
    const left = t.subtasks.filter(s => s.status !== 'done');
    return `Sports Day is ${t.subtasks.filter(s => s.status === 'done').length} of ${t.subtasks.length} done, due Monday. What is left:<ul>
      ${left.map(s => `<li><b>${s.title}</b> — ${P(s.assignee).name.split(' ')[0]}, ${s.status === 'progress' ? 'in progress' : s.status === 'review' ? 'in review' : 'not started'}</li>`).join('')}
    </ul>The photo grade is the blocker: the carousel and the reel both need those frames.${srcLine('Sports Day 2026 · updated 12 min ago')}`;
  }

  if (ql.includes('caption')) {
    return `Try this for the semifinal carousel:<br><br>
      <b>“Semifinal. Won on the last possession. 🏀”</b><br>
      Slide 1: final score · Slide 2: the dunk frame · Slide 3: bench reaction · Slide 4: next match, Tuesday.<br><br>
      Keep it to one line and put the score in the image, not the caption.${srcLine('Drafted from Basketball semifinal gallery')}`;
  }

  if (ql.includes('idea') || ql.includes('post')) {
    return `Three that fit this week:<ul>
      <li><b>Behind the lens</b> — 15s vertical of Mariam culling the sports day set</li>
      <li><b>Score in 3 frames</b> — the winning basket as a photo sequence</li>
      <li><b>Crew call</b> — carousel of the three leads and what their team shot this term</li></ul>${srcLine('Based on 14 tasks this week')}`;
  }

  if (ql.includes('course') || ql.includes('summar')) {
    return `Media Team Foundations is six short modules, about 52 minutes:<ul>
      <li><b>1–3</b> How the team works, framing and exposure, shooting for the edit</li>
      <li><b>4–5</b> Editing from assembly to first cut, design rules for school posts</li>
      <li><b>6</b> Delivery standards and file naming</li></ul>
      You are 3 of 6 through. Finish module 4 and the application unlocks.${srcLine('Course · Media Team Foundations')}`;
  }

  if (ql.includes('apply') || ql.includes('join')) {
    return `Three things and you are done:<ul>
      <li>Finish the course (3 modules left)</li>
      <li>Pick a team: Design, Photo or Editing</li>
      <li>Attach two samples and a line on when you are free</li></ul>
      Miss Maha reviews on Sundays and replies either way.${srcLine('Applications · reviewed weekly')}`;
  }

  if (ql.includes('who') || ql.includes('behind') || ql.includes('team')) {
    if (u.role === 'admin') {
      return `Behind this week: <b>Omar</b> (3 done, 1 overdue), <b>Nour</b> (2 done, nothing late), <b>Youssef</b> (1 done).<ul>
        <li>Design is the busiest: 4 open, one poster late</li>
        <li>Editing is the quietest: the archive task has sat 2 days</li></ul>
        Want a one-line note to the three leads?${srcLine('Tasks · 10 people · just now')}`;
    }
    if (u.role === 'guest') {
      return `Three teams: Graphic Design (Omar), Photography (Nour) and Editing (Youssef), plus Miss Maha who runs the program. Guests see the course and their application until they join.${srcLine('Program · public view')}`;
    }
    return `${DATA.teams[u.team].name} this week:<ul>
      <li><b>Omar</b> — Sports Day recap in progress</li>
      <li><b>Salma</b> — portraits in progress, backdrop in review</li>
      <li><b>Ziad</b> — carousel in review, due today</li></ul>${srcLine('Tasks · ' + DATA.teams[u.team].name + ' · just now')}`;
  }

  if (ql.includes('note') || ql.includes('draft')) {
    return `Draft to the three leads:<br><br>
      “Quick one — sports day pack goes out Monday. Photo grade first, then the reel and the carousel. Shout if anything is stuck.”<br><br>
      Want it shorter?${srcLine('Drafted by Media Hub')}`;
  }

  const open = mine.filter(t => t.status !== 'done');
  return `You have ${open.length} open task${open.length === 1 ? '' : 's'}${open.length ? ':' : '.'}<ul>
    ${open.slice(0, 4).map(t => `<li><b>${t.title}</b> — ${t.deadline}</li>`).join('')}
  </ul>Ask me for a status, a caption, or what is left on any task.${srcLine('Tasks · just now')}`;
}

/* ---------------- actions ---------------- */
function handleClick(e) {
  if (suppressClick) return;
  const navEl = e.target.closest('[data-nav]');
  if (navEl) { closeShare(); go(navEl.dataset.nav); return; }

  const el = e.target.closest('[data-act]');
  if (!el) return;
  const act = el.dataset.act;
  const id = el.dataset.id;

  if (act === 'signin') {
    state.user = id;
    state.chat = seedChat(P(id));
    state.applied = false;
    state.course = {};
    go(P(id).role === 'guest' ? '/course' : '/home');
    return;
  }
  if (act === 'signout') {
    state.user = null; state.chat = []; closeShare(); go('/signin'); return;
  }

  if (act === 'theme') {
    const next = id === 'toggle' ? (state.theme === 'dark' ? 'light' : 'dark') : id;
    applyTheme(next, true);
    render();
    return;
  }

  if (act === 'notif') { state.share = null; state.notifOpen = true; renderOverlays(); return; }
  if (act === 'closenotif') { state.notifOpen = false; renderOverlays(); return; }
  if (act === 'markread') { state.notifRead = true; renderOverlays(); toast('All caught up'); return; }
  if (act === 'closetask') { closeTaskSheet(); return; }

  if (act === 'share') { openShare(el.dataset.kind, id); return; }
  if (act === 'closeshare') { closeShare(); return; }

  if (act === 'copy') {
    const s = state.share; if (!s) return;
    const done = () => {
      const btn = document.getElementById('copyBtn');
      if (btn) btn.innerHTML = icon('check') + ' Copied';
      toast('Caption copied');
    };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(s.caption).then(done).catch(done);
    else done();
    return;
  }
  if (act === 'download') { downloadShareImage(); return; }
  if (act === 'sharesheet') { nativeShare(); return; }
  if (act === 'platform') {
    if (!state.share) return;
    state.share.sent = id;
    renderSheet();
    toast('Opening ' + id + '…');
    return;
  }

  if (act === 'clearsearch') { state.query = ''; state.cat = 'All'; render(); return; }
  if (act === 'filter') { state.filter = id; render(); return; }
  if (act === 'teamfilter') { state.team = id; render(); return; }
  if (act === 'cat') { state.cat = id; render(); return; }

  if (act === 'complete') {
    e.stopPropagation();
    const t = DATA.tasks.find(x => x.id === id);
    if (t) {
      t.status = t.status === 'done' ? 'progress' : 'done';
      toast(t.status === 'done' ? 'Task marked done — share it now' : 'Task reopened');
      render();
    }
    return;
  }

  if (act === 'sub') {
    const t = DATA.tasks.find(x => x.id === el.dataset.task);
    const s = t && t.subtasks.find(x => x.id === id);
    if (s) {
      s.status = s.status === 'done' ? 'todo' : 'done';
      const pr = progressOf(t);
      if (pr.done === pr.total) t.status = 'review';
      toast(`Subtask ${s.status === 'done' ? 'done' : 'reopened'} · parent ${pr.done}/${pr.total}`);
      render();
    }
    return;
  }

  if (act === 'module') { state.course[id] = !state.course[id]; render(); toast(state.course[id] ? 'Module complete' : 'Module reopened'); return; }
  if (act === 'applyteam') { state.applyTeam = id; render(); return; }
  if (act === 'apply') {
    state.applied = true;
    go('/status');
    toast('Application sent to Miss Maha');
    return;
  }

  if (act === 'approve' || act === 'decline') {
    const r = state.requests.find(x => x.id === id);
    state.requests = state.requests.filter(x => x.id !== id);
    render();
    toast(r ? (act === 'approve' ? `${P(r.person).name.split(' ')[0]} added to ${DATA.teams[r.team].name}` : 'Request declined') : 'Done');
    return;
  }

  if (act === 'ask') {
    const q = decodeURIComponent(id);
    state.chat.push({ role:'user', html: q });
    state.chat.push({ role:'ai', html: aiReply(q, currentUser()) });
    render();
    return;
  }

  if (act === 'chatsend') {
    const input = document.getElementById('chatInput');
    const q = input && input.value.trim();
    if (!q) return;
    state.chat.push({ role:'user', html: q });
    state.chat.push({ role:'ai', html: aiReply(q, currentUser()) });
    state.focus = 'chatInput';
    render();
    return;
  }

  if (act === 'comment') { toast('Comment added'); return; }
  if (act === 'asset') { toast('Opening asset preview'); return; }
  if (act === 'downloadasset') {
    const a = DATA.library.find(x => x.id === id);
    if (a) {
      const link = document.createElement('a');
      link.href = a.img;
      link.download = a.name.toLowerCase().replace(/[^a-z0-9]+/g, '-') + '.jpg';
      document.body.appendChild(link); link.click(); link.remove();
    }
    toast('Download started');
    return;
  }
  if (act === 'upload') { toast('Upload is disabled in the prototype'); return; }
  if (act === 'new') { openCompose(); return; }
  if (act === 'claim') { claimTask(id); return; }
  if (act === 'release') { releaseTask(id); return; }
  if (act === 'libtab') { state.libTab = id; state.cat = 'All'; state.query = ''; render(); return; }
  if (act === 'composetype') { state.compose.type = id; renderOverlays(); return; }
  if (act === 'composecancel') { state.compose = null; renderOverlays(); return; }
  if (act === 'composecreate') { createTask(); return; }
  if (act === 'assign') { toast('Assignee picker comes with the build'); return; }
  if (act === 'noop') { return; }
}

function handleInput(e) {
  const el = e.target.closest('[data-act="search"]');
  if (el) { state.query = el.value; state.focus = 'libSearch'; render(); return; }
  const cap = e.target.closest('[data-act="caption"]');
  if (cap && state.share) {
    state.share.caption = cap.value;
    const c = document.getElementById('capCount');
    if (c) c.textContent = cap.value.length + ' characters';
  }
}

function handleKey(e) {
  if (e.key === 'Enter' && e.target.id === 'chatInput') {
    e.preventDefault();
    const q = e.target.value.trim();
    if (!q) return;
    state.chat.push({ role:'user', html: q });
    state.chat.push({ role:'ai', html: aiReply(q, currentUser()) });
    state.focus = 'chatInput';
    render();
  }
}

/* ---------------- swipe + sheet drag ---------------- */
let swipe = null, suppressClick = false;

function swipeDown(e) {
  if (state.loading) return;
  const card = e.target.closest('.task-card[data-task]');
  if (!card || (e.button !== undefined && e.button > 0)) return;
  swipe = { card, x0: e.clientX, y0: e.clientY, dx: 0, moved: false, id: card.dataset.task };
}
function swipeMove(e) {
  if (!swipe) return;
  const dx = e.clientX - swipe.x0, dy = e.clientY - swipe.y0;
  if (!swipe.moved) {
    if (Math.abs(dy) > 14 && Math.abs(dy) > Math.abs(dx)) { swipe = null; return; }
    if (Math.abs(dx) < 9) return;
    swipe.moved = true;
    swipe.card.classList.add('dragging');
    const wrap = swipe.card.closest('.swipe-wrap');
    if (wrap) {
      wrap.classList.add('is-dragging');
      wrap.querySelectorAll('.swipe-hint').forEach(h => { h.hidden = false; });
    }
  }
  swipe.dx = dx;
  const lim = Math.max(-150, Math.min(150, dx));
  swipe.card.style.transform = `translateX(${lim}px)`;
  swipe.card.style.opacity = String(1 - Math.min(.22, Math.abs(dx) / 620));
}
function swipeUp() {
  if (!swipe) return;
  const { card, dx, moved, id } = swipe;
  card.classList.remove('dragging');
  const wrap = card.closest('.swipe-wrap');
  if (wrap) {
    wrap.classList.remove('is-dragging');
    wrap.querySelectorAll('.swipe-hint').forEach(h => { h.hidden = true; });
  }
  card.style.transform = ''; card.style.opacity = '';
  swipe = null;
  if (moved) {
    suppressClick = true;
    setTimeout(() => { suppressClick = false; }, 260);
    if (Math.abs(dx) > 70) cycleStatus(id, dx < 0 ? 1 : -1);
  }
}
function cycleStatus(id, dir) {
  const t = DATA.tasks.find(x => x.id === id);
  if (!t) return;
  const order = ['todo', 'progress', 'review', 'done'];
  const i = order.indexOf(t.status);
  t.status = order[(i + dir + 4) % 4];
  const label = { todo:'To do', progress:'In progress', review:'In review', done:'Done' }[t.status];
  toast(`${t.title.length > 24 ? t.title.slice(0, 24) + '…' : t.title} → ${label}`);
  render();
}

let tsDrag = null;
function tsDown(e) {
  const sheet = document.getElementById('taskSheet');
  if (!sheet) return;
  if (!e.target.closest('.grab, .ts-head')) return;
  tsDrag = { sheet, y0: e.clientY, dy: 0 };
  sheet.classList.add('dragging');
}
function tsMove(e) {
  if (!tsDrag) return;
  const dy = Math.max(0, e.clientY - tsDrag.y0);
  tsDrag.dy = dy;
  tsDrag.sheet.style.transform = `translateY(${dy}px)`;
}
function tsUp() {
  if (!tsDrag) return;
  const { sheet, dy } = tsDrag;
  sheet.classList.remove('dragging');
  sheet.style.transform = '';
  tsDrag = null;
  if (dy > 100) closeTaskSheet();
}

/* ---------------- global listeners ---------------- */
/* Create-task form: keep state in sync without re-rendering, so focus is never lost. */
document.addEventListener('input', (e) => {
  const act = e.target.dataset && e.target.dataset.act;
  if (!state.compose) return;
  if (act === 'ctitle') {
    state.compose.title = e.target.value;
    const btn = document.getElementById('cCreate');
    if (btn) btn.disabled = !e.target.value.trim();
  }
  if (act === 'cdesc') state.compose.desc = e.target.value;
});

document.addEventListener('change', (e) => {
  const act = e.target.dataset && e.target.dataset.act;
  if (!state.compose) return;
  if (act === 'composeteam') { state.compose.team = e.target.value; state.compose.assignee = ''; renderOverlays(); }
  if (act === 'composedue') state.compose.due = e.target.value;
});

/* Images fade in when they decode, so nothing pops in mid-layout. */
function markImages(root) {
  (root || document).querySelectorAll('img').forEach((img) => {
    if (img.complete && img.naturalWidth) img.classList.add('loaded');
    else img.addEventListener('load', () => img.classList.add('loaded'), { once: true });
  });
}

/* A missing image file never shows a broken icon: hide it and let the container gradient show. */
document.addEventListener('error', (e) => {
  const t = e.target;
  if (t && t.tagName === 'IMG') { t.classList.add('img-fail'); t.setAttribute('aria-hidden', 'true'); }
}, true);

/* ---------------- boot ---------------- */
function boot() {
  const appEl = document.getElementById('app');
  appEl.addEventListener('click', handleClick);
  appEl.addEventListener('input', handleInput);
  appEl.addEventListener('keydown', handleKey);
  appEl.addEventListener('pointerdown', swipeDown);
  appEl.addEventListener('pointermove', swipeMove);
  appEl.addEventListener('pointerup', swipeUp);
  appEl.addEventListener('pointercancel', swipeUp);
  document.addEventListener('pointermove', tsMove);
  document.addEventListener('pointerup', tsUp);
  document.getElementById('sheet').addEventListener('pointerdown', tsDown);
  document.getElementById('sheet').addEventListener('click', handleClick);
  document.getElementById('sheet').addEventListener('input', handleInput);

  const params = new URLSearchParams(location.search);
  const forcedTheme = params.get('theme');
  let savedTheme = null;
  try { savedTheme = localStorage.getItem('mh-theme'); } catch (e) {}
  const systemLight = window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches;
  applyTheme(forcedTheme || savedTheme || (systemLight ? 'light' : 'dark'), !forcedTheme);

  const as = params.get('u');
  const hash = (location.hash || '').replace('#', '');
  if (as && DATA.people.some(p => p.id === as)) {
    state.user = as;
    state.chat = seedChat(P(as));
  }
  state.route = hash || (state.user ? (P(state.user).role === 'guest' ? '/course' : '/home') : '/signin');
  if (state.user && !canVisit(state.route)) state.route = P(state.user).role === 'guest' ? '/course' : '/home';
  if (location.hash !== '#' + state.route) { try { history.replaceState(null, '', '#' + state.route); } catch (e) {} }
  render();

  if (params.get('skel')) { state.loading = true; render(); }
  if (params.get('notif')) { state.notifOpen = true; renderOverlays(); }
  const share = params.get('share');
  if (share) {
    const [kind, sid] = share.split(':');
    openShare(kind, sid);
  }
  const scroll = Number(params.get('scroll') || 0);
  if (scroll) window.scrollTo(0, scroll);

  window.addEventListener('hashchange', () => {
    const h = (location.hash || '').replace('#', '');
    if (!h) return;
    if (canVisit(h)) { state.route = h; closeOverlays(); render(); window.scrollTo(0, 0); }
    else go(P(state.user).role === 'guest' ? '/course' : '/home');
  });
}

document.addEventListener('DOMContentLoaded', boot);
