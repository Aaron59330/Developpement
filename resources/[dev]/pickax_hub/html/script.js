const $ = s => document.querySelector(s);
const NAMES = { accueil: 'Accueil', factures: 'Factures', documents: 'Documents', entreprises: 'Entreprises', vip: 'VIP', touches: 'Touches', commandes: 'Commandes' };
const ICO = {
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>',
  file: '<path d="M7 3h8l4 4v14H7zM15 3v4h4M10 12h6M10 16h6"/>',
  id: '<rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="9" cy="11" r="2"/><path d="M6 16c.5-2 5.5-2 6 0M14 10h4M14 14h3"/>',
  build: '<path d="M6 21V4h12v17M4 21h16M9 8h2M13 8h2M9 12h2M13 12h2M9 16h2M13 16h2"/>',
  star: '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
  key: '<rect x="3" y="6" width="18" height="12" rx="3"/><path d="M7 10h.01M11 10h.01M15 10h.01M7 14h10"/>',
  cmd: '<path d="M5 8l4 4-4 4M12 17h7"/>',
  wallet: '<rect x="3" y="6" width="18" height="13" rx="3"/><path d="M3 10h18M16 14h2"/>',
  case: '<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M3 12h18"/>',
};
const svg = n => `<svg viewBox="0 0 24 24">${ICO[n]}</svg>`;
const fmt = n => (Number(n) || 0).toLocaleString('fr-FR').replace(/\u202f/g, ' ');
const esc = s => String(s == null ? '' : s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
let S = { tab: 'accueil', tabs: [], data: {} };
const post = (n, d) => fetch(`https://${GetParentResourceName()}/${n}`, { method: 'POST', body: JSON.stringify(d || {}) }).then(r => r.json()).catch(() => null);

const head = (icon, title, sub, stats) => `<div class="head"><div class="tile">${svg(icon)}</div><div><h1>${title}</h1><p>${sub}</p></div>${stats ? `<div class="stats">${stats.map(s => `<div><small>${s[0]}</small><b>${s[1]}</b></div>`).join('')}</div>` : ''}</div>`;
const empty = (t, s) => `<div class="empty">${svg('file')}<b>${t}</b>${s}</div>`;

const PAGES = {
  accueil(d) {
    const bills = d.bills || [], owe = bills.reduce((a, b) => a + (Number(b.amount) || 0), 0);
    const on = (d.status || []).filter(j => j.online).length;
    return head('user', `Bonjour, ${esc(d.first)}`, `${esc(d.name)} · ${esc(d.job)}${d.grade ? ' · ' + esc(d.grade) : ''}`, [['ID joueur', d.sid], ['Factures', bills.length], ['À régler', fmt(owe) + ' $']]) + `
    <div class="grid">
      <div class="card c4"><h2><span class="tile">${svg('wallet')}</span>Portefeuille</h2><div class="sub">Votre argent</div>
        <div class="rows"><div class="row">Liquide<span class="v">${fmt(d.cash)} $</span></div><div class="row">Banque<span class="v">${fmt(d.bank)} $</span></div><div class="row">Argent sale<span class="v">${fmt(d.black)} $</span></div></div></div>
      <div class="card c4"><h2><span class="tile">${svg('case')}</span>Mon métier</h2><div class="sub">${esc(d.job)}</div>
        <div class="big">${esc(d.grade || d.job)}</div><div class="mut" style="margin-top:6px">${on} entreprise(s) avec un employé en service</div></div>
      <div class="card c4"><h2><span class="tile">${svg('file')}</span>Factures</h2><div class="sub">${bills.length ? bills.length + ' à régler' : 'Aucune facture à régler'}</div>
        <div class="big">${fmt(owe)} $</div><div style="margin-top:14px"><button class="btn w" data-go="factures">Voir les factures</button></div></div>
      <div class="card c12"><h2><span class="tile">${svg('star')}</span>Raccourcis</h2><div class="rows two" style="margin-top:16px">
        <div class="row click" data-go="documents"><span class="tile" style="width:34px;height:34px;border-radius:10px">${svg('id')}</span>Documents officiels<span class="m">Carte, permis, armes</span></div>
        <div class="row click" data-go="entreprises"><span class="tile" style="width:34px;height:34px;border-radius:10px">${svg('build')}</span>Statut des entreprises<span class="m">${on} en service</span></div>
        <div class="row click" data-go="vip"><span class="tile" style="width:34px;height:34px;border-radius:10px">${svg('star')}</span>Espace VIP<span class="m">Avantages et récompense</span></div>
        <div class="row click" data-go="touches"><span class="tile" style="width:34px;height:34px;border-radius:10px">${svg('key')}</span>Touches du serveur<span class="m">Raccourcis clavier</span></div>
      </div></div>
    </div>`;
  },
  factures(d) {
    const b = d.bills || [], tot = b.reduce((a, x) => a + (Number(x.amount) || 0), 0);
    return head('file', 'Factures', 'Les factures des entreprises et des services de l\'État', [['À régler', fmt(tot) + ' $'], ['Nombre', b.length]]) +
      `<div class="card c12"><h2><span class="tile">${svg('file')}</span>Registre</h2><div class="sub">Cliquez sur « Payer » pour régler depuis votre compte</div>` +
      (b.length ? `<div class="rows">${b.map(x => `<div class="row"><span>${esc(x.label)}</span><span class="v" style="margin-left:auto">${fmt(x.amount)} $</span><button class="btn a" data-pay="${esc(x.id)}">Payer</button></div>`).join('')}</div>` : empty('Aucune facture à régler', 'Les factures arriveront ici.')) + '</div>';
  },
  documents() {
    const doc = (kind, label) => `<div class="row"><span class="tile" style="width:34px;height:34px;border-radius:10px">${svg('id')}</span>${label}<span class="m" style="display:flex;gap:8px"><button class="btn" data-doc="look" data-kind="${kind}">Regarder</button><button class="btn w" data-doc="show" data-kind="${kind}">Montrer</button></span></div>`;
    return head('id', 'Documents', 'Votre identité et vos permis') + `<div class="card c12"><h2><span class="tile">${svg('id')}</span>Documents officiels</h2><div class="sub">« Montrer » les présente à la personne la plus proche</div><div class="rows">${doc('', 'Carte d\'identité')}${doc('driver', 'Permis de conduire')}${doc('weapon', 'Permis de port d\'armes')}</div></div>`;
  },
  entreprises(d) {
    const l = d.status || [];
    return head('build', 'Entreprises', 'En ligne = au moins un employé en service', [['En service', l.filter(j => j.online).length], ['Total', l.length]]) +
      `<div class="card c12"><h2><span class="tile">${svg('build')}</span>Statut des entreprises</h2>` +
      (l.length ? `<div class="rows two">${l.map(j => `<div class="row"><span class="dot ${j.online ? '' : 'off'}"></span>${esc(j.label)}<span class="m">${j.online ? esc(j.count) + ' en service' : 'Hors service'}</span></div>`).join('')}</div>` : empty('Aucune entreprise', 'Aucune entreprise n\'est disponible.')) + '</div>';
  },
  vip(d) {
    const v = d.vip;
    if (!v) return head('star', 'Espace VIP', 'Avantages, récompense quotidienne et coffre') + `<div class="card c12">${empty('Indisponible', 'L\'espace VIP n\'est pas disponible pour le moment.')}</div>`;
    const cur = v.current || v.tier || {};
    return head('star', 'Espace VIP', 'Avantages, récompense quotidienne et coffre') + `<div class="grid"><div class="card c6"><h2><span class="tile">${svg('star')}</span>${esc(cur.label || cur.name || 'Votre statut')}</h2>
      <div class="rows">${v.canClaim !== undefined ? `<div class="row">Récompense quotidienne<span class="m">${v.canClaim ? 'Disponible' : 'Déjà récupérée'}</span>${v.canClaim ? '<button class="btn a" data-vip="1">Récupérer</button>' : ''}</div>` : ''}
      ${cur.salaryMult ? `<div class="row">Salaire<span class="v">x${esc(cur.salaryMult)}</span></div>` : ''}${cur.maxWeight ? `<div class="row">Poids d'inventaire<span class="v">${esc(cur.maxWeight)} kg</span></div>` : ''}${cur.coinsPerHour ? `<div class="row">Coins boutique<span class="v">+${esc(cur.coinsPerHour)} / heure</span></div>` : ''}</div></div></div>`;
  },
  touches(d) {
    const k = d.keys || [];
    return head('key', 'Touches', 'Les raccourcis clavier du serveur', [['Raccourcis', k.length]]) + `<div class="card c12"><h2><span class="tile">${svg('key')}</span>Touches du serveur</h2>` +
      (k.length ? `<div class="rows two">${k.map(x => `<div class="row">${esc(x[0])}<span class="m"><span class="kbd">${esc(String(x[1]).toUpperCase())}</span></span></div>`).join('')}</div>` : empty('Aucune touche', '')) + '</div>';
  },
  commandes(d) {
    const c = d.cmds || [];
    return head('cmd', 'Commandes', 'Les commandes utiles aux joueurs', [['Commandes', c.length]]) + `<div class="card c12"><h2><span class="tile">${svg('cmd')}</span>Commandes du serveur</h2><div class="sub">Cliquez pour l'exécuter</div>` +
      (c.length ? `<div class="rows two">${c.map(x => `<div class="row click" data-run="${esc(x[0])}">${esc(x[1])}<span class="m"><span class="kbd">/${esc(x[0])}</span></span></div>`).join('')}</div>` : empty('Aucune commande', '')) + '</div>';
  },
};

function render() {
  $('#tabs').innerHTML = S.tabs.map(t => `<button data-tab="${t}" class="${t === S.tab ? 'on' : ''}">${NAMES[t] || t}</button>`).join('');
  $('#page').innerHTML = (PAGES[S.tab] || PAGES.accueil)(S.data);
  $('#page').scrollTop = 0;
  document.querySelectorAll('.rail [data-r]').forEach(b => b.classList.toggle('on', b.dataset.r === 'home' && S.tab === 'accueil'));
}
function go(t) { if (S.tabs.includes(t)) { S.tab = t; render(); } }

document.addEventListener('click', async e => {
  const t = e.target.closest('[data-tab],[data-go],[data-pay],[data-doc],[data-vip],[data-run],[data-r],#btnShop'); if (!t) return;
  if (t.dataset.tab) go(t.dataset.tab);
  else if (t.dataset.go) go(t.dataset.go);
  else if (t.id === 'btnShop') post('boutique');
  else if (t.dataset.r === 'home') go('accueil');
  else if (t.dataset.r === 'shop') post('boutique');
  else if (t.dataset.r === 'settings') post('classic');
  else if (t.dataset.r === 'close') post('close');
  else if (t.dataset.pay) { S.data = (await post('pay', { id: t.dataset.pay })) || S.data; render(); }
  else if (t.dataset.vip) { S.data = (await post('vipClaim')) || S.data; render(); }
  else if (t.dataset.doc) post('doc', { mode: t.dataset.doc, kind: t.dataset.kind });
  else if (t.dataset.run) post('run', { cmd: t.dataset.run });
});
document.addEventListener('keydown', e => {
  if (!$('#hub') || $('#hub').classList.contains('hidden')) return;
  const i = S.tabs.indexOf(S.tab);
  if (e.key === 'Escape' || e.key === 'Backspace' && S.tab === 'accueil') post('close');
  else if (e.key === 'Backspace') go('accueil');
  else if (e.key.toLowerCase() === 'e' || e.key === 'ArrowRight') go(S.tabs[(i + 1) % S.tabs.length]);
  else if (e.key.toLowerCase() === 'a' || e.key === 'ArrowLeft') go(S.tabs[(i - 1 + S.tabs.length) % S.tabs.length]);
});
window.addEventListener('message', e => {
  const m = e.data;
  if (m.action === 'open') { S = { tab: 'accueil', tabs: m.tabs || Object.keys(NAMES), data: m.data || {} }; $('#hub').classList.remove('hidden'); render(); }
  else if (m.action === 'close') $('#hub').classList.add('hidden');
  else if (m.action === 'copy') { try { navigator.clipboard.writeText(m.text); } catch (_) {} }
});
