/* Media Hub — screens */

const AVATARS = {
  maha:['#ff5a2e','#8e2408'], omar:['#e0592f','#7a2a12'], nour:['#3f7fd6','#1d3d70'],
  youssef:['#7c5cd6','#3b2a70'], salma:['#c14a86','#6b2249'], ali:['#2f8f7a','#154a3f'],
  jana:['#b98a2e','#5e4413'], ziad:['#4a6bd1','#22336b'], mariam:['#a1543f','#4f2418'],
  kareem:['#5c8a3f','#2c441c'], hamza:['#6b7280','#2f333a'], laila:['#8b6f9e','#43304f']
};

const DURATIONS = { t1:'00:42', t2:'01:28', t3:'00:18', t4:'00:12', t5:'00:08', t6:'00:22', t9:'00:14', t10:'00:06' };

function av(p, size) {
  const c = AVATARS[p.id] || ['#555', '#222'];
  return `<div class="av ${size || ''}" style="background:linear-gradient(145deg,${c[0]},${c[1]})">${p.initials}</div>`;
}

function statusPill(s) {
  const map = { todo:['todo','To do'], progress:['progress','In progress'], review:['review','In review'], done:['done','Done'] };
  const [cls, label] = map[s] || map.todo;
  return `<span class="pill ${cls}"><i class="d"></i>${label}</span>`;
}

function teamTag(key) {
  const t = DATA.teams[key];
  if (!t) return '';
  const short = { design:'Design', photo:'Photo', edit:'Editing' }[key];
  return `<span class="tag ${key}">${short}</span>`;
}

function progressOf(task) {
  if (task.type !== 'tree' || !task.subtasks) return null;
  const total = task.subtasks.length;
  const done = task.subtasks.filter(s => s.status === 'done').length;
  return { done, total, pct: total ? Math.round((done / total) * 100) : 0 };
}

function taskScope() {
  const u = currentUser();
  if (!u) return [];
  const c = caps(u);
  if (!c.tasks) return [];
  if (u.role === 'admin') return state.team === 'all' ? DATA.tasks : DATA.tasks.filter(t => t.team === state.team);
  return DATA.tasks.filter(t => t.team === u.team);
}

function corners() { return `<div class="vf"><i></i><i></i><i></i><i></i></div>`; }

/* ---------------- sign in ---------------- */
function signinView() {
  const demo = [
    ['maha','Admin · every team'],
    ['omar','Lead · Graphic Design'],
    ['salma','Member · Graphic Design'],
    ['hamza','Guest · course only']
  ];
  return `
  <div class="auth">
    <div class="auth-top">
      <div class="brand">
        <div class="logo">${icon('aperture')}</div>
        <div class="word">Media<em>Hub</em></div>
      </div>
      <button class="theme-sw" data-act="theme" data-id="toggle" aria-label="Switch theme">${icon(state.theme === 'dark' ? 'sun' : 'moon')}</button>
    </div>

    <div class="auth-head">
      <span class="kicker">School media team</span>
      <h1>Where the<br><em>media team</em><br>ships.</h1>
      <p>Tasks, footage and the shared asset library for the photo, design and editing crew.</p>
    </div>

    <button class="reel-tile" data-act="noop">
      <img src="assets/img/shoot-concert.jpg" alt="">
      <div class="rv"></div>
      <span class="ed-chip" style="position:absolute;top:12px;right:12px"><i></i>REC</span>
      <span class="rp"><span class="pl">${icon('play')}</span> Showreel · 1:12</span>
    </button>

    <div class="auth-card">
      ${demo.map(([id, hint]) => {
        const p = P(id);
        return `<button class="acct" data-act="signin" data-id="${id}">
          ${av(p)}
          <div class="grow"><div class="nm">${p.name}</div><div class="rl">${hint}</div></div>
          <div class="go">${icon('chevR')}</div>
        </button>`;
      }).join('')}
      <div style="display:flex;gap:8px;padding:6px 4px 2px">
        <button class="btn" style="flex:1" data-act="signin" data-id="omar">${icon('mail')} School email</button>
      </div>
    </div>

    <div class="auth-foot">Prototype build · mock data · nothing is sent anywhere.</div>
  </div>`;
}

/* ---------------- home ---------------- */
function teamName(u) { return (u && u.team && DATA.teams[u.team]) ? DATA.teams[u.team].name : 'No team'; }

function homeView() {
  const u = currentUser();
  if (u.role === 'admin') return adminView();
  if (u.role === 'guest') return courseView();

  const scope = taskScope();
  const mine = scope.filter(t => t.assignee === u.id || (t.subtasks || []).some(s => s.assignee === u.id));
  const base = u.role === 'lead' ? scope : (mine.length ? mine : scope);
  const open = base.filter(t => t.status !== 'done');
  const rank = t => String(t.deadline).startsWith('Overdue') ? 0 : t.status === 'review' ? 1 : t.status === 'progress' ? 2 : 3;
  const rows = open.slice().sort((a, b) => rank(a) - rank(b)).slice(0, 4);
  const overdue = scope.filter(t => String(t.deadline).startsWith('Overdue'));
  const today = scope.filter(t => t.deadline === 'Today');
  const doneWeek = scope.filter(t => t.status === 'done').length;
  const producing = scope.filter(t => t.type === 'tree' && t.status !== 'done')
    .concat(scope.filter(t => t.type === 'normal' && t.image && t.status !== 'done')).slice(0, 4);
  const hero = producing[0] || scope[0];
  const rest = producing.slice(1);
  const next = open.slice().sort((a, b) => rank(a) - rank(b))[0];
  const pr = hero ? progressOf(hero) : null;
  const pulse = DATA.activity.filter(a => P(a.who).team === u.team);
  const titleBits = hero ? hero.title.split('—')[0].trim().split(' ') : ['No', 'work'];
  const lastWord = titleBits.length > 1 ? titleBits.pop() : '';
  const heroTitle = titleBits.join(' ');

  return `
  <div class="screen" style="padding-top:2px">
    <div style="display:flex;align-items:flex-end;justify-content:space-between;gap:10px;margin:2px 0 16px">
      <div>
        <span class="kicker">Friday, 18 December</span>
        <h1 class="greet">Morning, <em>${u.name.split(' ')[0]}</em>.</h1>
      </div>
      <span class="tag ${u.team}" style="margin-bottom:5px">${teamName(u)}</span>
    </div>

    <div class="home-grid">
    <div class="home-main">

    ${hero ? `<button class="ed-hero" data-nav="/tasks/${hero.id}">
      ${hero.image ? `<img src="${hero.image}" alt="">` : ''}
      <div class="ed-veil"></div>
      <div class="ed-top">
        <span class="ed-chip"><i></i>${hero.status === 'progress' ? 'In production' : 'In review'}</span>
        <span class="ed-chip">${DURATIONS[hero.id] || '00:42'}</span>
      </div>
      <div class="ed-body">
        <div class="ed-tags">${teamTag(hero.team)}${hero.type === 'tree' ? '<span class="tag tree">Tree</span>' : ''}</div>
        <h1 class="ed-title">${heroTitle} ${lastWord ? `<em>${lastWord}</em>` : ''}</h1>
        <div class="ed-meta"><b>${P(hero.assignee).name.split(' ')[0]}</b><span>·</span><span>${hero.deadline}</span><span>·</span><span>${pr ? pr.done + '/' + pr.total + ' subtasks' : '1 file'}</span></div>
      </div>
    </button>

    <div class="overlap">
      <div class="oc-mid">
        <div class="oc-t">${pr ? pr.done + '/' + pr.total + ' subtasks done' : 'Production in progress'} <span>· ${hero.title.split('—')[0].trim()}</span></div>
        <div class="bar"><i style="width:${pr ? pr.pct : 40}%"></i></div>
      </div>
      <button class="oc-btn" data-nav="/tasks">Open ${icon('chevR')}</button>
    </div>` : ''}

    <div class="mosaic">
      <button class="m m-a" data-nav="/tasks">
        <span class="ic">${icon('tasks')}</span>
        <span class="n">${open.length}</span>
        <span class="k">${u.role === 'lead' ? 'Team open' : 'My tasks'}</span>
        <span class="m-list">${rows.slice(0, 3).map(t => `<span><i></i>${t.title.split('—')[0].trim()}</span>`).join('')}</span>
      </button>
      <button class="m m-b" data-nav="/tasks">
        <span class="ic">${icon('clock')}</span>
        <span class="n">${overdue.length}</span>
        <span class="k">Overdue</span>
        ${overdue.length ? `<span class="m-sub">${overdue[0].title.split('—')[0].trim()}</span>` : ''}
      </button>
      <button class="m m-c" data-nav="/tasks">
        <span class="n">${doneWeek}</span>
        <span class="k">Done</span>
      </button>
      <button class="m m-d" data-nav="/tasks">
        <span class="n">${today.length}</span>
        <span class="k">Today</span>
      </button>
      <button class="m m-e" data-nav="${next ? '/tasks/' + next.id : '/tasks'}">
        <span class="k">Next deadline</span>
        <span class="v">${next ? next.title.split('—')[0].trim() + ' · ' + next.deadline : 'Nothing scheduled'}</span>
      </button>
    </div>

    <div class="sec">
      <span class="sec-num">01</span>
      <span class="sec-lbl">In production</span>
      <span class="sec-line"></span>
      <a class="sec-link" data-nav="/tasks">All ${icon('chevR')}</a>
    </div>
    <div class="scroller">${rest.map(t => shootCard(t)).join('')}</div>

    <div class="sec">
      <span class="sec-num">02</span>
      <span class="sec-lbl">${u.role === 'lead' ? 'My team' : 'My tasks'}</span>
      <span class="sec-line"></span>
      <a class="sec-link" data-nav="/tasks">${open.length} open ${icon('chevR')}</a>
    </div>
    ${rows.map(t => taskRow(t)).join('')}

    <div class="reel">
      <div class="sec">
        <span class="sec-num">03</span>
        <span class="sec-lbl">Latest from the crew</span>
        <span class="sec-line"></span>
        <a class="sec-link" data-nav="/library">Library ${icon('chevR')}</a>
      </div>
      <div class="strip"><div class="frames">
        ${[['shoot-track','Sports day'],['shoot-concert','Winter concert'],['shoot-basketball','Semifinal'],['shoot-portrait','Portraits'],['shoot-bookfair','Book fair']]
          .map(([f, l]) => `<i style="background-image:url('assets/img/${f}.jpg')"><span>${l}</span></i>`).join('')}
      </div></div>
    </div>

    <div class="only-mob">
      <div class="sec"><span class="sec-num">04</span><span class="sec-lbl">Team pulse</span><span class="sec-line"></span></div>
      <div class="card pad">
        ${pulse.slice(0, 3).map(a => {
          const p = P(a.who);
          return `<div class="comment" style="padding:9px 0">${av(p, 'sm')}
            <div><div class="who">${p.name.split(' ')[0]} <span class="when">${a.when}</span></div>
            <div class="txt">${a.text}</div></div></div>`;
        }).join('')}
      </div>
      <button class="btn block" style="margin-top:12px" data-nav="/assistant">${icon('sparkle')} Ask the assistant</button>
    </div>
    </div>

    <aside class="home-rail">
      <div class="rail-card">
        <h4>Next deadlines</h4>
        ${rows.map(t => `<button class="rail-item" data-nav="/tasks/${t.id}" style="width:100%;text-align:left">
          <span class="ri-t">${t.title.split('—')[0].trim()}</span>
          <span class="ri-d ${String(t.deadline).startsWith('Overdue') ? 'overdue' : ''}">${t.deadline}</span>
        </button>`).join('')}
      </div>
      <div class="rail-card">
        <h4>Crew activity</h4>
        ${DATA.activity.slice(0, 4).map(a => `<div class="rail-item">
          ${av(P(a.who), 'sm')}
          <div style="min-width:0"><div class="ri-t">${P(a.who).name.split(' ')[0]}</div><div class="ri-m">${a.text}</div></div>
          <span class="ri-d">${a.when}</span>
        </div>`).join('')}
      </div>
      <button class="btn block" data-nav="/assistant">${icon('sparkle')} Ask the assistant</button>
    </aside>
    </div>
  </div>`;
}

/* ---------------- tasks ---------------- */
function shootCard(t) {
  const pr = progressOf(t);
  return `<button class="shoot" data-nav="/tasks/${t.id}">
    <div class="ph">
      <span class="badge ${t.status === 'progress' ? 'live' : ''}">${t.status === 'progress' ? 'In progress' : t.status === 'review' ? 'In review' : 'Queued'}</span>
      ${t.image ? `<img src="${t.image}" alt="">` : ''}
      <span class="mchip dur">${DURATIONS[t.id] || '00:24'}</span>
      ${t.type === 'tree' ? `<div class="play sm">${icon('play')}</div>` : ''}
    </div>
    <div class="body">
      <div class="t">${t.title}</div>
      <div class="m"><span>${pr ? pr.done + '/' + pr.total + ' subtasks' : 'Normal task'}</span><span>${t.deadline}</span></div>
      ${pr ? `<div class="bar"><i style="width:${pr.pct}%"></i></div>` : ''}
    </div>
  </button>`;
}

function taskRow(t) {
  const pr = progressOf(t);
  const late = String(t.deadline).startsWith('Overdue');
  return `<button class="task-row" data-nav="/tasks/${t.id}">
    <div class="check ${t.status === 'done' ? 'on' : ''}" data-act="complete" data-id="${t.id}">${icon('check')}</div>
    <div class="grow">
      <div class="t">${t.title}</div>
      <div class="m">${teamTag(t.team)}<span class="sep"></span><span>${pr ? pr.done + ' of ' + pr.total + ' subtasks' : 'Normal'}</span></div>
    </div>
    <div class="due ${late ? 'late' : ''}">${t.deadline}</div>
  </button>`;
}

function poolCard(t) {
  const pr = progressOf(t);
  const late = String(t.deadline).startsWith('Overdue');
  return `<div class="pool-card team-${t.team}" data-pool="${t.id}">
    <button class="pool-body" data-nav="/tasks/${t.id}">
      ${t.image ? `<img class="pool-thumb" src="${t.image}" alt="">` : `<div class="icn">${icon('file')}</div>`}
      <div style="flex:1;min-width:0">
        <div class="pool-tags">${teamTag(t.team)}${t.type === 'tree' ? '<span class="tag tree">Tree</span>' : ''}${late ? '<span class="pill overdue-pill">Overdue</span>' : ''}</div>
        <div class="ttl">${t.title}</div>
        <div class="pool-meta">${t.deadline}${pr ? ` · ${pr.total ? pr.done + '/' + pr.total + ' subtasks' : 'no subtasks yet'}` : ''}</div>
      </div>
    </button>
    <button class="claim-btn" data-act="claim" data-id="${t.id}">${icon('plus')} Claim</button>
  </div>`;
}

function tasksView() {
  const u = currentUser();
  const c = caps(u);
  const all = taskScope();
  let list = all;
  if (state.filter === 'normal') list = all.filter(t => t.type === 'normal');
  if (state.filter === 'tree') list = all.filter(t => t.type === 'tree');
  if (state.filter === 'mine') list = all.filter(t => t.assignee === u.id || (t.subtasks || []).some(s => s.assignee === u.id));
  const counts = {
    all: all.length,
    normal: all.filter(t => t.type === 'normal').length,
    tree: all.filter(t => t.type === 'tree').length,
    mine: all.filter(t => t.assignee === u.id || (t.subtasks || []).some(s => s.assignee === u.id)).length
  };
  const overdue = all.filter(t => String(t.deadline).startsWith('Overdue')).length;
  const today = all.filter(t => t.deadline === 'Today').length;
  const pool = list.filter(t => !t.assignee && t.status !== 'done');
  const owned = list.filter(t => t.assignee);
  const lanes = [['progress','In progress'],['review','In review'],['todo','To do'],['done','Done']]
    .map(([k, label]) => [k, label, owned.filter(t => t.status === k)])
    .filter(([, , items]) => items.length);

  return `
  <header style="padding:10px 0 4px">
    <span class="kicker">${u.role === 'admin' ? 'All teams' : teamName(u)}</span>
    <h1 class="ed-display" style="margin-top:8px">Tasks<em style="color:var(--accent)">.</em></h1>
    <p class="ed-sub">${all.length} tasks · ${overdue} overdue · ${today} due today</p>
  </header>

  <div class="segment" style="margin-top:16px">
    ${['all','normal','tree','mine'].map(f => `<button class="${state.filter === f ? 'on' : ''}" data-act="filter" data-id="${f}">${f === 'all' ? 'All' : f === 'normal' ? 'Normal' : f === 'tree' ? 'Tree' : 'Mine'} <span style="opacity:.5">${counts[f]}</span></button>`).join('')}
  </div>

  ${u.role === 'admin' ? `<div class="chips">
    ${['all','design','photo','edit'].map(k => `<button class="chip ${state.team === k ? 'on' : ''}" data-act="teamfilter" data-id="${k}">${k === 'all' ? 'All teams' : DATA.teams[k].name}<span class="n">${k === 'all' ? DATA.tasks.length : DATA.tasks.filter(t => t.team === k).length}</span></button>`).join('')}
  </div>` : `<div class="role-note">${icon('eye')} ${teamName(u)} tasks only${c.createTask ? ' · you can create and assign inside this team' : ''}</div>`}

  ${c.createTask ? `<button class="btn primary block" style="margin-top:14px" data-act="new">${icon('plus')} New task</button>` : ''}

  ${list.length ? `<div class="swipe-teach" style="margin-top:12px">${icon('swipe')}<span class="tx">Swipe a card to change its status</span><span class="arw">${icon('arrowRight')}</span></div>` : ''}

  ${pool.length ? `<div class="lane pool-lane">
    <div class="lane-head"><span class="dot pool"></span><span class="t">Open · claim one</span><span class="n">${pool.length}</span></div>
    <p class="pool-hint">Nobody owns these yet. Claim one and it lands in your own work.</p>
    ${pool.map(poolCard).join('')}
  </div>` : ''}

  ${lanes.map(([k, label, items]) => `
    <div class="lane">
      <div class="lane-head"><span class="dot ${k}"></span><span class="t">${label}</span><span class="n">${items.length}</span></div>
      ${items.map(t => `<div class="swipe-wrap">
        <div class="swipe-hint left" hidden>${icon('arrowLeft')} Move back</div>
        <div class="swipe-hint right" hidden>Move forward ${icon('arrowRight')}</div>
        ${taskCard(t)}
      </div>`).join('')}
    </div>`).join('')}

  ${list.length ? '' : emptyState('tasks', 'No tasks here', 'Nothing matches this filter right now. Try all tasks or another team.', 'Show all tasks', 'filter', 'all')}`;
}

function taskCard(t) {
  const pr = progressOf(t);
  const who = P(t.assignee);
  const late = String(t.deadline).startsWith('Overdue');
  return `<button class="task-card team-${t.team}" data-task="${t.id}" data-nav="/tasks/${t.id}">
    <div class="top">
      ${t.image
        ? `<div style="position:relative;flex:0 0 56px">
             <img class="thumb" src="${t.image}" alt="" style="flex:none">
             ${t.type === 'tree' ? `<div class="play sm" style="width:22px;height:22px">${icon('play')}</div>` : ''}
           </div>`
        : `<div class="icn">${icon('file')}</div>`}
      <div style="flex:1;min-width:0">
        <div style="display:flex;align-items:center;gap:6px;flex-wrap:wrap">
          ${teamTag(t.team)}
          ${t.type === 'tree' ? `<span class="tag tree">Tree</span>` : ''}
          ${late ? `<span class="pill" style="color:#ff7a5c;background:rgba(255,90,46,.1);border-color:rgba(255,90,46,.25)">Overdue</span>` : ''}
        </div>
        <div class="ttl">${t.title}</div>
        <div class="meta">${t.assignee ? av(who, 'xs') : ''} <span>${t.assignee ? who.name.split(' ')[0] : 'Unowned'}</span><span style="width:2px;height:2px;border-radius:50%;background:var(--dim);display:inline-block"></span><span>${t.deadline}</span></div>
      </div>
    </div>
    <div class="foot">
      ${pr ? `<div class="prog"><div class="bar"><i style="width:${pr.pct}%"></i></div><span class="n">${pr.done}/${pr.total}</span></div>`
           : `<div class="prog"><span class="n" style="color:var(--dim)">${t.attachments.length ? t.attachments.length + (t.attachments.length === 1 ? ' file' : ' files') : 'No files'} · ${t.comments.length ? t.comments.length + (t.comments.length === 1 ? ' comment' : ' comments') : 'no comments'}</span></div>`}
      ${statusPill(t.status)}
      <span class="swipe-cue">${icon('chevR')}</span>
    </div>
  </button>`;
}

/* ---------------- task detail ---------------- */
function taskView(id, inSheet) {
  const t = DATA.tasks.find(x => x.id === id);
  const u = currentUser();
  if (!t || !taskScope().some(x => x.id === id)) {
    return `<div class="screen"><p class="sub">This task is not in your workspace.</p></div>`;
  }
  const pr = progressOf(t);
  const who = P(t.assignee);
  const team = DATA.teams[t.team];
  const c = caps(u);

  return `
  <div class="screen flush" style="padding-top:0">
    <div class="detail-hero">
      ${t.image ? `<img src="${t.image}" alt="">` : ''}
      <div class="ed-veil"></div>
      ${corners()}
      <span class="mchip res" style="top:10px;right:10px;bottom:auto;left:auto">${DURATIONS[t.id] || '00:30'}</span>
      ${inSheet ? '' : `<button class="back" data-nav="/tasks">${icon('arrowLeft')}</button>`}
    </div>

    <div class="detail-titlecard">
      <div style="display:flex;gap:6px;align-items:center">
        ${teamTag(t.team)}${t.type === 'tree' ? '<span class="tag tree">Tree task</span>' : '<span class="tag">Normal task</span>'}
      </div>
      <h1>${t.title}</h1>
      <div class="dmeta">
        ${statusPill(t.status)}
        <span style="display:flex;align-items:center;gap:4px">${icon('clock')} ${t.deadline}</span>
        <span style="color:${t.priority === 'high' ? 'var(--accent)' : 'var(--muted)'};font-weight:600">${t.priority === 'high' ? 'High priority' : 'Normal'}</span>
      </div>
    </div>

    <div class="detail-body">

      <p class="sub" style="margin-top:12px">${t.desc}</p>

      <div class="kv">
        <div class="cell"><div class="k">Owner</div><div class="v">${t.assignee ? `${av(who, 'sm')} ${who.name.split(' ')[0]}` : '<span style="color:var(--muted)">Unowned</span>'}</div></div>
        <div class="cell"><div class="k">Team</div><div class="v">${team.name}</div></div>
        <div class="cell"><div class="k">Priority</div><div class="v" style="color:${t.priority === 'high' ? '#ff8a63' : 'var(--text)'}">${t.priority === 'high' ? 'High' : 'Normal'}</div></div>
        <div class="cell"><div class="k">Due</div><div class="v">${t.deadline}</div></div>
      </div>

      <div style="display:flex;gap:8px;margin-top:12px">
        ${t.status === 'done'
          ? `<button class="btn primary" data-act="share" data-kind="task" data-id="${t.id}">${icon('share')} Share</button>`
          : `<button class="btn" data-act="noop">${icon('upload')} Deliver files</button>`}
        ${!t.assignee
          ? `<button class="btn primary" data-act="claim" data-id="${t.id}">${icon('plus')} Claim this task</button>`
          : (t.assignee === currentUser().id || currentUser().role === 'admin')
            ? `<button class="btn" data-act="release" data-id="${t.id}">${icon('arrowLeft')} Release to pool</button>`
            : ''}
      </div>

      ${pr ? `
      <div class="section-head" style="margin-top:20px">
        <div class="lbl">Subtasks</div>
        <span class="link">${pr.done} of ${pr.total} done</span>
      </div>
      <div class="timeline">
        <div class="track">
          ${t.subtasks.map(s => `<div class="seg ${s.status}" title="${s.title}"></div>`).join('')}
        </div>
        <div class="ruler"><span>DAY 1 · 08:00</span><span>DELIVERY · MON 21</span></div>
        <div class="legend">
          <span><i class="lg1"></i>Done</span>
          <span><i class="lg2"></i>In progress</span>
          <span><i class="lg3"></i>In review</span>
          <span><i class="lg4"></i>To do</span>
        </div>
      </div>
      <div class="subtasks" style="margin-top:12px">
        ${t.subtasks.map(s => {
          const sp = P(s.assignee);
          return `<div class="subtask ${s.status === 'done' ? 'done' : ''}">
            <div class="check ${s.status === 'done' ? 'on' : ''}" data-act="sub" data-task="${t.id}" data-id="${s.id}">${icon('check')}</div>
            <div class="st">
              <div class="t">${s.title}</div>
              <div class="m">${sp.name.split(' ')[0]} · ${s.status === 'done' ? 'done' : s.status === 'progress' ? 'in progress' : s.status === 'review' ? 'in review' : 'to do'}</div>
            </div>
            ${statusPill(s.status)}
          </div>`;
        }).join('')}
      </div>` : `
      <div class="section-head" style="margin-top:20px"><div class="lbl">Checklist</div><span class="link">1 of 2</span></div>
      <div class="subtasks">
        <div class="subtask done"><div class="check on">${icon('check')}</div><div class="st"><div class="t">Export final files</div><div class="m">${who.name.split(' ')[0]} · done</div></div>${statusPill('done')}</div>
        <div class="subtask"><div class="check">${icon('check')}</div><div class="st"><div class="t">Post to the school account</div><div class="m">${who.name.split(' ')[0]} · to do</div></div>${statusPill('todo')}</div>
      </div>`}

      <div class="section-head">
        <div class="lbl">Attachments</div>
        <span class="link">${t.attachments.length} files</span>
      </div>
      <div class="attachments">
        ${t.attachments.map(a => a.type === 'img'
          ? `<div class="att" style="position:relative"><img src="${a.src}" alt=""><div class="nm">${a.name}</div></div>`
          : `<div class="att file">${icon('file')}<div class="nm">${a.name}</div></div>`).join('')}
      </div>

      <div class="section-head">
        <div class="lbl">Comments</div>
        <span class="link">${t.comments.length}</span>
      </div>
      <div class="card pad" style="padding:4px 14px">
        ${t.comments.length ? t.comments.map(c2 => {
          const p = P(c2.who);
          return `<div class="comment">${av(p, 'sm')}<div><div class="who">${p.name.split(' ')[0]} <span class="when">${c2.when}</span></div><div class="txt">${c2.text}</div></div></div>`;
        }).join('') : `<div class="comment" style="border:0"><div class="txt" style="color:var(--dim)">No comments yet.</div></div>`}
      </div>
      <div class="comment-input">
        <input placeholder="Write a comment…" data-act="noop">
        <button class="send-btn" data-act="comment" data-id="${t.id}">${icon('send')}</button>
      </div>
    </div>
  </div>`;
}

/* ---------------- library ---------------- */
function fileRow(f) {
  const p = P(f.by);
  return `<div class="file-row">
    <div class="fr-thumb"><img src="${f.img}" alt=""><span class="fr-ty">${f.kind}</span></div>
    <div class="fr-main">
      <div class="fr-nm">${f.name}</div>
      <div class="fr-meta">${f.kind} · ${f.size} · ${p.name.split(' ')[0]} · ${f.when}</div>
    </div>
    <button class="fr-act" data-act="downloadasset" data-id="${f.id}" aria-label="Download">${icon('download')}</button>
    <button class="fr-act" data-act="share" data-kind="asset" data-id="${f.id}" aria-label="Share">${icon('share')}</button>
  </div>`;
}

function libraryView() {
  const u = currentUser();
  const c = caps(u);
  const tab = state.libTab || 'drive';
  const cats = ['All','Brand','Intros','Templates','Colour','Docs'];
  let items = DATA.library;
  if (state.cat !== 'All') items = items.filter(a => a.cat === state.cat);
  if (state.query) items = items.filter(a => (a.name + ' ' + a.cat).toLowerCase().includes(state.query.toLowerCase()));

  const assets = `
    <div class="search">
      ${icon('search')}
      <input id="libSearch" placeholder="Search logos, intros, templates…" value="${state.query}" data-act="search">
    </div>
    <div class="chips wrap">
      ${cats.map(c2 => `<button class="chip ${state.cat === c2 ? 'on' : ''}" data-act="cat" data-id="${c2}">${c2}</button>`).join('')}
    </div>
    ${items.length ? '' : emptyState('library', 'No assets match', 'Nothing in the library matches that search. Try another word or clear the filters.', 'Clear filters', 'clearsearch', '')}
    <div class="assets">
      ${items.map(a => `
        <div class="asset">
          <div class="ph" data-act="asset" data-id="${a.id}">
            <img src="${a.img}" alt="">
            <span class="ty ${a.type}">${a.type === 'vid' ? 'Video' : a.type === 'img' ? 'Image' : 'File'}</span>
            ${a.type === 'vid' ? `<div class="play sm">${icon('play')}</div><span class="mchip dur">00:05</span>` : ''}
            ${a.type === 'img' ? `<span class="mchip res" style="top:auto;bottom:8px;left:8px">4K</span>` : ''}
          </div>
          <div class="b">
            <div class="nm">${a.name}</div>
            <div class="mt">${a.kind} · ${a.size}</div>
            <div class="asset-acts">
              <button class="asset-act" data-act="downloadasset" data-id="${a.id}">${icon('download')} Download</button>
              <button class="asset-act" data-act="share" data-kind="asset" data-id="${a.id}">${icon('share')} Share</button>
            </div>
          </div>
        </div>`).join('')}
    </div>
    ${c.manageLibrary ? `<div class="role-note">${icon('shield')} Admin: you can replace or retire assets here.</div>` : `<div class="role-note">${icon('download')} View and download — assets are managed by the admin.</div>`}`;

  const drive = `
    ${c.createTask || c.manageLibrary ? `<button class="btn primary block" style="margin-top:4px" data-act="upload">${icon('upload')} Upload to Team Drive</button>` : ''}
    <div class="sec"><span class="sec-num">01</span><span class="sec-lbl">All files</span><span class="sec-line"></span><span class="sec-link">${DATA.drive.length} files</span></div>
    ${DATA.drive.length
      ? DATA.drive.map(fileRow).join('')
      : emptyState('library', 'Team Drive is empty', 'Files the team uploads land here. Upload the first one to get started.', 'Upload a file', 'upload', '')}
    <div class="sec"><span class="sec-num">02</span><span class="sec-lbl">Brand material</span><span class="sec-line"></span><a class="sec-link" data-act="libtab" data-id="assets">Open assets ${icon('chevR')}</a></div>
    <div class="row-list">${DATA.library.slice(0, 3).map(a => `
      <button class="row" data-act="libtab" data-id="assets">
        <div class="row-th"><img src="${a.img}" alt=""></div>
        <div class="grow"><div class="nm">${a.name}</div><div class="mt">${a.kind} · ${a.size} · ${a.updated}</div></div>
        ${icon('chevR')}
      </button>`).join('')}</div>`;

  return `
  <header style="padding:10px 0 4px">
    <span class="kicker">${tab === 'drive' ? 'Everything the team has' : 'Reusable brand material'}</span>
    <h1 class="ed-display" style="margin-top:8px">Library<em style="color:var(--accent)">.</em></h1>
    <p class="ed-sub">${tab === 'drive' ? DATA.drive.length + ' files · ' + DATA.library.length + ' brand assets' : DATA.library.length + ' assets everyone can pull from'}</p>
  </header>

  <div class="segment" style="margin-top:16px">
    <button class="${tab === 'drive' ? 'on' : ''}" data-act="libtab" data-id="drive">${icon('folder')} Team Drive</button>
    <button class="${tab === 'assets' ? 'on' : ''}" data-act="libtab" data-id="assets">${icon('layers')} Assets</button>
  </div>

  ${tab === 'drive' ? drive : assets}`;
}


function emptyState(ic, title, desc, actionLabel, action, id) {
  return `<div class="empty">
    <div class="ic">${icon(ic)}</div>
    <div class="t">${title}</div>
    <div class="d">${desc}</div>
    ${actionLabel ? `<button class="btn sm" data-act="${action}" data-id="${id}">${actionLabel}</button>` : ''}
  </div>`;
}

/* ---------------- profile ---------------- */
function profileView() {
  const u = currentUser();
  const mine = DATA.tasks.filter(t => t.assignee === u.id);
  const open = mine.filter(t => t.status !== 'done').length;
  const done = mine.filter(t => t.status === 'done').length;
  const guest = u.role === 'guest';
  return `
  <div class="screen">
    <div class="page-head" style="padding-bottom:0">
      <div><div class="eyebrow">Account</div><h1 class="display">Profile</h1></div>
      <button class="icon-btn" data-nav="${guest ? '/course' : '/home'}">${icon('x')}</button>
    </div>

    <div class="profile-hero">
      ${av(u, 'lg')}
      <h2>${u.name}</h2>
      <div class="r">${u.title}</div>
      <div style="display:flex;gap:6px;margin-top:10px">
        <span class="pill accent">${u.role === 'admin' ? 'Admin' : u.role === 'lead' ? 'Team lead' : u.role === 'guest' ? 'Guest' : 'Member'}</span>
        ${guest ? '' : `<span class="tag ${u.team}">${teamName(u)}</span>`}
      </div>
    </div>

    <div class="pstat">
      ${guest
        ? `<div class="c"><div class="n">3/6</div><div class="k">Modules</div></div>
           <div class="c"><div class="n" style="color:#ffcf7a">Review</div><div class="k">Application</div></div>
           <div class="c"><div class="n">Design</div><div class="k">Applied to</div></div>`
        : `<div class="c"><div class="n">${open}</div><div class="k">Open</div></div>
           <div class="c"><div class="n" style="color:var(--ok)">${done}</div><div class="k">Done</div></div>
           <div class="c"><div class="n">${DATA.people.filter(x => x.team === u.team).length}</div><div class="k">Team</div></div>`}
    </div>

    <div class="section-head"><div class="lbl">Appearance</div></div>
    <div class="card pad" style="display:flex;align-items:center;gap:12px">
      <div style="flex:1"><div style="font-size:13px;font-weight:600">Theme</div>
      <div style="font-size:11px;color:var(--dim);margin-top:3px">Follows your device until you pick one.</div></div>
      <div class="segment" style="margin:0">
        <button class="${state.theme === 'dark' ? 'on' : ''}" data-act="theme" data-id="dark">${icon('moon')} Dark</button>
        <button class="${state.theme === 'light' ? 'on' : ''}" data-act="theme" data-id="light">${icon('sun')} Light</button>
      </div>
    </div>

    <div class="section-head"><div class="lbl">Details</div></div>
    <div class="card pad">
      <div class="prow"><span class="k">School email</span><span class="v">${u.id}@school.edu</span></div>
      <div class="prow"><span class="k">${guest ? 'Course' : 'Team'}</span><span class="v">${guest ? 'Media Team Foundations' : teamName(u)}</span></div>
      <div class="prow"><span class="k">Joined</span><span class="v">${guest ? 'This term' : 'September 2026'}</span></div>
      <div class="prow"><span class="k">Notifications</span><span class="v" style="color:var(--ok)">On</span></div>
    </div>

    <div class="section-head"><div class="lbl">Session</div></div>
    <button class="btn block" data-act="signout" style="height:48px;background:linear-gradient(150deg,#ff6a2e,#f4304f);border:0;color:#fff;font-weight:650;box-shadow:0 12px 28px rgba(244,84,31,.28)">
      ${icon('arrowLeft')} Sign out
    </button>
    <button class="btn ghost block" data-act="signout" style="margin-top:9px">Switch account</button>
    <div class="fine" style="text-align:center;margin-top:12px">Prototype · no real accounts, no stored data.</div>
  </div>`;
}

/* ---------------- team ---------------- */
function teamView() {
  const u = currentUser();
  const c = caps(u);
  const order = c.team === 'all' ? ['design','photo','edit'] : [u.team];
  const total = DATA.people.filter(p => p.role !== 'guest').length;

  return `
  <div class="page-head">
    <div>
      <div class="eyebrow">${u.role === 'admin' ? 'Program' : 'My team'}</div>
      <h1 class="display">The team</h1>
      <div class="sub">${c.team === 'all' ? total + ' people · 3 teams · one crew' : 'Your team · ' + DATA.people.filter(p => p.team === u.team).length + ' people'}</div>
    </div>
  </div>

  ${(() => {
    const pool = DATA.tasks.filter(t => !t.assignee && t.status !== 'done' && (c.team === 'all' || t.team === u.team));
    return `<div class="pool-summary">
      <div class="ps-n">${pool.length}</div>
      <div class="ps-main"><div class="ps-t">Open in the pool</div>
        <div class="ps-s">Unowned work anyone on the crew can claim.</div></div>
      <button class="btn sm" data-nav="/tasks">View</button>
    </div>`;
  })()}

  ${order.map(k => {
    const team = DATA.teams[k];
    const lead = P(team.lead);
    const members = DATA.people.filter(p => p.team === k && p.id !== lead.id);
    const mine = k === u.team;
    return `<div class="team-block" style="${mine && u.role !== 'admin' ? 'border-color:rgba(255,90,46,.28)' : ''}">
      <div class="team-head">
        ${av(lead, 'lg')}
        <div style="flex:1"><div class="nm">${lead.name}</div><div class="rl">${lead.title}</div></div>
        <div style="text-align:right">
          <span class="pill accent">Lead</span>
          <div class="n" style="margin-top:6px">${members.length + 1} people</div>
        </div>
      </div>
      ${members.map(m => {
        const open = DATA.tasks.filter(t => (t.assignee === m.id || (t.subtasks || []).some(s => s.assignee === m.id)) && t.status !== 'done').length;
        return `<button class="member" data-act="noop">
          ${av(m)}
          <div class="grow"><div class="nm">${m.name}</div><div class="rl">${m.title}</div></div>
          <div style="text-align:right"><div class="st"><i></i>${open} open</div></div>
        </button>`;
      }).join('')}
    </div>`;
  }).join('')}

  ${u.role === 'admin' ? `
    <div class="section-head"><div class="lbl">Guests in the course</div><span class="link">3 of 6 modules</span></div>
    <div class="card pad" style="padding:4px 14px">
      ${['hamza','laila'].map(id => {
        const p = P(id);
        return `<div class="comment" style="align-items:center">${av(p, 'sm')}
          <div style="flex:1"><div class="who">${p.name}</div><div class="txt" style="font-size:10.5px;color:var(--dim)">${p.title} · applied</div></div>
          <span class="pill review"><i class="d"></i>Pending</span></div>`;
      }).join('')}
    </div>` : `<div class="role-note">${icon('lock')} You see your own team's roster. Other teams stay with their leads.</div>`}`;
}

/* ---------------- assistant ---------------- */
function assistantView() {
  const u = currentUser();
  const ctx = u.role === 'admin' ? 'All teams' : u.role === 'guest' ? 'Course & application' : teamName(u);
  const scopeWord = u.role === 'guest' ? 'course' : u.role === 'admin' ? 'program' : 'team';
  const hasUserMsg = state.chat.some(m => m.role === 'user');
  return `
  <div class="chat-screen">
    <div class="chat-head">
      <div class="page-head">
        <div>
          <div class="eyebrow">Assistant</div>
          <h1 class="display">Ask Media Hub</h1>
        </div>
        <span class="pill accent">${ctx}</span>
      </div>
    </div>

    <div class="chat" id="chatLog">
      ${hasUserMsg ? '' : `<div class="chat-intro">
        <div class="ci-av">${icon('sparkle')}</div>
        <div class="ci-tx">
          <div class="ci-t">Ask about your ${scopeWord}'s work</div>
          <div class="ci-s">Deadlines, owners, captions, the course. Pick a question below or type your own.</div>
        </div>
      </div>`}
      ${state.chat.map(m => m.role === 'user'
        ? `<div class="msg user"><div class="bub">${m.html}</div></div>`
        : `<div class="msg ai"><div class="ai-av">${icon('sparkle')}</div><div class="bub">${m.html}</div></div>`).join('')}
    </div>

    <div class="chat-dock">
      <div class="suggests">
        ${suggestions(u).map(s => `<button class="suggest" data-act="ask" data-id="${encodeURIComponent(s)}">${s}</button>`).join('')}
      </div>
      <div class="composer">
        <div class="in">
          <input id="chatInput" placeholder="${u.role === 'guest' ? 'Ask about the course…' : 'Ask about tasks, captions, the course…'}">
          <button class="send" data-act="chatsend">${icon('send')}</button>
        </div>
        <div class="hint">Mock assistant · answers are scripted from your ${scopeWord} data</div>
      </div>
    </div>
  </div>`;
}

function suggestions(u) {
  if (u.role === 'guest') return ['What do I need to apply?', 'What does the design team do?', 'Summarise module 4'];
  if (u.role === 'admin') return ['What is overdue?', 'Draft a note to the leads', 'Who has nothing late?'];
  return ['What’s left on Sports Day?', 'Write a caption for the semifinal post', 'Who’s on photo this week?'];
}

/* ---------------- admin ---------------- */
function adminView() {
  const all = DATA.tasks;
  const active = all.filter(t => t.status !== 'done').length;
  const overdue = all.filter(t => String(t.deadline).startsWith('Overdue')).length;
  const done = all.filter(t => t.status === 'done').length;

  return `
  <div class="page-head">
    <div>
      <div class="eyebrow">Media program · Miss Maha</div>
      <h1 class="display">Overview</h1>
    </div>
    <span class="pill" style="color:var(--muted);background:rgba(255,255,255,.05)">Term 1 · 2026</span>
  </div>

  <div class="admin-stats">
    <div class="ast"><div class="n">${active}</div><div class="k">Active tasks</div><div class="dl up">${icon('arrowUp')} 4 added this week</div></div>
    <div class="ast"><div class="n" style="color:#ff7a5c">${overdue}</div><div class="k">Overdue</div><div class="dl dn">${icon('arrowDown')} 1 more than last week</div></div>
    <div class="ast"><div class="n" style="color:var(--ok)">${done}</div><div class="k">Done this week</div><div class="dl up">${icon('check')} on track</div></div>
    <div class="ast"><div class="n">${state.requests.length}</div><div class="k">Join requests</div><div class="dl">${icon('clock')} 1 waiting 5d</div></div>
  </div>

  <div class="section-head">
    <div class="lbl">Progress by team</div>
    <a class="link" data-nav="/team">Team ${icon('chevR')}</a>
  </div>
  <div class="card" style="padding:2px 0">
    ${['design','photo','edit'].map(k => {
      const ts = all.filter(t => t.team === k);
      const totalSubs = ts.reduce((n, t) => n + (t.subtasks ? t.subtasks.length : 1), 0);
      const doneSubs = ts.reduce((n, t) => n + (t.subtasks ? t.subtasks.filter(s => s.status === 'done').length : (t.status === 'done' ? 1 : 0)), 0);
      const pct = Math.round(doneSubs / totalSubs * 100);
      const lead = P(DATA.teams[k].lead);
      return `<div class="team-stat">
        <div class="r1">${av(lead, 'sm')}<span class="nm">${DATA.teams[k].name}</span><span class="n">${pct}%</span></div>
        <div class="bar ${pct > 70 ? 'ok' : ''}"><i style="width:${pct}%"></i></div>
        <div class="r2"><span>${doneSubs} of ${totalSubs} steps done</span><span>${ts.filter(t => String(t.deadline).startsWith('Overdue')).length} overdue</span></div>
      </div>`;
    }).join('')}
  </div>

  <div class="section-head"><div class="lbl">Who finished what</div><span class="link">This week</span></div>
  <div class="card pad" style="padding:4px 14px">
    ${['omar','nour','youssef','salma','jana','kareem'].map(id => {
      const p = P(id);
      const mine = all.filter(t => t.assignee === id);
      const doneCount = mine.filter(t => t.status === 'done').length + (p.role === 'lead' ? 2 : 0);
      const late = mine.filter(t => String(t.deadline).startsWith('Overdue')).length;
      const filled = Math.min(7, doneCount + 2);
      return `<div class="done-row">
        ${av(p, 'sm')}
        <div class="grow"><div class="nm">${p.name.split(' ')[0]} ${p.name.split(' ')[1] ? p.name.split(' ')[1][0] + '.' : ''}</div>
        <div class="m">${DATA.teams[p.team].name} · ${late ? late + ' overdue' : 'nothing late'}</div></div>
        <div class="dots">${Array.from({ length: 7 }, (_, i) => `<i class="${i < filled ? 'f' : ''}"></i>`).join('')}</div>
      </div>`;
    }).join('')}
  </div>

  <button class="card pad" style="margin-top:14px;width:100%;display:flex;align-items:center;gap:12px;text-align:left" data-nav="/requests">
    <div style="width:36px;height:36px;border-radius:11px;background:var(--accent-soft);display:grid;place-items:center;color:#ff8a63">${icon('userPlus')}</div>
    <div style="flex:1"><div style="font-size:13px;font-weight:600">${state.requests.length} join requests waiting</div>
    <div style="font-size:10.5px;color:var(--dim);margin-top:2px">Hamza Moustafa · Laila Ibrahim</div></div>
    <div style="color:var(--dim)">${icon('chevR')}</div>
  </button>`;
}

function requestsView() {
  return `
  <div class="page-head">
    <div>
      <div class="eyebrow">Admin</div>
      <h1 class="display">Approvals</h1>
      <div class="sub">Guests who finished the course and asked to join.</div>
    </div>
  </div>

  ${state.requests.length ? state.requests.map(r => {
    const p = P(r.person);
    return `<div class="request">
      <div class="top">
        ${av(p, 'lg')}
        <div style="flex:1"><div class="nm">${p.name}</div><div class="m">${p.title.split(' · ')[0]} · applied ${r.when}</div></div>
        <span class="tag ${r.team}">${DATA.teams[r.team].name}</span>
      </div>
      <p class="quote">${r.note}</p>
      <div class="acts">
        <button class="btn primary sm" data-act="approve" data-id="${r.id}">${icon('check')} Approve</button>
        <button class="btn ghost sm" data-act="decline" data-id="${r.id}">Decline</button>
        <button class="btn ghost sm" data-act="noop">View course</button>
      </div>
    </div>`;
  }).join('') : `<div class="card pad" style="text-align:center;padding:34px 18px">
      <div style="color:var(--ok);margin-bottom:8px">${icon('check')}</div>
      <div style="font-size:13.5px;font-weight:600">All clear</div>
      <div class="sub">No requests waiting right now.</div>
    </div>`}

  <div class="section-head"><div class="lbl">Course completion</div><span class="link">6 modules</span></div>
  <div class="card pad" style="padding:4px 14px">
    ${['hamza','laila'].map(id => {
      const p = P(id);
      return `<div class="comment" style="align-items:center">${av(p, 'sm')}
        <div style="flex:1"><div class="who">${p.name}</div>
        <div class="txt" style="font-size:10.5px;color:var(--dim)">3 of 6 modules · last active ${id === 'hamza' ? 'yesterday' : '5 days ago'}</div></div>
        <div class="bar" style="width:64px"><i style="width:50%"></i></div></div>`;
    }).join('')}
  </div>`;
}

/* ---------------- guest ---------------- */
function courseView() {
  const mods = DATA.course.modules;
  const done = mods.filter(m => m.done || state.course[m.n]).length;
  const pct = Math.round(done / mods.length * 100);
  return `
  <div class="screen flush" style="padding-top:0">
    <div class="course-hero">
      <img src="assets/img/shoot-concert.jpg" alt="">
      ${corners()}
      <div class="over">
        <span class="pill accent">Guest course</span>
        <h1>${DATA.course.title}</h1>
      </div>
    </div>
    <div class="detail-body">
      <p class="sub" style="margin-top:0">${DATA.course.blurb}</p>

      <div class="card pad" style="margin-top:14px;display:flex;align-items:center;gap:14px">
        <div class="ring" style="background:conic-gradient(var(--accent) ${pct * 3.6}deg,rgba(255,255,255,.08) 0)"><span>${pct}%</span></div>
        <div style="flex:1">
          <div style="font-size:13px;font-weight:600">${done} of ${mods.length} modules</div>
          <div class="sub" style="font-size:11.5px;margin-top:3px">Finish the course to unlock the application.</div>
        </div>
      </div>

      <button class="btn primary block" style="margin-top:14px;height:46px" data-nav="/apply">
        ${icon('userPlus')} Apply to join the team
      </button>
      <div class="fine" style="text-align:center;font-size:10.5px;color:var(--dim);margin-top:9px">
        Applications are reviewed by Miss Maha.
      </div>

      <div class="section-head"><div class="lbl">Modules</div><span class="link">~52 min</span></div>
      <div class="card" style="padding:0">
        ${mods.map(m => {
          const isDone = m.done || state.course[m.n];
          return `<button class="module ${isDone ? 'done' : ''}" data-act="module" data-id="${m.n}">
            <div class="num">${isDone ? icon('check') : m.n}</div>
            <div class="grow"><div class="t">${m.title}</div><div class="m">${m.meta}</div></div>
            <div class="ic">${icon(isDone ? 'checkCircle' : 'play')}</div>
          </button>`;
        }).join('')}
      </div>
    </div>
  </div>`;
}

function statusView() {
  const stage = state.applied ? 0 : 1;
  const steps = [
    ['Application sent', state.applied ? 'just now' : '2 days ago'],
    ['Review by Miss Maha', state.applied ? 'next' : 'in progress'],
    ['Trial task with the lead', 'after review'],
    ['Decision', 'within a week']
  ];
  return `
  <div class="screen flush" style="padding-top:0">
    <div class="page-head" style="padding:0 18px">
      <div>
        <div class="eyebrow">Guest</div>
        <h1 class="display">Application</h1>
      </div>
      <span class="pill ${stage === 0 ? 'review' : 'review'}">${stage === 0 ? 'Just sent' : 'In review'}</span>
    </div>

    <div style="padding:0 18px">
      <div class="card pad" style="display:flex;align-items:center;gap:12px">
        ${av(currentUser(), 'lg')}
        <div style="flex:1">
          <div style="font-size:14px;font-weight:600">${currentUser().name}</div>
          <div class="sub" style="font-size:11.5px;margin-top:2px">Graphic Design · Media Team Foundations complete</div>
        </div>
        <span class="tag design">Design</span>
      </div>

      <div class="section-head"><div class="lbl">Where it is</div><span class="link">Step ${stage + 1} of 4</span></div>
      <div class="card pad">
        ${steps.map(([t, m], i) => {
          const state2 = i < stage ? 'done' : i === stage ? 'now' : 'todo';
          return `<div style="display:flex;gap:12px;padding:8px 0">
            <div style="width:18px;flex:0 0 18px;display:flex;flex-direction:column;align-items:center">
              <div style="width:11px;height:11px;border-radius:50%;margin-top:3px;${state2 === 'done' ? 'background:var(--ok)' : state2 === 'now' ? 'background:var(--accent);box-shadow:0 0 0 4px rgba(255,90,46,.16)' : 'background:rgba(255,255,255,.14)'}"></div>
              ${i < steps.length - 1 ? `<div style="width:1px;flex:1;background:rgba(255,255,255,.1);margin-top:4px"></div>` : ''}
            </div>
            <div style="flex:1;padding-bottom:6px">
              <div style="font-size:12.5px;font-weight:600;color:${state2 === 'todo' ? 'var(--muted)' : 'var(--text)'}">${t}</div>
              <div style="font-size:10.5px;color:var(--dim);margin-top:2px">${m}</div>
            </div>
          </div>`;
        }).join('')}
      </div>

      <div class="card pad" style="margin-top:12px">
        <div class="eyebrow" style="margin-bottom:8px">Note from Miss Maha</div>
        <div style="font-size:12.5px;color:#c9c9d3;line-height:1.5">Strong samples. I will send a trial task for the book fair poster this week — keep an eye on your school email.</div>
      </div>

      <button class="btn block" style="margin-top:14px" data-nav="/course">${icon('play')} Back to the course</button>
      <div class="role-note" style="justify-content:center">${icon('lock')} Guests see the course and this application only.</div>
    </div>
  </div>`;
}

function applyView() {
  const team = state.applyTeam || 'design';
  return `
  <div class="screen flush" style="padding-top:0">
    <div class="page-head" style="padding:0 18px">
      <div>
        <div class="eyebrow">Application</div>
        <h1 class="display">Join the team</h1>
      </div>
      <button class="icon-btn" data-nav="/course">${icon('x')}</button>
    </div>

    <div class="apply-form" style="padding:0 18px 20px">
      <p class="sub" style="margin-top:0">You finished Media Team Foundations. Pick the team you want to join and tell Miss Maha why.</p>

      <div class="field">
        <label>Team</label>
        <div class="role-pick">
          <button class="${team === 'design' ? 'on' : ''}" data-act="applyteam" data-id="design">${icon('pen')} Design</button>
          <button class="${team === 'photo' ? 'on' : ''}" data-act="applyteam" data-id="photo">${icon('camera')} Photo</button>
          <button class="${team === 'edit' ? 'on' : ''}" data-act="applyteam" data-id="edit">${icon('film')} Editing</button>
        </div>
      </div>

      <div class="field">
        <label>Why you</label>
        <textarea class="inp" data-act="noop">I shoot and edit on my phone and I built the multimedia class site. I want to work on match day graphics and learn the design system from Omar.</textarea>
      </div>

      <div class="field">
        <label>Sample work</label>
        <div class="drop">
          <div class="ic">${icon('upload')}</div>
          <div style="flex:1"><div class="t">2 files attached</div><div class="m">poster-draft.png · matchday-carousel.jpg</div></div>
          <span class="pill done"><i class="d"></i>Ready</span>
        </div>
      </div>

      <div class="field">
        <label>Availability</label>
        <input class="inp" value="Weekdays after 3pm, Fridays" data-act="noop">
      </div>

      <button class="btn primary block" style="margin-top:20px;height:46px" data-act="apply">
        ${icon('send')} Send application
      </button>
      <div class="fine" style="text-align:center;font-size:10.5px;color:var(--dim);margin-top:10px">
        Miss Maha reviews applications weekly.
      </div>

      <div class="card pad" style="margin-top:18px">
        <div class="eyebrow" style="margin-bottom:10px">After you send</div>
        ${[['1','Miss Maha reviews your work and your samples'],['2','You get a trial task with the team lead'],['3','Two weeks of trial, then the role is yours']]
          .map(([n, t]) => `<div style="display:flex;gap:10px;align-items:flex-start;padding:6px 0">
            <div style="width:20px;height:20px;border-radius:6px;background:rgba(255,255,255,.06);display:grid;place-items:center;font-size:10px;font-weight:700;color:var(--muted);flex:0 0 20px">${n}</div>
            <div style="font-size:12px;color:#c9c9d3;line-height:1.45">${t}</div>
          </div>`).join('')}
      </div>
    </div>
  </div>`;
}
