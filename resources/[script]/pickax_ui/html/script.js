'use strict';
var $ = function (id) { return document.getElementById(id); };
var COLORS = { r: '#f87171', g: '#4ade80', b: (window.PICKAX_ACCENT || '#d9c48c'), y: '#fbbf24', o: '#fb923c', p: '#c084fc', c: '#9ca3af', m: '#6b7280', u: '#000', w: '#fff', q: '#f472b6' };

function esc(s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); }

// Codes couleur GTA (~r~, ~s~, ~h~ ...) -> HTML
function gta(text) {
  if (text === null || text === undefined) return '';
  var s = esc(text).replace(/&lt;\/?C&gt;/g, '');
  var out = '', open = false, bold = false;
  var parts = s.split(/~([A-Za-z_0-9]+)~/);
  for (var i = 0; i < parts.length; i++) {
    if (i % 2 === 0) { out += parts[i]; continue; }
    var k = parts[i];
    if (COLORS[k]) { if (open) out += '</span>'; out += '<span style="color:' + COLORS[k] + '">'; open = true; }
    else if (k === 's') { if (open) { out += '</span>'; open = false; } }
    else if (k === 'h') { bold = !bold; out += bold ? '<b>' : '</b>'; }
    else if (k === 'n') { out += ' '; }
  }
  if (open) out += '</span>';
  if (bold) out += '</b>';
  return out;
}

var ICONS = {
  lock: '<svg class="badge" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>',
  tick: '<svg class="badge" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>',
  star: '<svg class="badge star" viewBox="0 0 24 24" fill="currentColor"><path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/></svg>',
  dot: '<svg class="badge" viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="12" r="4"/></svg>'
};
var CHEV = '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>';

// Flèches « → / →→ / →→→ / ↗ » des boutons : remplacées par une icône (chevron dans un rond, ou lien externe)
var ARROW_RE = /\s*(→+|⇒|▶|►|>>)\s*$/;
var ICON_ARROW = '<span class="arr"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></span>';
var ICON_EXT = '<span class="arr"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M7 17L17 7M9 7h8v8"/></svg></span>';
function rightLabel(r) {
  var plain = String(r).replace(/~[a-zA-Z]~/g, '').trim();
  if (plain === '↗') return ICON_EXT;
  if (/^(→+|⇒|▶|►|>>)$/.test(plain)) return ICON_ARROW;
  if (ARROW_RE.test(plain)) {
    var text = String(r).replace(/\s*(→+|⇒|▶|►|>>)\s*$/, '');
    return '<span class="rt">' + gta(text) + '</span>' + ICON_ARROW;
  }
  return '<span class="rt">' + gta(r) + '</span>';
}

function badge(name) { return name ? (ICONS[name] || ICONS.dot) : ''; }

function item(it) {
  if (it.k === 'ln') return '<div class="ln"></div>';
  if (it.k === 's') return '<div class="sep">' + gta(it.l) + '</div>';
  var cls = 'it' + (it.act ? ' act' : '') + (it.en === false ? ' off' : '');
  var style = '';
  var col = it.act ? it.hl : it.bg;
  if (col) style = ' style="background:rgba(' + col[0] + ',' + col[1] + ',' + col[2] + ',.28);border-color:rgba(' + col[0] + ',' + col[1] + ',' + col[2] + ',.7)"';
  var h = '<div class="' + cls + '"' + style + '>';
  h += it.lb ? badge(it.lb) : '<i class="ico0"></i>';
  h += '<span class="lb">' + gta(it.l) + '</span>';
  if (it.k === 'l') h += '<span class="lst"><i>‹</i>' + gta(it.v) + '<i>›</i></span>';
  if (it.r) h += rightLabel(it.r);
  if (it.k === 'c') h += '<span class="box' + (it.ck ? ' on' : '') + (it.cs === 'cross' ? ' x' : '') + '"></span>';
  if (it.rb) h += badge(it.rb);
  if (it.en === false && !it.rb) h += ICONS.lock;
  if (it.sub && !it.r && !it.rb && it.en !== false) h += CHEV;
  return h + '</div>';
}

function hexRgb(h) {
  var m = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(h || '');
  return m ? parseInt(m[1], 16) + ',' + parseInt(m[2], 16) + ',' + parseInt(m[3], 16) : (window.PICKAX_ACCENT_RGB || '217,196,140');
}

var STYLE_ALPHA = {};
var OVERRIDES = ['--card-bg', '--text', '--text-2', '--muted', '--act-bg', '--act-border', '--act-text', '--r-btn', '--r-card'];

function applyCfg(c) {
  if (!c) return;
  [$('wrap'), $('dlgwrap'), $('chwrap')].forEach(function (w) { applyCfgTo(w, c); });
  $('banner').classList.toggle('hidden', c.banner === false);
  $('wrap').classList.toggle('sx', c.look === 'sx');
  var bn = $('banner'), want = c.look === 'sx' ? 'https://cfx-nui-pickax_theme/logo/logo.png' : (bn.getAttribute('data-orig') || bn.getAttribute('src'));
  if (!bn.getAttribute('data-orig')) bn.setAttribute('data-orig', bn.getAttribute('src'));
  if (bn.getAttribute('src') !== want) bn.setAttribute('src', want);
}

// Un seul style de menus : « Doré » (bandeau, lignes sombres arrondies, ligne active à la couleur du serveur)
function effStyle() { return 'moderne'; }

function applyCfgTo(w, c) {
  var st = w.style;
  var es = effStyle(c);
  w.setAttribute('data-style', es);
  w.setAttribute('data-size', c.size || 'md');
  st.setProperty('--accent', c.accent || (window.PICKAX_ACCENT || '#d9c48c'));
  st.setProperty('--accent-rgb', hexRgb(c.accent));
  OVERRIDES.forEach(function (k) { st.removeProperty(k); });
  if (c.bg) st.setProperty('--card-bg', 'rgba(' + hexRgb(c.bg) + ',' + (STYLE_ALPHA[es] || .94) + ')');
  if (c.text) {
    var t = hexRgb(c.text);
    st.setProperty('--text', 'rgb(' + t + ')');
    st.setProperty('--text-2', 'rgba(' + t + ',.82)');
    st.setProperty('--muted', 'rgba(' + t + ',.5)');
    st.setProperty('--act-text', 'rgb(' + t + ')');
  }
  if (c.selbg) st.setProperty('--act-bg', 'rgba(' + hexRgb(c.selbg) + ',.3)');
  if (c.selborder) st.setProperty('--act-border', c.selborder);
  if (c.btnRadius !== undefined) st.setProperty('--r-btn', c.btnRadius + 'px');
  if (c.cardRadius !== undefined) st.setProperty('--r-card', c.cardRadius + 'px');
}

function render(d) {
  applyCfg(d.cfg);
  $('title').innerHTML = gta(d.t);
  $('sub').innerHTML = gta(d.s);
  $('count').textContent = d.c || '';
  $('count').classList.toggle('hidden', !d.c);
  $('items').innerHTML = (d.i || []).map(item).join('');
  var ds = $('desc');
  if (d.ds) { ds.innerHTML = '<span class="dt">' + gta(d.ds) + '</span>'; ds.classList.remove('hidden'); } else { ds.classList.add('hidden'); }
  var inf = $('info');
  if (d.inf) { inf.innerHTML = infoHtml(d.inf); inf.classList.remove('hidden'); } else { inf.classList.add('hidden'); }
}

// Panneau d'infos : "Libellé : valeur" -> ligne libellé / valeur ; "Titre :" -> intitulé ; reste -> paragraphe
function infoHtml(inf) {
  var out = inf.t ? '<h2>' + gta(inf.t) + '</h2>' : '';
  var body = '', gap = false;
  (inf.r || []).forEach(function (r) {
    var raw = String(r[0] == null ? '' : r[0]).replace(/~n~/g, '\n');
    var val = String(r[1] == null ? '' : r[1]).trim();
    var lines = raw.split(/\r?\n/);
    var filled = lines.filter(function (l) { return l.trim() !== ''; });
    if (val && filled.length <= 1) {
      body += '<div class="irow"><span class="k">' + gta(filled[0] || '') + '</span><span class="v">' + gta(val) + '</span></div>';
      gap = false;
      return;
    }
    lines.forEach(function (ln) {
      ln = ln.trim();
      if (!ln) { gap = true; return; }
      var cls = gap ? ' gap' : '';
      gap = false;
      var m = /^(.*?)\s*:\s*(.+)$/.exec(ln);
      if (m && m[1].replace(/~[A-Za-z_0-9]+~/g, '').trim() !== '') {
        body += '<div class="irow' + cls + '"><span class="k">' + gta(m[1]) + '</span><span class="v">' + gta(m[2].replace(/\.\s*$/, '')) + '</span></div>';
      } else if (/:\s*$/.test(ln)) {
        body += '<div class="ih' + cls + '">' + gta(ln.replace(/\s*:\s*$/, '')) + '</div>';
      } else {
        body += '<p class="ip' + cls + '">' + gta(ln) + '</p>';
      }
    });
  });
  return out + body;
}

window.addEventListener('message', function (e) {
  var m = e.data || {};
  if (m.a === 'menu') {
    var w = $('wrap');
    if (w.classList.contains('hidden')) w.classList.remove('hidden');
    render(m.d || {});
  } else if (m.a === 'url') {
    if (window.invokeNative) window.invokeNative('openUrl', m.u);
  } else if (m.a === 'hide') {
    $('wrap').classList.add('hidden');
  }
});


/* ===== Fenêtre de saisie ===== */
var dlgOpen = false;
function nuiPost(name, body) {
  try { fetch('https://' + (window.GetParentResourceName ? GetParentResourceName() : 'pickax_ui') + '/' + name, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}) }); } catch (e) {}
}
function dlgSound(n) { window.postMessage({ a: 'snd', n: n, v: window.__vol || 60 }, '*'); }
function dlgClose(value) {
  if (!dlgOpen) return;
  dlgOpen = false;
  $('dlgwrap').classList.add('hidden');
  nuiPost('inputDone', { value: value });
}
function dlgOpenWith(m) {
  var d = m.d || {};
  window.__vol = m.v;
  applyCfg(m.cfg || {});
  $('dl-title').textContent = d.title || 'Saisie';
  $('dl-hint').textContent = d.hint || '';
  var inp = $('dl-input');
  inp.value = d.default || '';
  // placeholder identique au titre = redondant : on propose une invite plus utile
  inp.placeholder = (d.placeholder && d.placeholder !== d.title) ? d.placeholder : 'Saisis ici puis valide…';
  inp.maxLength = d.max || 60;
  inp.setAttribute('inputmode', d.numeric ? 'numeric' : 'text');
  dlgOpen = true;
  $('dl-err').classList.add('hidden');
  dlgCount();
  $('dlgwrap').classList.remove('hidden');
  dlgSound('open');
  setTimeout(function () { inp.focus(); inp.select(); }, 30);
}
function dlgCount() {
  var inp = $('dl-input');
  $('dl-count').textContent = inp.value.length + '/' + inp.maxLength;
}
function dlgSubmit() {
  var inp = $('dl-input'), v = inp.value;
  if (inp.getAttribute('inputmode') === 'numeric' && v !== '' && !/^-?\d+$/.test(v)) {
    var e = $('dl-err'); e.textContent = 'Saisis uniquement des chiffres.'; e.classList.remove('hidden'); dlgSound('error'); return;
  }
  dlgSound('confirm');
  dlgClose(v);
}
$('dl-input').addEventListener('input', function () { dlgCount(); $('dl-err').classList.add('hidden'); });
$('dl-ok').addEventListener('click', dlgSubmit);
$('dl-cancel').addEventListener('click', function () { dlgSound('close'); dlgClose(null); });
document.addEventListener('keydown', function (e) {
  if (!dlgOpen) return;
  if (e.key === 'Enter') { e.preventDefault(); dlgSubmit(); }
  else if (e.key === 'Escape') { e.preventDefault(); dlgSound('close'); dlgClose(null); }
});
window.addEventListener('message', function (e) {
  var m = e.data || {};
  if (m.a === 'input') dlgOpenWith(m);
  else if (m.a === 'inputClose' && dlgOpen) { dlgOpen = false; $('dlgwrap').classList.add('hidden'); }
});


/* ===== Menu de choix ===== */
var CH_ICONS = {
  plane: '<path d="M10 14l-6.5 2.5v-2L10 11V5.5a2 2 0 0 1 4 0V11l6.5 3.5v2L14 14v4l2 1.5V21l-4-1-4 1v-1.5L10 18z"/>',
  city: '<path d="M4 21V9l6-3v15M10 21V4l6 2v15M16 21v-9l4 1.5V21M3 21h18"/>',
  beach: '<path d="M3 20h18M12 20V9M12 9c-3-4.5-7-3.5-8-2 3-1 5 0 8 2zM12 9c3-4.5 7-3.5 8-2-3-1-5 0-8 2z"/>',
  house: '<path d="M4 11l8-6.5 8 6.5M6 10v9.5h12V10M10 19.5v-5h4v5"/>',
  pin: '<path d="M12 21s7-6.2 7-11.5A7 7 0 0 0 5 9.5C5 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.6"/>'
};
var chOpen = false, chSel = 0, chCount = 0, chCancel = false;
function chRender() {
  var items = document.querySelectorAll('.ch-item');
  for (var i = 0; i < items.length; i++) items[i].classList.toggle('act', i === chSel);
}
function chClose(index) {
  if (!chOpen) return;
  chOpen = false;
  $('chwrap').classList.add('hidden');
  nuiPost('chooseDone', { index: index });
}
function chOpenWith(m) {
  var d = m.d || {};
  window.__vol = m.v;
  applyCfg(m.cfg || {});
  $('ch-title').textContent = d.title || 'Choix';
  $('ch-hint').textContent = d.hint || '';
  var opts = d.options || [];
  chCount = opts.length; chSel = 0; chCancel = d.cancellable === true;
  $('chwrap').classList.toggle('right', d.align === 'right');
  $('ch-list').innerHTML = opts.map(function (o, i) {
    var ic = CH_ICONS[o.icon] || CH_ICONS.pin;
    return '<div class="ch-item" data-i="' + i + '"><span class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + ic + '</svg></span><span class="tx"><b>' + esc(o.label || '') + '</b>' + (o.description ? '<small>' + esc(o.description) + '</small>' : '') + '</span><span class="go"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></span></div>';
  }).join('');
  Array.prototype.forEach.call(document.querySelectorAll('.ch-item'), function (el) {
    el.addEventListener('mouseenter', function () { var i = +el.dataset.i; if (i !== chSel) { chSel = i; chRender(); dlgSound('hover'); } });
    el.addEventListener('click', function () { dlgSound('confirm'); chClose(+el.dataset.i + 1); });
  });
  chOpen = true;
  chRender();
  $('chwrap').classList.remove('hidden');
  dlgSound('open');
}
document.addEventListener('keydown', function (e) {
  if (!chOpen) return;
  if (e.key === 'ArrowDown') { e.preventDefault(); chSel = (chSel + 1) % chCount; chRender(); dlgSound('hover'); }
  else if (e.key === 'ArrowUp') { e.preventDefault(); chSel = (chSel - 1 + chCount) % chCount; chRender(); dlgSound('hover'); }
  else if (e.key === 'Enter') { e.preventDefault(); dlgSound('confirm'); chClose(chSel + 1); }
  else if (e.key === 'Escape' && chCancel) { e.preventDefault(); dlgSound('close'); chClose(null); }
});
window.addEventListener('message', function (e) {
  var m = e.data || {};
  if (m.a === 'choose') chOpenWith(m);
});


// Barre d'aide des touches (exports KeysShow / KeysHide)
window.addEventListener('message', function (e) {
  var d = e.data || {};
  if (d.a !== 'keys') return;
  var bar = document.getElementById('keys');
  if (!d.items || !d.items.length) { bar.classList.add('hidden'); bar.innerHTML = ''; return; }
  var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
  bar.innerHTML = d.items.map(function (it) {
    var keys = Array.isArray(it.key) ? it.key : [it.key];
    return '<span class="kb"><span class="kk">' + keys.map(function (k) { return '<kbd>' + esc(k) + '</kbd>'; }).join('') + '</span><span class="kl">' + esc(it.label) + '</span></span>';
  }).join('');
  bar.classList.remove('hidden');
});


// Curseur par-dessus le menu contextuel
window.addEventListener('message', function (e) {
  var d = e.data || {};
  if (d.a !== 'ctxcur') return;
  var c = document.getElementById('ctxcur');
  if (d.x == null || d.y == null) { c.classList.add('hidden'); return; }
  c.style.transform = 'translate(' + (d.x * window.innerWidth) + 'px,' + (d.y * window.innerHeight) + 'px)';
  c.classList.remove('hidden');
});

// ───────────── Menu contextuel ─────────────
(function () {
  var host = document.getElementById('ctx');
  var P = function (d) { return '<svg viewBox="0 0 24 24">' + d + '</svg>'; };
  var IC = {
    user: P('<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-7 8-7s8 2.6 8 7"/>'),
    card: P('<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M7 10h4M7 14h6M15 10h2"/>'),
    job: P('<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M3 13h18"/>'),
    team: P('<circle cx="9" cy="8" r="3"/><path d="M3 20c0-3.3 2.7-6 6-6s6 2.7 6 6"/><circle cx="17" cy="9" r="2.5"/><path d="M16 14c3 0 5 2 5 5"/>'),
    car: P('<path d="M5 16V11l2-5h10l2 5v5M3 16h18M7 16v2M17 16v2"/><circle cx="8" cy="13" r="1"/><circle cx="16" cy="13" r="1"/>'),
    money: P('<circle cx="12" cy="12" r="9"/><path d="M14.5 9c-.5-1-1.5-1.5-2.5-1.5-1.5 0-2.5.8-2.5 2s1 1.7 2.5 2 2.5.8 2.5 2-1 2-2.5 2c-1.100 0-2.100-.6-2.500-1.500M12 6v1.500M12 16.500V18"/>'),
    shield: P('<path d="M12 3l8 3v6c0 5-3.500 8-8 9-4.500-1-8-4-8-9V6z"/>'),
    search: P('<circle cx="11" cy="11" r="6.500"/><path d="m16 16 5 5"/>'),
    lock: P('<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>'),
    walk: P('<circle cx="13" cy="4.500" r="2"/><path d="M8 21l3-7-2-3 3-3 3 3 3 1M11 14l3 3v4"/>'),
    shirt: P('<path d="M8 3 3 6l2 4 3-1v12h8V9l3 1 2-4-5-3c-.5 1.500-2 2.500-4 2.500S8.500 4.500 8 3Z"/>'),
    phone: P('<rect x="7" y="3" width="10" height="18" rx="2"/><path d="M11 18h2"/>'),
    heal: P('<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M12 8v8M8 12h8"/>'),
    key: P('<circle cx="8" cy="15" r="4"/><path d="m11 12 8-8M16 7l3 3"/>'),
    list: P('<path d="M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01"/>'),
    music: P('<path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>'),
    box: P('<path d="m12 3 8 4v10l-8 4-8-4V7z"/><path d="m4 7 8 4 8-4M12 11v10"/>'),
    gun: P('<path d="M3 8h15l3 2v3h-8l-1 4H7l1-4H3Z"/>'),
    dot: P('<circle cx="12" cy="12" r="3.500"/>')
  };
  var MAP = [
    [/arme|weapon|munition/, 'gun'], [/amende|facture|bill/, 'list'], [/fouill|cherch|recherche|poudre|test/, 'search'], [/menott|cuff|attach|corde|ligot/, 'lock'], [/escort|porter|traîn|suivre|marche/, 'walk'],
    [/identit|carte|papier|permis|licen/, 'card'], [/v[eê]tement|tenue|habit|masque|chapeau|lunette/, 'shirt'], [/argent|money|banque|payer|vendre|achat|prix|\$/, 'money'], [/v[eé]hicule|voiture|moto|garage|plaque|coffre|moteur|capot/, 'car'],
    [/police|fdo|lspd|justice|alerte|appel/, 'shield'], [/soin|r[eé]anim|heal|m[eé]decin|ems|sant[eé]|soigner|blessure/, 'heal'], [/t[eé]l[eé]phone|appeler|sms/, 'phone'], [/cl[eé]|verrou|serrure|ouvrir|fermer/, 'key'],
    [/entreprise|soci[eé]t[eé]|gang|organisation|recrut|promouvoir|r[eé]trograd|virer|patron/, 'team'], [/m[eé]tier|travail|job/, 'job'], [/interaction|emote|danse|animation|musique|son/, 'music'], [/inventaire|objet|item|give|donner/, 'box'], [/joueur|citoyen|personne|invit/, 'user']
  ];
  var strip = function (s) { return String(s == null ? '' : s).replace(/~[a-z]~/gi, '').replace(/\s+/g, ' ').trim(); };
  var icon = function (t) { var l = strip(t).toLowerCase(); for (var i = 0; i < MAP.length; i++) if (MAP[i][0].test(l)) return IC[MAP[i][1]]; return IC.dot; };
  var CHEV = '<svg class="ch" viewBox="0 0 24 24"><path d="m9 6 6 6-6 6"/></svg>';
  var esc = function (s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
  var last = '';
  window.addEventListener('message', function (e) {
    var d = e.data || {};
    if (d.a !== 'ctx') return;
    if (!d.menus || !d.menus.length) { host.classList.add('hidden'); host.innerHTML = ''; last = ''; return; }
    var sig = JSON.stringify(d.menus);
    if (sig === last) return;
    var fresh = host.classList.contains('hidden');
    last = sig;
    host.innerHTML = d.menus.map(function (m) {
      var rows = m.items.map(function (it) {
        var top = ((it.y - m.y) * 100) / 1 * (1) / (m.h || 1);
        var cls = 'cr' + (it.hovered && it.enabled ? ' hov' : '') + (it.open ? ' open' : '') + (it.enabled === false ? ' off' : '') + (it.kind === 'text' ? ' txt' : '');
        var lead = it.kind === 'check' ? '<span class="bx' + (it.checked ? ' on' : '') + '"></span>' : (it.kind === 'text' ? '' : icon(it.text));
        var html = '<div class="' + cls + '" style="top:calc(' + ((it.y - m.y) * 100) + 'vh + 0px);height:' + (it.h * 100) + 'vh">' + lead + '<span class="l">' + gta(it.text) + '</span>' + (it.right ? '<span class="rt">' + gta(it.right) + '</span>' : '') + (it.kind === 'sub' ? CHEV : '') + '</div>';
        if (it.sep) html += '<div class="sp" style="top:calc(' + ((it.y - m.y + it.h + 0.0055) * 100) + 'vh)"></div>';
        return html;
      }).join('');
      var hd = '', inCard = '';
      if (m.head) {
        var HI = { self: IC.user || '', player: IC.user || '', vehicle: IC.car || '', ped: IC.user || '', object: IC.dot };
        var ini = esc(strip(m.head.name || '?').charAt(0).toUpperCase());
        var dist = m.head.d != null ? String(m.head.d).replace('.', ',') + ' m' : '';
        var sub = [dist, m.head.dir, (m.head.kind === 'vehicle' || !m.head.dir) ? m.head.sub : null].filter(Boolean).join(' · ');
        // une seule carte : fond derrière l'en-tête ET la liste
        hd = '<div class="cw" style="left:' + (m.x * 100) + 'vw;top:calc(' + (m.y * 100) + 'vh - 7.4vh);width:' + (m.w * 100) + 'vw;height:calc(' + (m.h * 100) + 'vh + 7.4vh)"></div>' +
          '<div class="chd" style="left:' + (m.x * 100) + 'vw;top:calc(' + (m.y * 100) + 'vh - 7.4vh);width:' + (m.w * 100) + 'vw"><span class="av">' + (m.head.img ? '<img src="' + esc(m.head.img) + '" onerror="this.remove()">' : '') +
          ((m.head.kind === 'player' || m.head.kind === 'self') ? ini : (HI[m.head.kind] || ini)) + '</span><span class="tx"><b>' + esc(strip(m.head.name || '')) + '</b><small>' + esc(sub) + '</small></span></div>';
        inCard = ' in';
      }
      return hd + '<div class="cm' + inCard + '" style="left:' + (m.x * 100) + 'vw;top:' + (m.y * 100) + 'vh;width:' + (m.w * 100) + 'vw;height:' + (m.h * 100) + 'vh">' + (m.title ? '<div class="cm-t">' + esc(strip(m.title)) + '</div>' : '') + rows + '</div>';
    }).join('');
    host.classList.toggle('fresh', fresh);
    host.classList.remove('hidden');
  });
})();
