/* ═══════════════════════════════════════════════════════════════════════════════
   PICKAX — THÈME / IDENTITÉ DU SERVEUR
   ───────────────────────────────────────────────────────────────────────────────
   Le réglage se fait dans  pickax_core/config.lua  (AccentColor, ServerName, ServerShortName,
   ServerTagline, ServerDiscord, ServerLogo).  Les valeurs ci-dessous ne sont que des valeurs de
   SECOURS, utilisées si le fichier du core est illisible.

   Dans une page : [data-pk="name|short|tagline|discord"]  → texte remplacé
                   [data-pk-logo]                          → src de l'image remplacé
                   [data-pk-upper]                         → texte en majuscules
   Variables CSS : --pk-accent, --pk-accent-rgb, --pk-accent-light, --pk-accent-dark, --pk-logo (url)
   ═══════════════════════════════════════════════════════════════════════════════ */

window.PICKAX_ACCENT = '#00a4ff';
window.PICKAX_SERVER = { name: 'Bluebay Roleplay', short: 'BLUEBAY', tagline: 'RP sérieux · Free-Access', discord: 'discord.gg/bluebayrp', logo: 'logo_bluebay.png', invColor: '' };

/* ─────────────────────────── ne rien modifier sous cette ligne ─────────────────────────── */
(function () {
  // Style « interface Valorant » commun (valorant.css). Désactiver : window.PICKAX_VALORANT = false (plus haut) ; exclure une ressource : l'ajouter à VALORANT_SKIP.
  try {
    var VALORANT_SKIP = /(pickax_hud1|pickax_hud2|pickax_notify|pickax_compass|pickax_xp|pickax_phone|pickax_carplay|pickax_casino|pickax_minigames|pickax_skillgames|pickax_wheel|pickax_dialog|pickax_boutique|pickax_ui|pma-voice)$/;
    if (window.PICKAX_VALORANT !== false && !VALORANT_SKIP.test(String(location.hostname || ''))) {
      var lk = document.createElement('link'); lk.rel = 'stylesheet'; lk.id = 'pk-valorant'; lk.href = 'https://cfx-nui-pickax_theme/valorant.css';
      (document.head || document.documentElement).appendChild(lk);
    }
  } catch (e) { }
})();
(function () {
  // Barre de défilement commune : fine, sombre, arrondie, sans flèches. Spécificité minimale (:where) : toute barre définie par une page reste prioritaire.
  try {
    var sc = document.createElement('style'); sc.id = 'pk-scroll';
    sc.textContent = ':where(*)::-webkit-scrollbar{width:8px;height:8px;background:transparent}'
      + ':where(*)::-webkit-scrollbar-track{background:rgba(255,255,255,.04);border-radius:8px}'
      + ':where(*)::-webkit-scrollbar-thumb{background:#4a4a4e;border-radius:8px;border:2px solid transparent;background-clip:padding-box}'
      + ':where(*)::-webkit-scrollbar-thumb:hover{background:#6a6a70;border:2px solid transparent;background-clip:padding-box}'
      + ':where(*)::-webkit-scrollbar-button{display:none;width:0;height:0}'
      + ':where(*)::-webkit-scrollbar-corner{background:transparent}';
    (document.head || document.documentElement).appendChild(sc);
  } catch (e) { }
})();
(function () {
  var KEY = 'pickax_theme_v2';
  var BASE = 'https://cfx-nui-pickax_theme/logo/';
  var def = { accent: window.PICKAX_ACCENT, server: window.PICKAX_SERVER };
  var okHex = function (h) { return /^#[0-9a-f]{6}$/i.test(String(h || '')); };

  var logoUrl = function (l) { l = String(l || 'logo.png'); return /^(https?:)?\/\//i.test(l) || /^(data|nui):/i.test(l) ? l : BASE + l.replace(/^\/+/, ''); };

  var fill = function () {
    var S = window.PICKAX_SERVER, root = document;
    var map = { name: S.name, short: S.short, tagline: S.tagline, discord: S.discord };
    [].forEach.call(root.querySelectorAll('[data-pk]'), function (el) {
      var v = map[el.getAttribute('data-pk')];
      if (v == null) return;
      el.textContent = el.hasAttribute('data-pk-upper') ? String(v).toUpperCase() : v;
    });
    [].forEach.call(root.querySelectorAll('[data-pk-logo]'), function (el) { el.setAttribute('src', window.PICKAX_LOGO); });
    [].forEach.call(root.querySelectorAll('[data-pk-title]'), function (el) { el.setAttribute('title', S.name); });
    // bannière du menu F5 réglée depuis le panel web (lien https) ; sinon l'image d'origine reste
    [].forEach.call(root.querySelectorAll('[data-pk-banner]'), function (el) { if (/^https:\/\//i.test(String(S.menuBanner || ''))) el.setAttribute('src', S.menuBanner); });
  };

  var apply = function (hex, server) {
    var rgb = [1, 3, 5].map(function (i) { return parseInt(hex.slice(i, i + 2), 16); });
    var mix = function (to, t) {
      return '#' + rgb.map(function (v) { var n = Math.round(v + (to - v) * t); return (n < 16 ? '0' : '') + n.toString(16); }).join('');
    };
    window.PICKAX_ACCENT = hex;
    window.PICKAX_ACCENT_RGB = rgb.join(',');
    window.PICKAX_ACCENT_LIGHT = mix(255, 0.14);
    window.PICKAX_ACCENT_DARK = mix(0, 0.28);
    window.PICKAX_SERVER = server;
    window.PICKAX_LOGO = logoUrl(server.logo);
    window.PICKAX_INV_COLOR = okHex(server.invColor) ? server.invColor : hex;     // couleur de l'inventaire (InventoryColor, sinon AccentColor)
    var s = document.documentElement.style;
    s.setProperty('--pk-accent', hex);
    s.setProperty('--pk-accent-rgb', window.PICKAX_ACCENT_RGB);
    s.setProperty('--pk-accent-light', window.PICKAX_ACCENT_LIGHT);
    s.setProperty('--pk-accent-dark', window.PICKAX_ACCENT_DARK);
    s.setProperty('--pk-logo', 'url("' + window.PICKAX_LOGO + '")');
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', fill); else fill();
  };

  // ── Style des interfaces : un seul thème, le style « ancien » (d'origine) pour tous les HUD, menus, builders et inventaire.
  // Les anciens thèmes « arcade » et « piñata » ont été retirés (plus de arcade.css, hx.css ni pinata.css).
  window.PICKAX_DESIGN = 'ancien';

  var cached = null;
  try { cached = JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) {}
  var cur = (cached && okHex(cached.accent) && cached.server) ? cached : def;
  apply(cur.accent, cur.server);                                   // immédiat : dernières valeurs connues (ou secours)

  // Applique des valeurs lues (et les mémorise pour les ouvertures suivantes)
  var finish = function (hex, server) {
    hex = hex.toLowerCase();
    var next = JSON.stringify({ accent: hex, server: server });
    try { localStorage.setItem(KEY, next); } catch (e) {}
    if (next !== JSON.stringify({ accent: window.PICKAX_ACCENT.toLowerCase(), server: window.PICKAX_SERVER })) {
      apply(hex, server);
      window.dispatchEvent(new Event('pickax-theme'));
    }
  };

  // Lecture de pickax_core/config.lua (source de secours)
  var fromConfig = function () {
    fetch('https://cfx-nui-pickax_core/config.lua').then(function (r) { return r.ok ? r.text() : ''; }).then(function (t) {
      t = String(t || '').replace(/--[^\n]*/g, '');
      var get = function (k, d) {
        var m = t.match(new RegExp('[\\s,{]' + k + "\\s*=\\s*(?:'([^'\\n]*)'|\"([^\"\\n]*)\")"));
        var v = m && (m[1] != null ? m[1] : m[2]);
        return v ? v : d;
      };
      var hex = get('AccentColor', ''); if (!okHex(hex)) return;
      finish(hex, {
        name: get('ServerName', def.server.name), short: get('ServerShortName', def.server.short),
        tagline: get('ServerTagline', def.server.tagline), discord: get('ServerDiscord', def.server.discord).replace(/^https?:\/\//i, ''),
        logo: get('ServerLogo', def.server.logo), invColor: get('InventoryColor', ''), menuBanner: get('ServerMenuBanner', '')
      });
    }).catch(function () {});
  };

  // 1) thème modifié depuis les outils de la base ou le panel web : pickax_basetools/theme_live.json (écrit dans sa propre ressource, toujours autorisé)
  // 2) ancien emplacement pickax_theme/theme_live.json  3) pickax_core/config.lua
  var tryLive = function (url, next) {
    fetch(url + '?t=' + Date.now()).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; }).then(function (j) {
      if (j && okHex(j.accent) && j.server && typeof j.server === 'object') finish(j.accent, j.server, j.design); else next();
    });
  };
  try {
    tryLive('https://cfx-nui-pickax_basetools/theme_live.json', function () { tryLive('https://cfx-nui-pickax_theme/theme_live.json', fromConfig); });
  } catch (e) { fromConfig(); }
})();

// ── Mode performance : coupe ombres, lueurs, flous et animations en boucle (gain de FPS sur les PC faibles) ──
// État fourni par pickax_settings (NUI callback « getPerf ») : lu au chargement puis toutes les 8 s tant que la page est visible (1 requête locale, négligeable).
(function () {
  var st = null, on = false;
  var apply = function (v) {
    if (v === on) return;
    on = v;
    if (v) {
      if (!st) {
        st = document.createElement('style');
        st.id = 'pk-perf';
        st.textContent = '*,*::before,*::after{animation:none!important;transition:none!important;box-shadow:none!important;text-shadow:none!important;filter:none!important;backdrop-filter:none!important;-webkit-backdrop-filter:none!important;will-change:auto!important}';
      }
      (document.head || document.documentElement).appendChild(st);
    } else if (st && st.parentNode) st.parentNode.removeChild(st);
  };
  var poll = function () {
    if (document.hidden) return;
    fetch('https://pickax_settings/getPerf', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' })
      .then(function (r) { return r.json(); }).then(function (j) { apply(!!(j && j.perf)); }).catch(function () {});
  };
  window.addEventListener('message', function (e) { if (e.data && e.data.pickaxPerf !== undefined) apply(!!e.data.pickaxPerf); });
  poll();
  setInterval(poll, 8000);
})();

// ── Forme des interfaces choisie par le joueur (menu F5 → Préférences → Apparence → « Toutes les interfaces ») ──
// pickax_ui répond à « getShape » : rayons des boutons, onglets, cartes, champs et du cadre (-1 = défaut du style) + remplissage des boutons principaux.
(function () {
  if (/pickax_ui$/.test(String(location.hostname || ''))) return;   // la fenêtre du menu F5 a ses propres réglages
  var st = null, last = '';
  var rule = function (sel, v, cap) { if (typeof v !== 'number' || v < 0) return ''; v = cap ? Math.min(v, cap) : v; return sel + '{border-radius:' + v + 'px!important}'; };
  var build = function (s) {
    var css = '';
    css += rule('button,.btn,[role=button]', s.btn);
    css += rule('.seg,.seg button,.seg button::before,.hx-tab,.hx-tab::before,.nav-item,.tabs button', s.tab);
    css += rule('.card,.gx-card,.gx-tile,.gx-hero,.jm-tile,.jm-ic,.item,.stat,.cart,.tpl,.pt,.irow,.cline,.cat-row,.paybtn,.gx-stats4>div,.gx-bal>div,.tile,.vchip', s.card, 28);
    css += rule('.shell,.panel,.gx,.jm,#confirm .box,.modal-box', s.frame, 28);
    css += rule('input:not([type=range]):not([type=checkbox]):not([type=radio]):not([type=color]),select,textarea,.gx-search', s.field, 24);
    if (s.fill === 'outline') css += 'button.primary,.jm-duty.on{background:transparent!important;color:var(--accent,#fff)!important;border:1.5px solid var(--accent,#fff)!important;box-shadow:none!important}';
    if (s.fill === 'glow') css += 'button.primary,.jm-duty.on{box-shadow:0 0 22px rgba(var(--accent-rgb,255,255,255),.7),0 0 4px rgba(var(--accent-rgb,255,255,255),.9)!important}';
    return css;
  };
  var apply = function (s) {
    var css = s ? build(s) : '';
    if (css === last) return;
    last = css;
    if (!css) { if (st && st.parentNode) st.parentNode.removeChild(st); return; }
    if (!st) { st = document.createElement('style'); st.id = 'pk-shape'; }
    st.textContent = css;
    if (!st.parentNode) (document.head || document.documentElement).appendChild(st);
  };
  var poll = function () {
    if (document.hidden) return;
    fetch('https://pickax_ui/getShape', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' })
      .then(function (r) { return r.json(); }).then(apply).catch(function () {});
  };
  poll();
  setInterval(poll, 4000);
})();
