const $ = s => document.querySelector(s);

const MODES = {
  main: { tabs: ['accueil', 'quetes', 'interim', 'factures', 'vehicules', 'proprietes', 'animaux'], btn: 'Boutique', rail: true },
  settings: { tabs: ['reglages', 'journal', 'sanctions'], btn: 'Menu de GTA', rail: true },
  orga: { tabs: ['entreprise', 'organisation', 'groupe'], btn: '', rail: false },
};
const NAMES = { accueil: 'Accueil', quetes: 'Quêtes', interim: 'Intérim', factures: 'Factures', vehicules: 'Véhicules', proprietes: 'Propriétés', animaux: 'Animaux', reglages: 'Réglages', journal: 'Journal hors ligne', sanctions: 'Sanctions', entreprise: 'Entreprise', organisation: 'Organisation', groupe: 'Groupe' };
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

ICO.car = '<path d="M5 16V11l2-5h10l2 5v5M3 16h18M7 16v2M17 16v2M7 12h10"/>'; ICO.paw = '<circle cx="7" cy="10" r="1.8"/><circle cx="12" cy="7" r="1.8"/><circle cx="17" cy="10" r="1.8"/><path d="M12 12c-3 0-5 3-4 5 .8 1.600 2.600 1 4 1s3.200.600 4-1c1-2-1-5-4-5z"/>'; ICO.wrench = '<path d="M14 6a4 4 0 0 0 5 5l-9 9a2 2 0 0 1-3-3l9-9a4 4 0 0 0-2-2z"/>'; ICO.medal = '<circle cx="12" cy="9" r="5"/><path d="M9 13l-2 8 5-3 5 3-2-8"/>'; ICO.gear = '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>'; ICO.mail = '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>'; ICO.shield2 = '<path d="M12 3l7 3v5c0 4.500-3 8-7 10-4-2-7-5.500-7-10V6z"/>'; ICO.building = ICO.build; ICO.home = '<path d="M4 11l8-7 8 7v9H4z"/>';
const svg = n => `<svg viewBox="0 0 24 24">${ICO[n] || ICO.file}</svg>`;
const fmt = n => (Number(n) || 0).toLocaleString('fr-FR').replace(/\u202f/g, ' ');
const esc = s => String(s == null ? '' : s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
let S = { mode: 'main', tab: 'accueil', tabs: [], data: {}, sub: 'general', sel: 0, vf: 'all' };
const post = (n, d) => fetch(`https://${GetParentResourceName()}/${n}`, { method: 'POST', body: JSON.stringify(d || {}) }).then(r => r.json()).catch(() => null);

const head = (icon, title, sub, stats) => `<div class="head"><div class="tile">${svg(icon)}</div><div><h1>${title}</h1><p>${sub}</p></div>${stats ? `<div class="stats">${stats.map(s => `<div><small>${s[0]}</small><b>${s[1]}</b></div>`).join('')}</div>` : ''}</div>`;
const empty = (t, s, ic) => `<div class="empty">${svg(ic || 'file')}<b>${t}</b>${s}</div>`;
const card = (icon, title, sub, body, cls) => `<div class="card ${cls || ''}"><h2><span class="tile">${svg(icon)}</span><span>${title}${sub ? `<small class="hsub">${sub}</small>` : ''}</span></h2>${body}</div>`;
const tile = ic => `<span class="tile" style="width:34px;height:34px;border-radius:10px">${svg(ic)}</span>`;
const ICO2 = { shield: '<path d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z"/>', users: '<circle cx="9" cy="9" r="3"/><circle cx="17" cy="10" r="2.4"/><path d="M3 19c0-3.3 2.7-5.4 6-5.4s6 2.1 6 5.4M15.5 14c3 0 5.5 1.7 5.5 4.6"/>', trophy: '<path d="M8 4h8v5a4 4 0 0 1-8 0zM8 6H5v1a3 3 0 0 0 3 3M16 6h3v1a3 3 0 0 1-3 3M12 13v4M8 20h8"/>', mail: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>', target: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/>', bank: '<path d="M3 9l9-5 9 5M5 9v9M9.5 9v9M14.5 9v9M19 9v9M3 20h18"/>', eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>', star: ICO.star, home: '<path d="M4 11l8-7 8 7v9H4z"/>' };
const ico2 = n => `<svg viewBox="0 0 24 24">${ICO2[n]}</svg>`;
function aff(title, sub, icon, bigTitle, bigText, btn, listTitle, list) {
  return head('build', title, sub) + `<div class="aff">
    <div class="card side"><small>Général</small><div class="nv on">${ico2('home')}Accueil</div></div>
    <div class="card mid"><h2>${title}</h2><p class="mut">Vous n'en avez pas encore</p><div class="ctr"><span class="tile">${ico2(icon)}</span><h3>${bigTitle}</h3><p>${bigText}</p>${btn ? `<button class="btn a">${btn}</button>` : ''}</div></div>
    <div class="card rt"><h2>${listTitle}</h2><div class="rows">${list.map(l => `<div class="row"><span class="tile" style="width:34px;height:34px;border-radius:10px">${ico2(l[0])}</span><span style="display:flex;flex-direction:column;gap:2px">${l[1]}<small class="mut">${l[2]}</small></span></div>`).join('')}</div></div></div>`;
}

const ICO3 = ICO2; Object.assign(ICO, ICO2);
const pct = (a, b) => b > 0 ? Math.max(0, Math.min(100, a / b * 100)) : 0;
const bar = p => `<div class="pbar"><i style="width:${p}%"></i></div>`;

const SETTINGS = {
  general: [
    { sec: 'Compte' },
    { id: 'docs', l: 'Documents officiels', d: 'Carte d\'identité, permis de conduire et permis de port d\'armes. « Montrer » les présente à la personne la plus proche.', acts: [['Carte — regarder', 'doc', { mode: 'look', kind: '' }], ['Carte — montrer', 'doc', { mode: 'show', kind: '' }], ['Permis — regarder', 'doc', { mode: 'look', kind: 'driver' }], ['Permis — montrer', 'doc', { mode: 'show', kind: 'driver' }], ['Armes — regarder', 'doc', { mode: 'look', kind: 'weapon' }], ['Armes — montrer', 'doc', { mode: 'show', kind: 'weapon' }]] },
    { id: 'vip', l: 'Espace VIP', d: 'Avantages de votre statut et récompense quotidienne.', vip: true },
    { id: 'ent', l: 'Statut des entreprises', d: 'En ligne = au moins un employé en service.', ent: true },
    { sec: 'Serveur' },
    { id: 'keys', l: 'Touches du serveur', d: 'Les raccourcis clavier du serveur.', keys: true },
    { id: 'cmds', l: 'Commandes du serveur', d: 'Cliquez sur une commande pour l\'exécuter.', cmds: true },
    { id: 'tuto', l: 'Revoir le tutoriel', d: 'Relance le tutoriel d\'arrivée.', acts: [['Lancer', 'run', { cmd: 'tutoriel' }]] },
    { id: 'discord', l: 'Serveur Discord', d: 'Copie le lien d\'invitation du serveur.', acts: [['Copier le lien', 'discord', {}]] },
  ],
  affichage: [],
  son: [],
};

function settingsFor(tab, d) {
  const out = [], base = SETTINGS[tab] || [], dyn = ((d.cfg || []).filter(x => x.tab === tab));
  let cs = ''; base.forEach(x => { if (x.sec) cs = x.sec; else x.grp = cs; out.push(x); });
  let g = null;
  dyn.forEach(x => { if (x.grp !== g) { g = x.grp; out.push({ sec: g }); } out.push(Object.assign({ dyn: true, d: x.d }, x)); });
  return out;
}
function detail(it, d) {
  if (!it) return '';
  if (it.dyn) {
    let ctl = '';
    if (it.off) ctl = '<p class="mut">Indisponible pour le moment.</p>';
    else if (it.type === 'toggle') ctl = `<div class="acts"><button class="btn ${it.v ? 'a' : 'w'}" data-cfg="${it.id}|${it.v ? 0 : 1}|t">${it.v ? 'Activé — désactiver' : 'Désactivé — activer'}</button></div>`;
    else if (it.type === 'choice') ctl = `<div class="acts">${it.o.map(o => `<button class="btn ${it.act ? 'w' : (o.v === it.v ? 'a' : 'w')}" data-cfg="${it.id}|${o.v}|c">${esc(o.l)}</button>`).join('')}</div>`;
    else ctl = `<div class="acts"><button class="btn a" data-cfg="${it.id}|1|b">${esc(it.b || 'Lancer')}</button></div>`;
    return `<small class="mut">Réglages · ${esc(it.grp || '')}</small><h3>${esc(it.l)}</h3><p class="dsc">${esc(it.d || '')}</p>${ctl}<div class="foot">${svg('user')}Réglage de votre personnage</div>`;
  }
  let body = '';
  if (it.acts) body = `<div class="acts">${it.acts.map((a, i) => `<button class="btn " data-act="${i}">${a[0]}</button>`).join('')}</div>`;
  if (it.vip) { const v = d.vip; if (!v) body = '<p class="mut">L\'espace VIP n\'est pas disponible.</p>'; else { const c = v.current || v.tier || {}; body = `<div class="rows"><div class="row">${esc(c.label || c.name || 'Statut')}</div>${v.canClaim !== undefined ? `<div class="row">Récompense quotidienne<span class="m">${v.canClaim ? 'Disponible' : 'Déjà récupérée'}</span>${v.canClaim ? '<button class="btn a" data-vip="1">Récupérer</button>' : ''}</div>` : ''}${c.salaryMult ? `<div class="row">Salaire<span class="v">x${esc(c.salaryMult)}</span></div>` : ''}${v.chest !== false ? '<div class="row">Coffre VIP<button class="btn a" data-vipchest="1">Ouvrir</button></div>' : ''}${c.maxWeight ? `<div class="row">Poids d\'inventaire<span class="v">${esc(c.maxWeight)} kg</span></div>` : ''}</div>`; } }
  if (it.ent) body = `<div class="rows">${(d.status || []).map(j => `<div class="row"><span class="dot ${j.online ? '' : 'off'}"></span>${esc(j.label)}<span class="m">${j.online ? esc(j.count) + ' en service' : 'Hors service'}</span></div>`).join('') || '<p class="mut">Aucune entreprise.</p>'}</div>`;
  if (it.keys) body = `<div class="rows">${(d.keys || []).map(x => `<div class="row">${esc(x[0])}<span class="m"><span class="kbd">${esc(String(x[1]).toUpperCase())}</span></span></div>`).join('') || '<p class="mut">Aucune touche.</p>'}</div>`;
  if (it.cmds) body = `<div class="rows">${(d.cmds || []).map(x => `<div class="row click" data-run="${esc(x[0])}">${esc(x[1])}<span class="m"><span class="kbd">/${esc(x[0])}</span></span></div>`).join('') || '<p class="mut">Aucune commande.</p>'}</div>`;
  return `<small class="mut">Réglages · ${it.grp || ''}</small><h3>${it.l}</h3><p class="dsc">${it.d}</p>${body}<div class="foot">${svg('user')}Réglage de votre personnage</div>`;
}

const PAGES = {
  accueil(d) {
    const bills = d.bills || [], owe = bills.reduce((a, b) => a + (Number(b.amount) || 0), 0), x = d.xp, v = (d.vehicles || [])[0];
    return head('user', `Bonjour, ${esc(d.first)}`, `${esc(d.name)} · ${esc(d.job)}${d.grade ? ' · ' + esc(d.grade) : ''}`, [['ID personnage', d.sid], ['Liquide', fmt(d.cash) + ' $'], ['Banque', fmt(d.bank) + ' $']]) + `<div class="grid">
      ${card('wallet', 'Portefeuille', 'Votre argent', `<div class="three"><div><small>Liquide</small><b>${fmt(d.cash)} $</b></div><div><small>Banque</small><b>${fmt(d.bank)} $</b></div><div><small>Argent sale</small><b>${fmt(d.black)} $</b></div></div>`, 'c8')}
      ${card('medal', 'Niveau', x ? `${fmt(x.xp)} XP` : 'Indisponible', x ? `<div class="big">Niveau ${x.level}</div>${bar(pct(x.xp - x.floor, (x.nextXp || x.xp + 1) - x.floor))}<div class="mut" style="margin-top:8px">${x.nextXp ? fmt(x.nextXp - x.xp) + ' XP avant le niveau ' + (x.level + 1) : 'Niveau maximum'}</div>` : '', 'c4')}
      ${card('medal', 'Quêtes du jour', '', empty('Aucune quête', 'Les quêtes du jour arriveront ici.', 'medal'), 'c4')}
      ${card('car', 'Mes véhicules', `${(d.vehicles || []).length} véhicule(s)`, v ? `<div class="vh"><b>${esc(v.label)}</b><span class="mut">${esc(v.plate)}</span><span class="tag">${v.stored ? 'Au garage' : 'Sorti'}</span></div><div style="margin-top:14px"><button class="btn w" data-go="vehicules">Tout voir</button></div>` : empty('Aucun véhicule', '', 'car'), 'c4')}
      ${card('file', 'Factures', bills.length ? bills.length + ' à régler' : 'Aucune facture à régler', bills.length ? `<div class="big">${fmt(owe)} $</div><div style="margin-top:14px"><button class="btn w" data-go="factures">Voir les factures</button></div>` : empty('Aucune facture à régler', 'Les factures des entreprises et de l\'État arriveront ici.'), 'c4')}
    </div>`;
  },
  quetes(d) {
    const st = d.state || {}, all = st.quests || [], f = S.qf || 'daily', list = all.filter(q => q.kind === f);
    const ready = all.filter(q => q.progress >= q.count && !q.claimed), dn = k => all.filter(q => q.kind === k && q.claimed || (q.kind === k && q.progress >= q.count)).length, tt = k => all.filter(q => q.kind === k).length;
    const row = q => `<div class="quest"><div><b>${esc(q.label)}</b><span class="mut">${esc(q.desc)}</span><div class="qb">${bar(pct(q.progress, q.count))}<em>${q.progress} / ${q.count}</em><span class="mut">${fmt(q.money)} $</span></div></div>${q.claimed ? '<span class="tag">Réclamée</span>' : q.progress >= q.count ? `<button class="btn a" data-claim="${q.id}">Réclamer</button>` : ''}</div>`;
    const tab = (id, l) => `<button data-qf="${id}" class="${f === id ? 'on' : ''}">${l}<i>${tt(id)}</i></button>`;
    return head('medal', 'Quêtes', 'Journalières et permanentes', [['À réclamer', ready.length], ['Journalières', dn('daily') + ' / ' + tt('daily')], ['Permanentes', dn('perm') + ' / ' + tt('perm')]]) + `<div class="grid">
      ${card('medal', 'Prêtes à réclamer', ready.length ? ready.length + ' récompense(s)' : 'Rien à réclamer pour le moment', ready.length ? `<div class="rows">${ready.map(q => `<div class="row">${esc(q.label)}<span class="m">${fmt(q.money)} $</span><button class="btn a" data-claim="${q.id}">Réclamer</button></div>`).join('')}</div>` : empty('Rien à réclamer', 'Terminez une quête pour réclamer sa récompense ici.', 'medal'), 'c4')}
      <div class="card c8"><h2><span class="seg">${tab('daily', 'Journalières')}${tab('perm', 'Permanentes')}</span></h2><div class="qgrid">${list.map(row).join('') || empty('Aucune quête', '', 'medal')}</div></div></div>`;
  },
  interim(d) {
    const x = d.xp, st = d.state || {}, b = st.board || [];
    if (!x) return head('wrench', 'Métiers d\'intérim', 'Votre progression') + card('wrench', 'Progression', '', empty('Indisponible', 'Le système de niveaux n\'est pas démarré.', 'wrench'), 'c12');
    const p = pct(x.xp - x.floor, (x.nextXp || x.xp + 1) - x.floor);
    return head('wrench', 'Progression', 'Votre niveau, vos gains d\'XP et le classement', [['Niveau', x.level], ['XP', fmt(x.xp)], ['Rang', st.rank ? '#' + st.rank : '—']]) + `<div class="grid">
      <div class="card c4"><h2><span class="tile">${svg('medal')}</span><span>Niveau ${x.level}<small class="hsub">${x.nextXp ? fmt(x.xp) + ' / ' + fmt(x.nextXp) + ' XP' : 'Niveau maximum'}</small></span></h2><div class="big">${Math.round(p)} %</div>${bar(p)}<p class="mut" style="margin:10px 0 18px">${x.nextXp ? 'Encore ' + fmt(x.nextXp - x.xp) + ' XP pour le niveau ' + (x.level + 1) + '.' : ''}</p><h2 style="margin-top:6px"><span>Ce qui rapporte de l'XP</span></h2><div class="rows">${(x.actions || []).slice(0, 7).map(a => `<div class="row">${esc(a.label)}<span class="m">${esc(a.txt)}</span></div>`).join('')}</div></div>
      <div class="card c8"><h2><span class="tile">${svg('medal')}</span><span>Classement<small class="hsub">Les joueurs les plus expérimentés</small></span></h2><div class="rows">${b.map(r => `<div class="row"><b style="width:26px">${r.rank}</b>${esc(r.name)}<span class="m">${fmt(r.xp)} XP</span></div>`).join('') || '<p class="mut">Aucun joueur classé.</p>'}</div></div></div>`;
  },
  factures(d) {
    const b = d.bills || [], tot = b.reduce((a, x) => a + (Number(x.amount) || 0), 0);
    return head('file', 'Factures', 'Les factures des entreprises et des services de l\'État', [['Solde à régler', fmt(tot) + ' $'], ['À régler', b.length]]) + `<div class="grid">
      ${card('wallet', 'Solde à régler', `${b.length} facture(s)`, `<div class="big" style="font-size:54px">${fmt(tot)} $</div><p class="mut" style="margin-top:8px">${b.length ? '' : 'Vous n\'avez aucune facture à régler.'}</p>`, 'c4')}
      ${card('file', 'Registre des paiements', 'Du plus récent au plus ancien', b.length ? `<div class="rows">${b.map(x => `<div class="row"><span>${esc(x.label)}</span><span class="v">${fmt(x.amount)} $</span><button class="btn a" data-pay="${esc(x.id)}">Payer</button></div>`).join('')}</div>` : empty('Aucune facture à régler', 'Les factures des entreprises et de l\'État arriveront ici.'), 'c8')}</div>`;
  },
  vehicules(d) {
    const all = d.vehicles || [], list = all.filter(v => S.vf === 'all' || (S.vf === 'out' ? !v.stored : v.stored));
    const f = (id, l, n) => `<button data-vf="${id}" class="${S.vf === id ? 'on' : ''}">${l}<i>${n}</i></button>`;
    return head('car', 'Véhicules', 'Vos véhicules, leur état et leurs clés', [['Véhicules', all.length], ['Sortis', all.filter(v => !v.stored).length], ['Rangés', all.filter(v => v.stored).length]]) +
      `<div class="card c12"><h2><span class="tile">${svg('car')}</span><span>Garage<small class="hsub">${all.length} véhicule(s)</small></span><span class="seg">${f('all', 'Tous', all.length)}${f('out', 'Sortis', all.filter(v => !v.stored).length)}${f('in', 'Au garage', all.filter(v => v.stored).length)}</span></h2>` +
      (list.length ? `<div class="vgrid">${list.map(v => `<div class="vcard"><div class="vimg">${svg('car')}</div><b>${esc(v.label)}</b><span class="mut">${esc(v.plate)} · ${v.stored ? 'Au garage' : 'Sorti'}</span></div>`).join('')}</div>` : empty('Aucun véhicule', 'Vos véhicules apparaîtront ici.', 'car')) + '</div>';
  },
  proprietes(d) {
    const st = d.state || {}, all = st.props || [], mine = all.filter(p => p.mode), free = all.filter(p => !p.mode && !p.taken);
    const own = p => `<div class="row"><span style="display:flex;flex-direction:column;gap:2px">${esc(p.label)}<small class="mut">${esc(p.zone)} · ${p.mode === 'buy' ? 'Acheté' : 'En location'}</small></span><span class="m"></span><button class="btn w" data-gps="${p.x},${p.y}">Localiser</button></div>`;
    const sale = p => `<div class="row"><span style="display:flex;flex-direction:column;gap:2px">${esc(p.label)}<small class="mut">${esc(p.zone)} · ${fmt(p.price)} $ ou ${fmt(p.rent)} $ / semaine</small></span><span class="m"></span><button class="btn w" data-prop="${p.id}|rent">Louer</button><button class="btn a" data-prop="${p.id}|buy">Acheter</button></div>`;
    return head('build', 'Propriétés', 'Vos biens et leur position sur la carte', [['Biens', mine.length], ['En location', mine.filter(p => p.mode === 'rent').length], ['Achetés', mine.filter(p => p.mode === 'buy').length]]) + `<div class="grid">
      ${card('build', 'Mes biens', mine.length + ' bien(s)', mine.length ? `<div class="rows">${mine.map(own).join('')}</div>` : empty('Vous ne possédez aucun bien', 'Vos logements, achetés ou loués, apparaîtront ici avec leur position.', 'build'), 'c6')}
      ${card('build', 'Disponibles', 'Payés depuis votre compte en banque', free.length ? `<div class="rows">${free.map(sale).join('')}</div>` : empty('Aucun bien disponible', '', 'build'), 'c6')}</div>`;
  },
  animaux(d) {
    const st = d.state || {}, pets = st.pets || [], slots = st.petSlots || 5, kinds = st.petKinds || [];
    const pet = p => `<div class="row pet"><span style="display:flex;flex-direction:column;gap:5px;min-width:200px"><b>${esc(p.name)}</b><small class="mut">${esc(p.label)}</small></span><span class="pv">Faim ${p.hunger} %${bar(p.hunger)}</span><span class="pv">Santé ${p.health} %${bar(p.health)}</span><span class="m"></span><button class="btn w" data-pet="feed|${p.id}">Nourrir (${st.feed} $)</button><button class="btn w" data-pet="heal|${p.id}">Soigner (${st.heal} $)</button><button class="btn a" data-pet="call|${p.id}|${p.model}">Appeler / rappeler</button></div>`;
    const free = '<div class="row slot-free">+ <b>Emplacement libre</b><span class="mut">Adoptez un compagnon ci-dessous</span></div>';
    const adopt = `<div class="adopt"><select id="petKind">${kinds.map(k => `<option value="${k.id}">${esc(k.label)} — ${fmt(k.price)} $</option>`).join('')}</select><input id="petName" maxlength="20" placeholder="Nom de l'animal"><button class="btn a" data-pet="adopt">Adopter</button><button class="btn w" data-gps="${(st.shop || {}).x},${(st.shop || {}).y}">Localiser l'animalerie</button></div>`;
    return head('paw', 'Animaux', 'Vos compagnons, leurs besoins et leurs soins', [['Compagnons', pets.length + ' / ' + slots]]) + `<div class="card c12"><h2><span class="tile">${svg('paw')}</span><span>Compagnons<small class="hsub">${pets.length} / ${slots} emplacements · un seul compagnon peut vous accompagner à la fois</small></span></h2><div class="rows">${pets.map(pet).join('')}${Array(Math.max(0, slots - pets.length)).fill(free).join('')}</div>${pets.length < slots ? adopt : ''}</div>`;
  },
  reglages(d) {
    const list = settingsFor(S.sub, d), items = list.filter(x => !x.sec); S.sel = Math.max(0, Math.min(S.sel, items.length - 1));
    let n = -1;
    const w = it => it.type === 'toggle' ? `<span class="sw ${it.v ? 'on' : ''}"></span>` : it.type === 'choice' ? `<span class="m">${esc((it.o.find(o => o.v === it.v) || {}).l || '')}</span>` : '<span class="chev">›</span>';
    const rows = list.map(x => { if (x.sec) return `<small class="sec">${x.sec}</small>`; n++; return `<div class="srow ${n === S.sel ? 'on' : ''} ${x.off ? 'dis' : ''}" data-sel="${n}">${esc(x.l)}${x.dyn ? w(x) : '<span class="chev">›</span>'}</div>`; }).join('');
    const subs = [['general', 'Général'], ['affichage', 'Affichage'], ['son', 'Son']];
    return `<div class="head2"><h1>Réglages</h1><p>Vos réglages, rangés par thème</p></div><div class="subtabs">${subs.map(s => `<button data-sub="${s[0]}" class="${S.sub === s[0] ? 'on' : ''}">${s[1]}</button>`).join('')}</div>
      <div class="split"><div class="card list">${rows}</div><div class="card detail">${detail(items[S.sel], d)}</div></div>`;
  },
  journal() { return `<div class="head2"><h1>Journal hors ligne</h1><p>Ce qui s'est passé pendant votre absence</p></div><div class="card c12 tall">${empty('Aucun événement en votre absence', 'Ce qui se passe pendant que vous êtes hors ligne s\'affichera ici.', 'mail')}</div>`; },
  sanctions() { return `<div class="head2"><h1>Sanctions</h1><p>Les sanctions de votre compte</p></div><div class="card c12 tall">${empty('Aucune sanction', 'Votre casier est vierge.', 'shield2')}</div>`; },
  organisation() { return aff('Organisation', 'Organisation, aucune affiliation', 'shield', 'Aucune organisation', 'Les organisations recrutent directement en jeu : un membre qui en a le droit vous propose de rejoindre la sienne.', '', 'Ce qu\'une organisation apporte', [['target', 'Des missions illégales', 'Contrats clandestins et activités réservées aux organisations.'], ['trophy', 'Des paliers et un classement', 'De Petite frappe à Organisation / Cartel : chaque tranche ouvre plus de membres, une autre drogue et de plus gros braquages.'], ['bank', 'Des business illégaux', 'Des installations illégales à revendiquer et à défendre.'], ['mail', 'Le Dark Chat', 'Un canal anonyme commun à toutes les organisations, sur les laptops des bureaux.']]); },
  groupe() { return aff('Groupe indépendant', 'Groupe indépendant, aucune affiliation', 'users', 'Montez votre groupe', 'Créez un groupe indépendant pour jouer avec vos amis, réaliser diverses activités et bénéficier d\'options comme la fouille.', '+ Créer un groupe indépendant', 'Ce qu\'il vous apporte', [['users', 'Jusqu\'à 8 membres', 'Vos amis rejoignent le groupe et partagent ses activités.'], ['star', 'Des rangs et des permissions', 'Modifier les permissions, Recruter, Promouvoir, Rétrograder, Licencier'], ['trophy', 'Une expérience commune', 'Jusqu\'à 250 000 XP, gagnée par les ventes et les braquages de commerces.'], ['eye', 'Des options comme la fouille', 'Réservées aux membres d\'un groupe.']]); },
  entreprise(d) {
    const l = d.status || [];
    return head('build', 'Entreprise', `Entreprise, ${d.job && d.job !== 'Chômeur' ? esc(d.job) : 'aucune affiliation'}`) + `<div class="aff">
      <div class="card side"><small>Général</small><div class="nv on">${svg('home')}Accueil</div><div class="nv">${svg('mail')}Candidatures</div></div>
      <div class="card mid"><h2>Entreprise</h2><p class="mut">${d.job && d.job !== 'Chômeur' ? esc(d.job) : 'Vous n\'en avez pas encore'}</p><div class="ctr"><span class="tile">${svg('build')}</span><h3>Trouvez un emploi</h3><p>Postulez auprès des entreprises qui recrutent et suivez vos candidatures depuis ce menu.</p></div></div>
      <div class="card rt"><h2>Entreprises qui recrutent</h2><p class="mut">${l.length}</p><div class="rows scroll">${l.map(j => `<div class="row"><span class="dot ${j.online ? '' : 'off'}"></span><span style="display:flex;flex-direction:column;gap:2px">${esc(j.label)}<small class="mut">${j.online ? esc(j.count) + ' en service' : 'Recrutement ouvert'}</small></span><span class="m">›</span></div>`).join('') || '<p class="mut">Aucune entreprise.</p>'}</div></div></div>`;
  },
};
function aff(title, sub, icon, bigTitle, bigText, btn, listTitle, list) {
  return head('build', title, sub) + `<div class="aff">
    <div class="card side"><small>Général</small><div class="nv on">${ico2('home')}Accueil</div></div>
    <div class="card mid"><h2>${title}</h2><p class="mut">Vous n'en avez pas encore</p><div class="ctr"><span class="tile">${ico2(icon)}</span><h3>${bigTitle}</h3><p>${bigText}</p>${btn ? `<button class="btn a">${btn}</button>` : ''}</div></div>
    <div class="card rt"><h2>${listTitle}</h2><div class="rows">${list.map(l => `<div class="row"><span class="tile" style="width:34px;height:34px;border-radius:10px">${ico2(l[0])}</span><span style="display:flex;flex-direction:column;gap:2px">${l[1]}<small class="mut">${l[2]}</small></span></div>`).join('')}</div></div></div>`;
}

function render() {
  const M = MODES[S.mode];
  S.tabs = M.tabs;
  document.body.dataset.mode = S.mode;
  $('#tabs').innerHTML = S.tabs.map(t => `<button data-tab="${t}" class="${t === S.tab ? 'on' : ''}">${NAMES[t] || t}</button>`).join('');
  const b = $('#btnShop'); b.style.display = M.btn ? '' : 'none'; b.querySelector('span').textContent = M.btn;
  document.querySelectorAll('.rail [data-r]').forEach(x => x.classList.toggle('on', (x.dataset.r === 'home' && S.mode === 'main') || (x.dataset.r === 'settings' && S.mode === 'settings')));
  $('#pname').textContent = S.data.name || 'Menu principal'; $('#pav').textContent = ((S.data.name || '?').split(' ').map(w => w[0]).join('').slice(0, 2) || '?').toUpperCase(); $('#pjob').textContent = [S.data.job, S.data.grade].filter(Boolean).join(' · ') || 'Joueur'; $('#navlabel').textContent = { main: 'Menu', settings: 'Réglages', orga: 'Société' }[S.mode];
  $('#page').innerHTML = (PAGES[S.tab] || PAGES.accueil)(S.data);
  $('#hints').innerHTML = S.mode === 'orga' ? '<span><b>Échap</b> Fermer</span>' : '<span><b>↑</b><b>↓</b> Se déplacer</span><span><b>A</b><b>E</b> Onglets</span><span><b>Retour arrière</b> Accueil</span><span><b>Échap</b> Fermer</span>';
}
function go(t) { if (S.tabs.includes(t)) { S.tab = t; render(); $('#page').scrollTop = 0; } }
function setMode(m) { S.mode = m; S.tab = MODES[m].tabs[0]; render(); }

document.addEventListener('click', async e => {
  const t = e.target.closest('[data-tab],[data-go],[data-pay],[data-doc],[data-vip],[data-run],[data-r],[data-vf],[data-sub],[data-sel],[data-act],[data-cfg],[data-vipchest],[data-claim],[data-qf],[data-gps],[data-prop],[data-pet],#btnShop'); if (!t) return;
  if (t.dataset.tab) go(t.dataset.tab);
  else if (t.dataset.go) go(t.dataset.go);
  else if (t.id === 'btnShop') { if (S.mode === 'settings') post('gta'); else post('boutique'); }
  else if (t.dataset.r === 'home') setMode('main');
  else if (t.dataset.r === 'shop') post('boutique');
  else if (t.dataset.r === 'settings') setMode('settings');
  else if (t.dataset.r === 'close') post('close');
  else if (t.dataset.cfg) { const g = t.dataset.cfg.split('|'); const val = g[2] === 't' ? g[1] === '1' : (g[2] === 'b' ? true : +g[1]); S.data.cfg = (await post('cfgSet', { id: g[0], val })) || S.data.cfg; render(); }
  else if (t.dataset.vipchest) post('vipChest');
  else if (t.dataset.claim) { S.data = (await post('claim', { id: t.dataset.claim })) || S.data; render(); }
  else if (t.dataset.qf) { S.qf = t.dataset.qf; render(); }
  else if (t.dataset.gps) { const g = t.dataset.gps.split(','); post('gps', { x: g[0], y: g[1] }); }
  else if (t.dataset.prop) { const g = t.dataset.prop.split('|'); S.data = (await post('propBuy', { id: g[0], mode: g[1] })) || S.data; render(); }
  else if (t.dataset.pet) {
    const g = t.dataset.pet.split('|');
    if (g[0] === 'adopt') S.data = (await post('petAdopt', { kind: $('#petKind').value, name: $('#petName').value })) || S.data;
    else if (g[0] === 'call') post('petSummon', { id: +g[1], model: g[2] });
    else S.data = (await post('petCare', { id: +g[1], what: g[0] })) || S.data;
    render();
  }
  else if (t.dataset.vf) { S.vf = t.dataset.vf; render(); }
  else if (t.dataset.sub) { S.sub = t.dataset.sub; S.sel = 0; render(); }
  else if (t.dataset.sel) { S.sel = +t.dataset.sel; render(); }
  else if (t.dataset.act !== undefined) { const items = SETTINGS[S.sub].filter(x => !x.sec), a = items[S.sel].acts[+t.dataset.act]; post(a[1], a[2]); }
  else if (t.dataset.pay) { S.data = (await post('pay', { id: t.dataset.pay })) || S.data; render(); }
  else if (t.dataset.vip) { S.data = (await post('vipClaim')) || S.data; render(); }
  else if (t.dataset.run) post('run', { cmd: t.dataset.run });
});
document.addEventListener('keydown', e => {
  if ($('#hub').classList.contains('hidden')) return;
  const i = S.tabs.indexOf(S.tab);
  if (e.key === 'Escape') post('close');
  else if (e.key === 'Backspace') { if (S.mode === 'main' && S.tab === 'accueil') post('close'); else if (S.mode === 'main') go('accueil'); else setMode('main'); }
  else if (e.key.toLowerCase() === 'e') go(S.tabs[(i + 1) % S.tabs.length]);
  else if (e.key.toLowerCase() === 'a') go(S.tabs[(i - 1 + S.tabs.length) % S.tabs.length]);
});
window.addEventListener('message', e => {
  const m = e.data;
  if (m.action === 'open') { S.data = m.data || {}; S.mode = m.mode || 'main'; S.tab = MODES[S.mode].tabs[0]; S.sub = 'general'; S.sel = 0; $('#hub').classList.remove('hidden'); render(); }
  else if (m.action === 'close') $('#hub').classList.add('hidden');
  else if (m.action === 'copy') { try { navigator.clipboard.writeText(m.text); } catch (_) {} }
});
