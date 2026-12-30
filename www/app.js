(function () {
'use strict';
const L = window.Ludo, $ = (s, r) => (r || document).querySelector(s), $$ = (s, r) => [...(r || document).querySelectorAll(s)];
const app = $('#app'), sheetEl = $('#sheet');
const esc = s => String(s).replace(/[&<>"']/g, c => '&#' + c.charCodeAt(0) + ';');
const sleep = ms => new Promise(r => setTimeout(r, ms));
const parse = v => { try { return v == null || v === '' ? null : JSON.parse(v); } catch (e) { return null; } };
const store = {
  get(k, d) {
    let v = null;
    if (window.JK && JK.load) try { v = parse(JK.load(k)); } catch (e) {}
    if (v == null) try { v = parse(localStorage.getItem('jkl.' + k)); } catch (e) {}
    return v == null ? d : v;
  },
  set(k, v) {
    const j = v == null ? '' : JSON.stringify(v);
    if (window.JK && JK.save) try { JK.save(k, j); } catch (e) {}
    try { j ? localStorage.setItem('jkl.' + k, j) : localStorage.removeItem('jkl.' + k); } catch (e) {}
  }
};
const pref = Object.assign({ lang: 'en', fest: true, sound: true, music: true, mute: false, vib: true, name: '', colour: 0, level: 'master', n: 4, mode: 'orig', cr: {}, names: [], seats: null, speed: 'normal', fx: 'full', bt: 0, marks: false, chat: true, av: '', avs: [], tpl: [], rchat: 1, blk: [], dz: 0, glow: true, seen: [], em: [], voice: true, rep: true }, store.get('pref', {}));
// chat: 1 all messages, 2 ready messages only, 0 off; rchat: the same for the rooms this player makes
pref.chat = [0, 1, 2].includes(pref.chat) ? pref.chat : pref.chat === false ? 0 : 1; if (![0, 1, 2].includes(pref.rchat)) pref.rchat = 1; if (!Array.isArray(pref.blk)) pref.blk = []; if (!Array.isArray(pref.seen)) pref.seen = []; if (![0, 1, 2, 3].includes(pref.dz)) pref.dz = 0;
if (!Array.isArray(pref.seats) || pref.seats.length !== 4) pref.seats = [{ t: 'human' }, { t: 'human' }, { t: 'human' }, { t: 'human' }].map(x => ({ t: x.t, lv: 'master' }));
if (!pref.v2) { pref.v2 = 1; pref.level = 'master'; pref.seats.forEach(x => { x.lv = 'master'; }); }
const savePref = () => store.set('pref', pref);
if (!Avatar.ok(pref.av)) { pref.av = Math.floor(Math.random() * Avatar.N) + '.' + Math.floor(Math.random() * Avatar.BG.length) + '.0'; savePref(); }
const AVD = ['0.2.0', '1.5.0', '6.0.0', '19.3.0'], seatAv = i => Avatar.ok(pref.avs[i]) || AVD[i];
const looks = () => { document.documentElement.lang = pref.lang; document.body.classList.toggle('marks', !!pref.marks); };
const NL = () => ({ gu: 1, hi: 2 })[pref.lang] || 0;
const t = k => (STR[pref.lang] || STR.en)[k] || STR.en[k] || k;
let pid = store.get('pid'); if (!pid) { pid = Math.random().toString(36).slice(2, 12); store.set('pid', pid); }
const clean = (s, n) => String(s == null ? '' : s).replace(/[\u0000-\u001f]/g, '').trim().slice(0, n || 14);
const custom = r => !!r && Object.keys(r).some(k => r[k]);
function die() { const a = new Uint8Array(1); do crypto.getRandomValues(a); while (a[0] >= 252); return a[0] % 6 + 1; }
/* always a fair roll; only the custom rule "six at the start" steps in, when a player has waited that long with every token in the yard */
function cast() {
  if (G.eng.rules.two) return [die(), die()];
  const n = G.eng.rules.soon, s = L.actor(G.eng);
  return n && num0((G.eng.dry || {})[L.cur(G.eng)]) >= n - 1 && G.eng.tokens[s].every(p => p === -1 || p === 56) ? 6 : die();
}
const num0 = x => Number.isFinite(+x) ? Math.max(0, +x) : 0;
/* what every player did so far, kept with the game: km captures by colour, rc rolls, s6 sixes, dry rolls since the last six, tt time of his turns (ms) */
function tally(eng, ev) {
  ['km', 'rc', 's6', 'dry', 'tt'].forEach(k => { if (!eng[k] || typeof eng[k] !== 'object') eng[k] = {}; });
  ev.forEach(e => {
    if (e.k === 'roll') { const six = [e.v, e.w].filter(x => x === 6).length; eng.rc[e.s] = num0(eng.rc[e.s]) + 1; eng.s6[e.s] = num0(eng.s6[e.s]) + six; eng.dry[e.s] = six ? 0 : num0(eng.dry[e.s]) + 1; }
    if (e.k === 'kill' && e.by != null) { const m = eng.km[e.by] = eng.km[e.by] || {}; m[e.s] = num0(m[e.s]) + 1; }
  });
}
const kmOf = (eng, by, of) => num0(((eng.km || {})[by] || {})[of]);

/* ---------- sound ---------- */
const AU = { buf: {}, on: true, takes: {}, last: {} };
(function () {
  const C = window.AudioContext || window.webkitAudioContext; if (!C || !window.SOUNDS) return;
  try { AU.c = new C({ latencyHint: 'interactive' }); } catch (e) { return; }
  const c = AU.c, comp = c.createDynamicsCompressor(); comp.threshold.value = -10; comp.ratio.value = 5; comp.connect(c.destination);
  AU.fx = c.createGain(); AU.fx.connect(comp); AU.out = comp;
  for (const k in SOUNDS) {
    const v = /^(.+)_\d$/.exec(k); if (v) AU.takes[v[1]] = (AU.takes[v[1]] || 0) + 1;
    const b = atob(SOUNDS[k]), u = new Uint8Array(b.length); for (let i = 0; i < b.length; i++) u[i] = b.charCodeAt(i);
    c.decodeAudioData(u.buffer, d => { AU.buf[k] = d; if (k.startsWith('m_')) music(); if (k === 'logo') opening(); }, () => {});
  }
  window.SOUNDS = null;
})();
function audio() { const c = AU.c; if (c && AU.on && c.state !== 'running') c.resume().then(music, () => {}); return c; }
/* the opening sound is in step with the token and the die landing on the board, even if it was ready a moment late */
function opening() {
  const late = performance.now() - window.jkBorn; if (!(late < 900) || !pref.sound || pref.mute || !audio()) return;
  const n = AU.c.createBufferSource(); n.buffer = AU.buf.logo; n.connect(AU.fx); n.start(AU.c.currentTime + Math.max(0, -late) / 1000, Math.max(0, late) / 1000);
}
function snd(k, rate, vol) {
  if (window.__log) __log.push(k);
  const n0 = AU.takes[k];                      // several takes: never the same one twice running
  if (n0) { let v = Math.floor(Math.random() * n0); if (v === AU.last[k]) v = (v + 1) % n0; AU.last[k] = v; k += '_' + v; }
  if (!pref.sound || pref.mute || !AU.on || !AU.buf[k] || !audio()) return;
  const n = AU.c.createBufferSource(), g = AU.c.createGain(); n.buffer = AU.buf[k]; n.playbackRate.value = rate || 1; g.gain.value = vol == null ? 1 : vol;
  n.connect(g).connect(AU.fx); n.start();
}
function tune() {                         // which of the three tunes suits this moment
  if (typeof screen !== 'string' || screen !== 'game' || !G) return 'm_home';
  if (G.eng.rules.mins && !G.eng.over && G.eng.left < 60000) return 'm_race';
  const need = G.eng.rules.quick ? 1 : 4, top = Math.max(...G.eng.seats.filter(p => !G.eng.ranks.includes(p.seat)).map(p => G.eng.tokens[p.seat].reduce((a, x) => a + (x === 56 ? 1 : x > 50 && x < 56 ? .5 : 0), 0)), 0);
  return !G.eng.over && top >= need - 1 && top > 0 ? 'm_race' : 'm_game';
}
AU.duck = z => { if (AU.m) AU.m.g.gain.setTargetAtTime((AU.m.k === 'm_home' ? .24 : AU.m.k === 'm_race' ? .17 : .16) * z, AU.c.currentTime, .12); };      // quieter while somebody speaks
function music() {                        // one tune fades out while the next fades in
  const c = AU.c; if (!c) return;
  const k = pref.music && !pref.mute && AU.on ? tune() : '';
  if (AU.m && AU.m.k === k) return;
  if (k && !AU.buf[k]) return;
  const t = c.currentTime;
  if (AU.m) { const m = AU.m; m.g.gain.cancelScheduledValues(t); m.g.gain.setTargetAtTime(0, t, .3); m.n.stop(t + 1.6); AU.m = null; }
  if (!k) return;
  const n = c.createBufferSource(), g = c.createGain(); n.buffer = AU.buf[k]; n.loop = true; g.gain.value = 0; g.gain.setTargetAtTime(k === 'm_home' ? .24 : k === 'm_race' ? .17 : .16, t + (AU.t ? .25 : 0), .45);
  n.connect(g).connect(AU.out); n.start(); AU.m = { k, n, g }; AU.t = 1;
}
function awake(on) { AU.on = on; if (AU.c) on ? AU.c.resume().then(music, () => {}) : AU.c.suspend(); }
let away = false;                          // a game on this phone waits while the app is not in front
window.jkPause = () => { away = true; save(); awake(false); };
window.jkResume = () => { away = false; awake(true); if (G && local() && !G.eng.over && !G.pz && G.eng.rules.pz !== 9 && sheetEl.hidden && screen === 'game') { G.pz = { by: -1, auto: 1 }; pauseSheet(); } };
const buzz = p => { if (pref.vib && navigator.vibrate) try { navigator.vibrate(p); } catch (e) {} };

/* ---------- drawings ---------- */
let FK = null;                 // festival on now
/* seats clockwise from bottom left: blue, red, green, yellow */
const COL = ['#2572cf', '#dc2f38', '#1c9b55', '#f3b417'], DK = ['#113f7e', '#8f141c', '#0b5a2f', '#a87200'], LT = ['#8dc1ff', '#ff8d8d', '#7be0a5', '#ffe48a'];
const pawn = s => `<svg viewBox="0 0 40 50" aria-hidden="true"><defs><linearGradient id="pg${s}"><stop offset="0" stop-color="${LT[s]}"/><stop offset=".45" stop-color="${COL[s]}"/><stop offset="1" stop-color="${DK[s]}"/></linearGradient></defs><g fill="url(#pg${s})" stroke="${DK[s]}" stroke-width="1.6"><path d="M6 42c0-5 4-6 7-9 3-3 4-8 4-12h6c0 4 1 9 4 12 3 3 7 4 7 9 0 4-6 6-14 6S6 46 6 42z"/><ellipse cx="20" cy="22" rx="8" ry="2.8"/><circle cx="20" cy="12" r="9.5"/></g><ellipse cx="16.5" cy="8.5" rx="3.2" ry="2.4" fill="#fff" opacity=".75"/><g class="mk" fill="#fff" stroke="#1c1c22" stroke-width="1.2" transform="translate(20 38)">${['<circle r="4.6"/>', '<rect x="-4.2" y="-4.2" width="8.4" height="8.4"/>', '<path d="M0-5.2L5 4H-5z"/>', '<path d="M0-5.600L5 0 0 5.600-5 0z"/>'][s]}</g></svg>`;
const ICON = {
  mic: '<svg viewBox="0 0 24 24"><rect x="8.500" y="2.500" width="7" height="12" rx="3.500"/><path d="M5 11.500a7 7 0 0014 0M12 18.500V22"/></svg>',
  smile: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9.500"/><path d="M8 14q4 4.500 8 0M8.500 9v.6M15.500 9v.6"/></svg>',
  lock: '<svg class="lck" viewBox="0 0 24 24"><rect x="5" y="10.500" width="14" height="10" rx="2.500" fill="currentColor"/><path d="M8 10.500V7a4 4 0 018 0v3.500" fill="none" stroke="currentColor" stroke-width="2.400"/></svg>',
  back: '<svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg>',
  pause: '<svg viewBox="0 0 24 24"><path d="M8.500 5v14M15.500 5v14" stroke-width="3.600"/></svg>',
  list: '<svg viewBox="0 0 24 24"><path d="M5 3h14v18H5zM8.500 8h7M8.500 12h7M8.500 16h4"/></svg>',
  next: '<svg viewBox="0 0 24 24"><path d="M5 5l10 7-10 7zM16.500 5H20v14h-3.500z"/></svg>',
  prev: '<svg viewBox="0 0 24 24"><path d="M19 5L9 12l10 7zM7.500 5H4v14h3.500z"/></svg>',
  pen: '<svg viewBox="0 0 24 24"><path d="M4 20l1-5L16 4l4 4L9 19z"/></svg>',
  die: '<svg viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="5"/><g fill="#0b2f33"><circle cx="8" cy="8" r="1.900"/><circle cx="16" cy="8" r="1.900"/><circle cx="12" cy="12" r="1.900"/><circle cx="8" cy="16" r="1.900"/><circle cx="16" cy="16" r="1.900"/></g></svg>',
  again: '<svg viewBox="0 0 24 24"><path d="M20 12a8 8 0 11-2.500-5.800M20 3v5h-5" fill="none" stroke="currentColor" stroke-width="2.600" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  watch: '<svg viewBox="0 0 24 24"><circle cx="12" cy="13" r="8"/><path d="M12 9v4l3 2M9 2h6"/></svg>',
  ok: '<svg viewBox="0 0 24 24"><path d="M5 13l4.500 4.500L19 7.500" fill="none" stroke="currentColor" stroke-width="3.400" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  tapme: '<svg viewBox="0 0 32 40"><path d="M11 3.500a3 3 0 016 0V17l8.500 2.200c2 .6 3.200 2.300 2.900 4.400l-1.200 8.200c-.4 3-2.600 5.200-5.700 5.200h-6.300c-2.200 0-4-1-5.200-2.800L3 24.500c-1.400-2.300 1.200-4.600 3.400-3.200L11 24z" fill="#fff" stroke="#26324A" stroke-width="2.200" stroke-linejoin="round"/></svg>',
  block: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M6 6l12 12"/></svg>',
  chat: '<svg viewBox="0 0 24 24"><path d="M4 4h16v12H11l-5 4v-4H4zM8 8.500h8M8 12h5"/></svg>',
  zoom: '<svg viewBox="0 0 24 24"><path d="M10.500 4a6.500 6.500 0 110 13 6.500 6.500 0 010-13zM15.500 15.500L21 21M10.500 7.500v6M7.500 10.500h6"/></svg>',
  send: '<svg viewBox="0 0 24 24"><path d="M3 3l19 9-19 9 3-9zM6 12h8"/></svg>',
  star: '<svg viewBox="0 0 24 24"><path d="M12 3l2.700 5.900 6.300.7-4.700 4.300 1.300 6.300L12 17l-5.600 3.200 1.300-6.300L3 9.600l6.300-.7z"/></svg>',
  hm: '<svg viewBox="0 0 24 24"><path d="M12 2L1 11.500h3V21h6v-6h4v6h6v-9.500h3z"/></svg>',
  hit: '<svg viewBox="0 0 24 24"><path d="M12 1l2.600 6.400L21 4.600l-2.700 6.300L24 14l-6.300 1.900 1.500 6.600-5.700-3.700L9 24l-1-6.800-6.700.3 4.500-5L1 7.700l6.700.6z"/></svg>',
  snd: '<svg viewBox="0 0 24 24"><path d="M4 9v6h4l5 4V5L8 9zM17 9a4 4 0 010 6"/></svg>', mute: '<svg viewBox="0 0 24 24"><path d="M4 9v6h4l5 4V5L8 9zM17 9.5l5 5M22 9.5l-5 5"/></svg>',
  help: '<svg viewBox="0 0 24 24"><path d="M8.5 9a3.5 3.5 0 117 0c0 2.5-3.5 2.6-3.5 5M12 18.5v.1"/></svg>',
  bot: '<svg viewBox="0 0 24 24"><path d="M11 2h2v3h5a2 2 0 012 2v10a2 2 0 01-2 2H6a2 2 0 01-2-2V7a2 2 0 012-2h5zM8.5 10a1.6 1.6 0 100 3.2 1.6 1.6 0 000-3.2zm7 0a1.6 1.6 0 100 3.2 1.6 1.6 0 000-3.2zM1 10h2v5H1zm20 0h2v5h-2z" fill-rule="evenodd"/></svg>',
  phone: '<svg viewBox="0 0 24 24"><path d="M7 1h10a2 2 0 012 2v18a2 2 0 01-2 2H7a2 2 0 01-2-2V3a2 2 0 012-2zm0 3v14h10V4z" fill-rule="evenodd"/></svg>',
  room: '<svg viewBox="0 0 24 24"><path d="M8 4a4 4 0 110 8 4 4 0 010-8zm8.5 2a3.2 3.2 0 110 6.400 3.200 3.200 0 010-6.400zM1 20c0-4 3-6 7-6s7 2 7 6zm16 0c0-2.200-.7-4-2-5.300 4-.8 8 .8 8 5.300z"/></svg>',
  man: '<svg viewBox="0 0 24 24"><path d="M12 3a4.500 4.500 0 110 9 4.500 4.500 0 010-9zM3 21c0-4.500 4-7 9-7s9 2.500 9 7z"/></svg>',
  no: '<svg viewBox="0 0 24 24"><path d="M6.400 4.300L12 9.900l5.600-5.600 2.100 2.100L14.100 12l5.600 5.600-2.100 2.100L12 14.100l-5.600 5.600-2.100-2.100L9.900 12 4.300 6.400z"/></svg>',
  disk: '<svg viewBox="0 0 24 24"><path d="M4 2h13l5 5v13a2 2 0 01-2 2H4a2 2 0 01-2-2V4a2 2 0 012-2zm3 2v5h9V4zm5 8.500a3.500 3.500 0 100 7 3.500 3.500 0 000-7z" fill-rule="evenodd"/></svg>',
  bin: '<svg viewBox="0 0 24 24"><path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5"/></svg>',
  play: '<svg viewBox="0 0 24 24"><path d="M6 3.500v17l15-8.500z"/></svg>',
  book: '<svg viewBox="0 0 24 24"><path d="M3 4c3-1 6-1 8 .5v16C9 19 6 19 3 20zm18 0c-3-1-6-1-8 .5v16c2-1.500 5-1.500 8-.5z"/></svg>',
  gear: '<svg viewBox="0 0 24 24"><path d="M10 1h4l.6 3 2 1.100 2.900-1 2 3.500-2.300 2v2.300l2.300 2-2 3.500-2.900-1-2 1.100L14 23h-4l-.6-3.500-2-1.100-2.900 1-2-3.500 2.300-2v-2.300l-2.300-2 2-3.500 2.900 1 2-1.100zM12 8.500a3.500 3.500 0 100 7 3.500 3.500 0 000-7z" fill-rule="evenodd"/></svg>',
  share: '<svg viewBox="0 0 24 24"><path d="M18 2a3.500 3.500 0 11-2.600 5.800L9.400 11a3.500 3.500 0 010 2l6 3.200A3.500 3.500 0 1114.600 18l-6-3.300a3.500 3.500 0 110-5.400l6-3.300A3.500 3.500 0 0118 2z"/></svg>'
};
const propSVG = () => FK ? Fest.T[FK].prop.map((m, i) => `<g class="prop">${Fest.M[m].replace('<svg ', `<svg x="${i ? 284 : -14}" y="${i ? 128 : 124}" width="52" height="56" `)}</g>`).join('') : '';
/* the scene on the home screen: four tokens and real dice on a table; it plays by itself and answers to a touch */
const hero = () => `<div class="stage"><svg viewBox="-14 0 348 210" aria-hidden="true"><ellipse class="hs" cx="160" cy="184" rx="140" ry="18" fill="#04191c" opacity=".55"/>${propSVG()}</svg>
${[[10.5, 62, 0, 26], [65, 62, 3, 26], [24, 26, 1, 21], [54, 26, 2, 21]].map(([x, y, c, w], k) => `<button class="sp hp" data-sp="${c}" style="left:${x}%;top:${y / 2.1}%;width:${w}%;--k:${k}" tabindex="-1" aria-hidden="true">${pawn(c)}</button>`).join('')}<button class="sp sd" tabindex="-1" aria-hidden="true"><i class="dsh"></i>${cubeHTML()}</button></div>`;
function heroPlay() {
  const st = $('.stage'); if (!st) return; const c = $('.cube', st), calm = FX() === 'off', live = () => st.isConnected; let v = 1;
  st.style.setProperty('--D', st.clientWidth * .2 + 'px'); turnCube(c, 1, 0, 0, true); const lean = () => { c.style.transform = 'rotateX(-24deg) rotateY(-32deg) ' + c.style.transform.replace(/^rotateX\(-24deg\) rotateY\(-32deg\) /, ''); }; lean();
  const hop = (b, big) => { if (!live()) return; const n = +b.dataset.sp, z = n === 0 || n === 1 ? 1 : -1; $('svg', b).animate([{ transform: 'none', easing: 'ease-out' }, { transform: 'scale(1.12,.86)', offset: .14 }, { transform: `perspective(500px) translateY(${big ? -46 : -24}%) rotateY(${z * 180}deg) rotate(${z * 8}deg)`, offset: .46, easing: 'ease-in' }, { transform: `perspective(500px) rotateY(${z * 360}deg) scale(1.16,.8)`, offset: .8 }, { transform: `perspective(500px) rotateY(${z * 360}deg)` }], { duration: big ? 900 : 760 }); };
  const roll = () => {
    if (!live()) return; v = die(); const d = $('.sd', st); c.style.transition = calm ? 'none' : 'transform 1s cubic-bezier(.2,.7,.3,1)'; turnCube(c, v, 720, 360 * (Math.random() < .5 ? 1 : 2), calm); if (calm) return lean(); lean(); c.style.transition = 'transform 1s cubic-bezier(.2,.7,.3,1)';
    $('.dw', d).animate([{ transform: 'none', easing: 'ease-out' }, { transform: 'translateY(-95%) scale(1.15)', offset: .36, easing: 'ease-in' }, { transform: 'translateY(4%) scale(1.06,.9)', offset: .68 }, { transform: 'translateY(-16%)', offset: .82 }, { transform: 'none' }], { duration: 1000 });
    setTimeout(() => { if (live()) $$('.sp.hp', st).forEach((b, k) => setTimeout(() => hop(b, v === 6), k * 90)); }, 690);       // the dice land and the tokens jump
  };
  on('.sp.hp', b => { snd('hop' + b.dataset.sp); hop(b, true); }, st); on('.sd', () => { snd('roll'); roll(); }, st);
  if (!calm) { const loop = () => { if (!live()) return; if (!document.hidden && sheetEl.hidden && !Splash.on) roll(); setTimeout(loop, 5200); }; setTimeout(loop, 1900); }
}
/* three tokens and a dice walk along under the title of the set-up screens */
const parade = () => FX() === 'off' ? '' : `<div class="par" aria-hidden="true">${[0, 1, 2, 3].map(c => `<i style="--k:${c}">${pawn(c)}</i>`).join('')}<b>${cubeHTML()}</b></div>`;
/* who I am, on every screen where a game is chosen */
const meBtn = () => `<button class="mebtn" id="me">${`<i class="avb" style="--c:${COL[pref.colour] || '#fff'}">${Avatar.pic(pref.av)}</i>`}<span><b>${esc(pref.name || t('setname'))}</b><small>${t('profile')}</small></span></button>`;
function meStat() { const mine = HIST.filter(h => h.m != null), won = mine.filter(h => h.r[0][0] === h.m || h.tm && h.r[1] && h.r[1][0] === h.m); return { n: mine.length, w: won.length, k: mine.reduce((a, h) => a + ((h.r.find(x => x[0] === h.m) || [])[2] || 0), 0), t: mine.reduce((a, h) => a + num0(h.p), 0) }; }
function profile(then) {
  const q = meStat();
  sheet(`<div class="prf"><button class="pfa" id="pa2" aria-label="${t('avatar')}">${Avatar.pic(pref.av)}<em>${ICON.pen}</em></button><h2>${t('profile')}</h2></div><label class="lbl" for="pn2">${t('name')}</label><input class="fld" id="pn2" maxlength="14" value="${esc(pref.name)}" placeholder="${t('name')}">
  <button class="btn plain" id="pv">${t('chgav')}</button><div class="lbl">${t('colour')}</div><div class="cols">${[0, 1, 2, 3].map(c => `<button class="dot ${pref.colour === c ? 'on' : ''}" data-pc="${c}" style="--c:${COL[c]}" aria-label="${c + 1}"></button>`).join('')}</div>
  <div class="pst"><div><b>${q.n}</b><small>${t('stP')}</small></div><div><b>${q.w}</b><small>${t('stW')}</small></div><div><b>${q.k}</b><small>${t('stk')}</small></div><div><b>${mmss(q.t)}</b><small>${t('tmT')}</small></div></div><p class="note l">${t('stN')}</p><button class="btn" id="x">${t('done')}</button>`);
  const inp = $('#pn2'), from = sheetFrom, keepN = () => { pref.name = clean(inp.value); savePref(); }, re = () => { profile(then); $('.box').style.animation = 'none'; sheetFrom = from; };
  inp.addEventListener('input', keepN); on('#pa2,#pv', () => { keepN(); avatarSheet(() => pref.av, v => { pref.av = v; }, re); });
  on('[data-pc]', b => { keepN(); pref.colour = +b.dataset.pc; savePref(); stay(re); }, sheetEl); on('#x', () => { keepN(); shutSheet(); then && setTimeout(then, 0); });
}

/* ---------- board geometry (seat 0 at bottom left, clockwise) ---------- */
const TRACK = [];
(function () {
  const a = (x, y) => TRACK.push([x, y]); let i;
  for (i = 13; i >= 9; i--) a(6, i); for (i = 5; i >= 0; i--) a(i, 8); a(0, 7);
  for (i = 0; i <= 5; i++) a(i, 6); for (i = 5; i >= 0; i--) a(6, i); a(7, 0);
  for (i = 0; i <= 5; i++) a(8, i); for (i = 9; i <= 14; i++) a(i, 6); a(14, 7);
  for (i = 14; i >= 9; i--) a(i, 8); for (i = 9; i <= 14; i++) a(8, i); a(7, 14); a(6, 14);
})();
const turnCell = (c, k) => { let [x, y] = c; for (; k > 0; k--) [x, y] = [14 - y, x]; return [x, y]; };
const YSPOT = [[1.7, 10.7], [3.3, 10.7], [1.7, 12.3], [3.3, 12.3]], HSPOT = [[6.55, 8.15], [7.45, 8.15], [6.85, 7.75], [7.15, 8.35]];
function cellOf(seat, i, p) {
  if (p === -1) return turnCell(YSPOT[i], seat);
  if (p === 56) return turnCell(HSPOT[i], seat);
  if (p > 50 && p < 56) return turnCell([7, 13 - (p - 51)], seat);
  return TRACK[L.abs(seat, p)];
}
const MARK = {
  jump: '<circle r=".4" fill="#7b3fc4"/><path d="M-.2 .02L0-.18.2 .02M-.2 .22L0 .02.2 .22" fill="none" stroke="#fff" stroke-width=".1" stroke-linecap="round" stroke-linejoin="round"/>',
  shield: '<circle r=".4" fill="#0e8f9c"/><path d="M0-.25L.2-.17V.02C.2 .15 .1 .22 0 .27-.1 .22-.2 .15-.2 .02V-.17z" fill="#fff"/>',
  lucky: '<circle r=".4" fill="#e8590c"/><rect x="-.2" y="-.2" width=".4" height=".4" rx=".09" fill="#fff"/><path d="M0-.11V.11M-.11 0H.11" stroke="#e8590c" stroke-width=".08" stroke-linecap="round"/>'
};
/* g squares, l lines, f flowers, e edges and flowers on colour, q frame */
const BT = [{ g: '#fff8e8', l: '#c9b283', f: '#8a6a34', e: '#fff8e8' }, { g: '#efcf98', l: '#8f5f2c', f: '#6b3f17', e: '#fbe9c8', w: 1, q: ['#7a4a1d', '#432509'] },
  { g: '#26394f', l: '#48637f', f: '#b9cde2', e: '#eef5fc', q: ['#101c2a', '#05090f'] }, { g: '#0d0c20', l: '#3b3a7a', f: '#d5d3ff', e: '#ffffff', q: ['#6a35e8', '#1d0c55'] }];
function boardSVG(rot, rules, look) {
  const th = BT[look] || BT[0], cell = th.w ? 'none' : th.g, noStar = rules && rules.noStar, mg = rules && rules.magic;
  let s = `<svg viewBox="0 0 15 15" aria-hidden="true"><rect width="15" height="15" fill="${th.g}"/>${th.w ? [...Array(11)].map((_, i) => `<path d="M0 ${(i * 1.4 + .4).toFixed(1)}q3.700 ${i % 2 ? .5 : -.4} 7.500 0t7.500 0" fill="none" stroke="#a8702f" stroke-width="${i % 3 ? .07 : .13}" opacity=".45"/>`).join('') : ''}<g transform="rotate(${rot * 90} 7.5 7.5)">`;
  const flower = (x, y, c) => `<g transform="translate(${x + .5} ${y + .5})" fill="${c}">` + [0, 45, 90, 135].map(a => `<ellipse rx=".36" ry=".11" transform="rotate(${a})"/>`).join('') + '<circle r=".12" fill="' + th.g + '"/></g>';
  TRACK.forEach(([x, y]) => s += `<rect x="${x}" y="${y}" width="1" height="1" fill="${cell}" stroke="${th.l}" stroke-width=".045"/>`);
  for (let k = 0; k < 4; k++) {
    s += `<g transform="rotate(${k * 90} 7.5 7.5)">`;
    for (let i = 0; i < 5; i++) s += `<rect x="7" y="${13 - i}" width="1" height="1" fill="${COL[k]}" stroke="${th.e}" stroke-width=".05"/>`;
    s += `<rect x="6" y="13" width="1" height="1" fill="${COL[k]}" stroke="${th.e}" stroke-width=".05"/>` + flower(6, 13, th.e) + (noStar ? '' : flower(2, 8, th.f));
    if (mg) [['jump', 4], ['shield', 6], ['lucky', 11]].forEach(([m, n]) => { const [x, y] = TRACK[n]; s += `<g transform="translate(${x + .5} ${y + .5})${m === 'jump' ? '' : ` rotate(${-(k + rot) * 90})`}">${MARK[m]}</g>`; });
    s += `<path d="M7.500 14.800v-.55M7.250 14.450l.25-.25.25.25" fill="none" stroke="${COL[k]}" stroke-width=".13" stroke-linecap="round" stroke-linejoin="round"/>`;
    s += `<rect x=".06" y="9.060" width="5.880" height="5.880" rx=".5" fill="${COL[k]}"/>`;
    // bandhani ring of dots round the yard
    for (let i = 0; i < 13; i++) for (const [x, y] of [[.45 + i * .425, 9.45], [.45 + i * .425, 14.55], [.45, 9.45 + i * .425], [5.550, 9.45 + i * .425]]) s += `<circle cx="${x.toFixed(2)}" cy="${y.toFixed(2)}" r=".07" fill="#fff" opacity=".75"/>`;
    s += `<rect x=".95" y="9.950" width="4.100" height="4.100" rx=".75" fill="${th.g}"/>`;
    YSPOT.forEach(([x, y]) => s += `<circle cx="${x + .5}" cy="${y + .5}" r=".62" fill="${COL[k]}" opacity=".28"/><circle cx="${x + .5}" cy="${y + .5}" r=".62" fill="none" stroke="${COL[k]}" stroke-width=".09"/>`);
    s += `<path d="M6 9h3L7.500 7.500z" fill="${COL[k]}" stroke="${th.e}" stroke-width=".06"/></g>`;
  }
  return s + '</g></svg>';
}

/* ---------- small UI helpers ---------- */
let screen = '', back = null, toastT, mustUpdate = false;
const BAD = ['need4', 'need1', 'need2', 'badcode', 'noname', 'noNet', 'notFound', 'full', 'busy', 'closed', 'badbackup', 'nobackup', 'noentry', 'reconn', 'hostoff', 'hostclosed'];
function toast(m) { if (m !== t('hint')) snd(BAD.some(k => t(k) === m) ? 'err' : 'note'); const e = $('#toast'); e.textContent = m; e.classList.toggle('top', screen === 'game'); e.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => e.classList.remove('on'), 2600); }
function sheet(html, locked) { if (screen === 'game') $('#toast').classList.remove('on'); sheetEl.innerHTML = '<div class="box" role="dialog">' + html + '</div>'; sheetEl.hidden = false; sheetEl.dataset.lock = locked ? 1 : ''; }
let sheetFrom = null;
function shutSheet() { const f = sheetFrom; sheetFrom = null; f && $(f) ? morph([[$('.box'), f, 'm-sheet']], closeSheet, 'close') : closeSheet(); }
function closeSheet() {
  demoStop(); chatOpen = false; sheetFrom = null; sheetEl.hidden = true; sheetEl.innerHTML = '';
  if (G && G.pz && !G.eng.over && screen === 'game') pauseSheet();          // anything opened from the pause screen goes back to it
}
sheetEl.addEventListener('click', e => { if (e.target === sheetEl && !sheetEl.dataset.lock) shutSheet(); });
function clickSound(b) {                  // every button answers, each kind in its own way
  if (b.id === 'dice' || b.classList.contains('pl') || b.id === 'dy' || b.id === 'sh' || b.id === 'bk' || b.id === 'gs' || b.id === 'gp' || b.id === 'pr' || b.id === 'cs' || b.dataset.q || b.dataset.e) return '';
  if ($('.sw', b)) return b.classList.contains('on') ? 'off' : 'on';
  if (b.dataset.ty || b.dataset.t) return 'pick';
  return b.classList.contains('btn') || b.classList.contains('cg') ? 'press' : 'tap';
}
const on = (sel, f, r) => $$(sel, r).forEach(b => b.addEventListener('click', e => { audio(); const s = clickSound(b); if (s) snd(s); f(b, e); }));
function show(name, html, onBack) { if (mustUpdate && name === 'home') return toGate(); const ch = screen !== name; demoStop(); screen = name; back = onBack; document.body.classList.toggle('ing', name === 'game'); app.innerHTML = html; if (ch) music(); on('[data-back]', () => goBack(), app); }
function goBack() {
  if (RP) return replayStop();
  if (docShut) return docShut();
  if (!sheetEl.hidden) { if (G && G.pz && $('#pr')) return unpause(); if (!sheetEl.dataset.lock) shutSheet(); else if (G && G.eng.over) quitGame(); return; }
  if (back) back(); else if (window.JK) JK.exit();
}
window.jkBack = goBack;
const ruleGroups = [['g1', [['exitOn1', 'r1'], ['oneOut', 'r8'], ['try3', 'r10'], ['no6', 'r11'], ['bank6', 'r9'], ['two', 'r12'], ['six3Back', 'r7']]],
  ['g2', [['killToEnter', 'r2'], ['mustKill', 'r5'], ['back', 'r13'], ['kill2', 'r14'], ['revenge', 'r15'], ['startKill', 'r16'], ['noStar', 'r6']]],
  ['g3', [['block', 'r3'], ['pair', 'r17'], ['pairKill', 'r18'], ['magic', 'r23']]],
  ['g4', [['over', 'r19'], ['bounce', 'r20']]],
  ['g5', [['quick', 'r4'], ['team', 'r21'], ['turn15', 'r22']]]];
const ruleKeys = ruleGroups.reduce((a, g) => a.concat(g[1]), []);
/* switching one rule on or off, together with the rules it needs or cannot live with */
function setRule(cr, k, v) {
  cr[k] = v;
  if (v) { L.CLASH.forEach(c => { if (c.includes(k)) cr[c[0] === k ? c[1] : c[0]] = false; }); if (k === 'pairKill') cr.pair = cr.block = true; }
  else if (k === 'pair' || k === 'block') cr.pairKill = false;
}

/* ---------- festival theme ---------- */
/* The theme goes by India's date from a server, not by the phone's own date.
   JK.now() is server time carried on by the phone's running timer; it is 0 after a restart without internet. */
let off = store.get('toff', 0);        // real time minus phone clock, at the last answer of the server
const trusted = () => window.JK && JK.now ? +JK.now() || 0 : 0;
const nowMs = () => trusted() || Date.now() + off;
function festKey() {
  const now = trusted(); if (now) return Fest.pick(now);
  const last = store.get('srv', 0), guess = Date.now() + off;      // no internet: only when the last known date and the phone agree
  if (!last || guess < last - 6e5 || guess - last > 6 * 864e5) return null;
  const k = Fest.pick(last); return k && k === Fest.pick(guess) ? k : null;
}
function applyFest() {
  const k = pref.fest ? festKey() : null;
  if (k === FK && $('#bg').dataset.k === String(k)) return false;
  FK = k; $('#bg').dataset.k = String(k);
  const st = document.documentElement.style, f = k && Fest.T[k];
  [['--cloth', 'c'], ['--cloth2', 'd'], ['--plain', 'p'], ['--plains', 'q'], ['--frame', 'p'], ['--frame2', 'q']].forEach(([v, x]) => f ? st.setProperty(v, f[x]) : st.removeProperty(v));
  $('#bg').innerHTML = k ? Fest.drift(k) : '';
  return true;
}
const toran = () => FK ? Fest.toran(FK) : '';
const greeting = c => FK ? `<div class="${c}">${Fest.greet(FK, nowMs(), pref.lang)}</div>` : '';
window.jkTime = ms => { if (ms > 17e11) { off = ms - Date.now(); if (Math.abs(off) < 9e4) off = 0; store.set('toff', off); store.set('srv', ms); if (applyFest() && screen === 'home' && sheetEl.hidden) { home(); } } };
setInterval(() => { if (!document.hidden && applyFest() && screen === 'home' && sheetEl.hidden) home(); }, 60000);   // midnight in India
const askTime = () => { if (window.JK && JK.time) JK.time(); };
document.addEventListener('visibilitychange', () => { if (document.hidden) save(); awake(!document.hidden); if (!document.hidden) { askTime(); if (applyFest() && screen === 'home' && sheetEl.hidden) home(); } });

/* ---------- morphing between screens ----------
   pairs: [element now, selector after, name]. The browser grows one into the other. */
let vt = null;
function morph(pairs, fn, s) {
  if (!document.startViewTransition || vt || document.hidden || matchMedia('(prefers-reduced-motion:reduce)').matches) return fn();
  snd(s || 'open');
  const live = [], name = (e, n) => { if (e && e.getClientRects().length) { e.style.viewTransitionName = n; live.push(e); } };
  pairs.forEach(([a, , n]) => name(a, n));
  try {
    vt = document.startViewTransition(() => {
      live.splice(0).forEach(e => { e.style.viewTransitionName = ''; });
      fn(); app.classList.add('vt-in'); pairs.forEach(([, b, n]) => name($(b), n));
    });
  } catch (e) { vt = null; return fn(); }
  vt.finished.catch(() => {}).then(() => { vt = null; app.classList.remove('vt-in'); live.forEach(e => { e.style.viewTransitionName = ''; }); });
}
const grow = (b, fn) => morph([[b, '.band', 'm-shape'], [$('.tx', b), '.band h1 span', 'm-text'], [$('svg', b), '.band .mk', 'm-icon']], fn);
const HOMEBTN = { comp: '#bc', pass: '#bp', room: '#br', saved: '#bv', learn: '#bh' };
function shrink(k, fn) { const b = $('.band'); morph([[b, HOMEBTN[k], 'm-shape'], [$('.band h1 span'), HOMEBTN[k] + ' .tx', 'm-text'], [$('.band .mk'), HOMEBTN[k] + ' svg', 'm-icon']], fn || home, 'close'); }
/* changes inside a screen: the chosen pill slides, new rows grow in, the others glide to their new place */
function flow(fn) {
  const segs = $$('.seg').map(e => { const o = $('.on', e); return o && [e.dataset.sg, o.getBoundingClientRect(), e.getBoundingClientRect()]; }).filter(Boolean), keys = {};
  $$('[data-key]').forEach(e => { keys[e.dataset.key] = e.getBoundingClientRect().top; });
  fn();
  if (matchMedia('(prefers-reduced-motion:reduce)').matches) return;
  const ease = { duration: 260, easing: 'cubic-bezier(.3,.9,.3,1)' };
  segs.forEach(([k, a, w]) => {
    const e = $$('.seg').find(x => x.dataset.sg === k), o = e && $('.on', e); if (!o) return;
    const b = o.getBoundingClientRect(), nw = e.getBoundingClientRect(), dx = (a.left - w.left) - (b.left - nw.left);
    if (Math.abs(dx) > 2) o.animate([{ transform: `translateX(${dx}px) scaleX(${a.width / b.width})` }, { transform: 'none' }], Object.assign({ pseudoElement: '::before' }, ease));
  });
  $$('[data-key]').forEach(e => {
    const y = keys[e.dataset.key], d = y == null ? 0 : y - e.getBoundingClientRect().top;
    if (y == null) e.animate([{ transform: 'translateY(-14px) scale(.96)', opacity: 0 }, { transform: 'none', opacity: 1 }], ease);
    else if (Math.abs(d) > 1) e.animate([{ transform: `translateY(${d}px)` }, { transform: 'none' }], ease);
  });
}

/* ---------- saved games ---------- */
const MAXG = 15, newId = () => 'g' + Date.now().toString(36) + Math.random().toString(36).slice(2, 5);
const okGame = g => g && typeof g.id === 'string' && ['comp', 'pass', 'host', 'client'].includes(g.kind) && okState(g.eng) && !g.eng.over;
let GAMES = store.get('games', []); GAMES = Array.isArray(GAMES) ? GAMES.filter(okGame) : [];
(function () { const o = store.get('game'); if (o && o.eng && (o.kind === 'comp' || o.kind === 'pass')) { o.id = newId(); o.at = Date.now(); if (okGame(o)) GAMES.unshift(o); store.set('games', GAMES); } if (o) store.set('game', null); })();
const keep = () => store.set('games', GAMES);
function dropGame(id) { const n = GAMES.length; GAMES = GAMES.filter(g => g.id !== id); if (GAMES.length !== n) keep(); }
function save() {                      // called after every roll and every move
  if (!G) return;
  if (G.eng.over) return dropGame(G.id);
  const g = { id: G.id, at: Date.now(), kind: G.kind, eng: JSON.parse(JSON.stringify(G.eng)), level: G.level, me: G.me, log: okLog(G.log) };
  if (G.kind === 'host') { g.seq = G.seq; g.room = { code: ROOM.code, slots: ROOM.slots }; }
  if (G.kind === 'client') g.code = ROOM.code;
  GAMES = [g].concat(GAMES.filter(x => x.id !== g.id)).slice(0, MAXG); keep();
}
/* backup text: only games on this phone; room games live with their room */
const RB = ['exitOn1', 'killToEnter', 'block', 'quick', 'mustKill', 'noStar', 'six3Back', 'oneOut', 'bank6', 'try3', 'no6', 'two', 'back', 'kill2', 'revenge', 'startKill', 'pair', 'pairKill', 'over', 'bounce', 'team', 'turn15', 'magic'];
const XS = ['dice', 'bonus', 'gain', 'tries', 'moved', 'shield', 'hurt', 'queue', 'ret', 'left', 'last', 'lastS', 'stat', 'pzu', 'km', 'rc', 's6', 'dry', 'tt'];
const LV = ['hard', 'easy', 'master'];
function packGames() {
  const a = GAMES.filter(g => g.kind === 'comp' || g.kind === 'pass').map(g => { const e = g.eng; return [g.id, g.at, g.kind === 'comp' ? 1 : 0, LV.indexOf(g.level), g.me, e.seats.map(p => [p.seat, p.name, p.type === 'bot' ? 1 : 0, LV.indexOf(p.level), e.tokens[p.seat], e.kills[p.seat], p.av || '']), e.turn, e.phase === 'move' ? 1 : 0, e.die, e.sixes, e.ranks, RB.reduce((n, k, i) => n + (e.rules[k] ? 1 << i : 0), 0), e.rules.mins || 0, XS.map(k => e[k]), [e.rules.pz || 0, e.rules.pzt || 0, e.rules.soon || 0]]; });
  const b = new TextEncoder().encode(JSON.stringify(a)); let c = 7, t2 = ''; b.forEach(x => { c = (c * 31 + x) % 1679616; t2 += String.fromCharCode(x); });
  return { n: a.length, text: 'JKLUDO1.' + c.toString(36) + '.' + btoa(t2).replace(/=+$/, '') };
}
function unpackGames(txt) {
  const m = /JKLUDO1\.([0-9a-z]+)\.([A-Za-z0-9+/]+)/.exec(String(txt).replace(/\s+/g, '')); if (!m) return null;
  try {
    const b = Uint8Array.from(atob(m[2]), x => x.charCodeAt(0)); let c = 7; b.forEach(x => { c = (c * 31 + x) % 1679616; });
    if (c.toString(36) !== m[1]) return null;
    return JSON.parse(new TextDecoder().decode(b)).map(([id, at, k, lv, me, ps, turn, ph, die2, sixes, ranks, rb, mins, xs, pz]) => {
      const tokens = {}, kills = {}, rules = {}; ps.forEach(p => { tokens[p[0]] = p[4]; kills[p[0]] = p[5]; }); RB.forEach((x, i) => { rules[x] = !!(rb >> i & 1); }); rules.mins = mins || 0; if (Array.isArray(pz)) { rules.pz = pz[0]; rules.pzt = pz[1]; rules.soon = [6, 10].includes(pz[2]) ? pz[2] : 0; }
      const x = {}; if (Array.isArray(xs)) XS.forEach((q, i) => { x[q] = xs[i]; });
      return { id, at, kind: k ? 'comp' : 'pass', level: LV[lv] || 'hard', me, eng: Object.assign(x, { seats: ps.map(p => ({ seat: p[0], name: clean(p[1]), type: p[2] ? 'bot' : 'human', level: LV[p[3]] || 'hard', av: Avatar.ok(p[6]) })), rules, tokens, kills, turn, phase: ph ? 'move' : 'roll', die: die2, sixes, ranks, over: false }) };
    }).filter(okGame);
  } catch (e) { return null; }
}
let boardImg;
function mini(e) {
  boardImg = boardImg || 'data:image/svg+xml,' + encodeURIComponent(boardSVG(0).replace('<svg ', '<svg xmlns="http://www.w3.org/2000/svg" '));
  return `<span class="mini"><img src="${boardImg}" alt=""><svg viewBox="0 0 15 15">${e.seats.map(p => e.tokens[p.seat].map((q, i) => { const c = cellOf(p.seat, i, q); return `<circle cx="${c[0] + .5}" cy="${c[1] + .5}" r=".46" fill="${COL[p.seat]}" stroke="#222" stroke-width=".14"/>`; }).join('')).join('')}</svg></span>`;
}
const when = ms => { try { return new Date(ms).toLocaleString(pref.lang + '-IN', { day: 'numeric', month: 'short', hour: 'numeric', minute: '2-digit' }); } catch (e) { return new Date(ms).toLocaleString(); } };
function savedScreen() {
  const cust = e => custom(e.rules);
  show('saved', `<div class="scr">${band('saved', t('saved'))}<div style="height:12px;flex:none"></div>${GAMES.length ? GAMES.map(g => `<div class="card" data-key="${esc(g.id)}"><button class="cg" data-g="${esc(g.id)}">${mini(g.eng)}<span><b>${esc(g.eng.seats.map(p => p.name).join(', '))}</b><small>${t(cust(g.eng) ? 'custom' : 'orig')}${g.kind === 'host' || g.kind === 'client' ? ', ' + t('roomcode') + ' ' + esc(g.code || g.room.code) : ''}</small><small>${esc(when(g.at))}${g.eng.tm && g.eng.tm.p ? ', ' + esc(longTime(g.eng.tm.p)) : ''}</small></span></button><button class="ic" data-d="${esc(g.id)}" aria-label="${t('del')}">${ICON.bin}</button></div>`).join('') : `<p class="note" style="margin:auto 0">${t('nosaved')}</p>`}
  <div class="push two"><button class="btn plain" id="bk">${t('backup')}</button><button class="btn plain" id="rs">${t('restore')}</button></div>${HIST.length ? `<div class="gh hs">${t('hist')}</div>${HIST.map(h => `<div class="hst"><i class="dot" style="--c:${COL[h.r[0][0]]}"></i><span><b>${esc(h.r[0][1])}</b> ${t('hWon')}<small>${esc(h.r.slice(1).map(x => x[1]).join(', '))}</small><small>${day(h.s)}, ${hour(h.s)} – ${hour(h.e)}</small></span><u>${mmss(h.p)}</u></div>`).join('')}<button class="btn plain" id="hc">${t('hClr')}</button>` : ''}</div>`, () => shrink('saved'));
  on('#hc', () => { HIST = []; store.set('hist', HIST); flow(savedScreen); });
  on('[data-g]', b => { const g = GAMES.find(x => x.id === b.dataset.g); morph([[$('.mini', b), '#board', 'm-stage']], () => resume(g)); });
  on('[data-d]', b => openSheet(b, () => {
    sheet(`<h2>${t('delq')}</h2><button class="btn" id="x">${t('keepit')}</button><button class="btn red" id="dy">${t('del')}</button>`);
    on('#x', shutSheet); on('#dy', () => { closeSheet(); snd('del'); dropGame(b.dataset.d); flow(savedScreen); });
  }, `[data-d="${b.dataset.d}"]`));
  on('#bk', () => {
    const p = packGames(); if (!p.n) return toast(t('nobackup')); snd('share');
    if (window.JK && JK.share) JK.share(p.text); else if (navigator.clipboard) navigator.clipboard.writeText(p.text).then(() => toast(t('copied')), () => {});
  });
  on('#rs', b => openSheet(b, () => {
    sheet(`<h2>${t('restore')}</h2><p>${t('restoreS')}</p><textarea id="rt" rows="4" aria-label="${t('restore')}"></textarea><button class="btn" id="ry">${t('restore')}</button><button class="btn plain" id="x">${t('close')}</button>`);
    on('#x', shutSheet);
    on('#ry', () => {
      const a = unpackGames($('#rt').value); if (!a) return toast(t('badbackup'));
      const ids = new Set(a.map(g => g.id)); GAMES = a.concat(GAMES.filter(g => !ids.has(g.id))).sort((x, y) => y.at - x.at).slice(0, MAXG); keep();
      closeSheet(); flow(savedScreen); snd('home'); toast(t('restored').replace('{n}', a.length));
    });
  }));
}
const band = (k, title) => `<div class="band ${k}"><div class="bar"><button class="ic" data-back aria-label="Back">${ICON.back}</button><i class="mk">${ICON[{ comp: 'bot', pass: 'phone', room: 'room', saved: 'disk', learn: 'book' }[k]]}</i><h1><span>${title}</span></h1></div></div>${toran()}${['comp', 'pass', 'room'].includes(k) ? parade() : ''}`;

/* ---------- home, setup, settings ---------- */
function home() {
  if (shut()) return;
  if (patchDue) setTimeout(offerPatch, 700);
  show('home', `<div class="scr home">${toran()}<div class="hero"><div class="logo" aria-label="JK Ludo">${[...'JK Ludo'].map((c, k) => c === ' ' ? ' ' : k < 2 ? `<b><span style="--k:${k}">${c}</span></b>` : `<span style="--k:${k}">${c}</span>`).join('')}</div>${greeting('greet')}${hero()}</div>${meBtn()}<div class="stack">
  ${GAMES.length ? `<button class="btn" id="cont">${ICON.play}${t('cont')}</button>` : ''}
  <button class="btn big red" id="bc">${ICON.bot}<span><span class="tx">${t('computer')}</span><small>${t('computer_s')}</small></span></button>
  <button class="btn big green" id="bp">${ICON.phone}<span><span class="tx">${t('pass')}</span><small>${t('pass_s')}</small></span></button>
  <button class="btn big blue" id="br">${ICON.room}<span><span class="tx">${t('room')}</span><small>${t('room_s')}</small></span></button>
  <div class="homefoot"><button class="btn plain" id="bv">${ICON.disk}<span>${t('saved1')}</span></button><button class="btn plain" id="bh">${ICON.book}<span>${t('rules')}</span></button><button class="btn plain" id="bs">${ICON.gear}<span>${t('settings')}</span></button></div></div></div>`, null);
  heroPlay(); on('#me', b => openSheet(b, () => profile(() => { if (screen === 'home') home(); })));
  $$('.stack .btn').forEach((b, k) => b.style.setProperty('--k', k));
  on('#cont', () => morph([[$('.stage'), '#board', 'm-stage']], () => resume(GAMES[0])));
  on('#bv', b => grow(b, savedScreen));
  on('#bc', b => grow(b, () => setup('comp'))); on('#bp', b => grow(b, () => setup('pass'))); on('#br', b => grow(b, roomHome));
  on('#bh', b => grow(b, () => learn())); on('#bs', b => openSheet(b, settings));
}
const openSheet = (b, fn, sel) => { morph([[b, '.box', 'm-sheet']], () => { fn(); sheetFrom = sel || '#' + b.id; }); };
const pzName = v => v === 9 ? t('nolimit') : v ? String(v) : t('any');
const activeRules = rl => ruleKeys.filter(([r]) => rl[r]).map(([r, k]) => [t(k), t(k + 's'), r]).concat(rl.mins ? [[t('r24') + ': ' + rl.mins + ' ' + t('min'), t('r24s'), 'mins']] : [])
  .concat(rl.soon ? [[t('soonT') + ': ' + t('soonN').replace('{n}', rl.soon), t('soonS')]] : [])
  .concat(rl.pz || rl.pzt ? [[t('pzset') + ': ' + pzName(rl.pz) + (rl.pzt ? ', ' + rl.pzt + ' ' + t('min') : ''), t('pzsetS')]] : []);
/* the basic rules that still hold with these custom rules on; a rule that replaces one of them is listed by itself */
const baseRules = r => [!r.exitOn1, !(r.no6 || r.two || r.bank6), !r.kill2, !r.noStar, !(r.over || r.bounce), !(r.quick || r.team)].map((ok, i) => ok ? [t('rl')[i], 'b' + i] : i === 4 ? [t('rlh'), ''] : null).filter(Boolean);
const watchBtn = k => k ? `<button class="dm" data-dm="${k}" aria-label="${t('watch')}">${ICON.play}</button>` : '';
/* only the rules of the game being played */
function rulesSheet() {
  const r = G.eng.rules, now = activeRules(r);
  sheet(`<h2>${t('gamerules')}</h2>${now.length ? `<h3>${t('onrules')}</h3>${now.map(([a, b, k]) => `<div class="rr"><div class="row"><span>${a}<small>${b}</small></span></div>${watchBtn(k)}</div>`).join('')}<h3>${t('baserules')}</h3>` : ''}
  ${baseRules(r).map(([a, k]) => `<div class="rr"><div class="row"><span>${a}</span></div>${watchBtn(k)}</div>`).join('')}<p class="note l">${t('tip')}</p><button class="btn" id="x">${t('close')}</button>`);
  on('#x', shutSheet); on('[data-dm]', b => demoSheet(b.dataset.dm, rulesSheet), sheetEl);
}
const ruleText = k => { if (k[0] === 'b' && /^b\d$/.test(k)) return [t('bt')[+k[1]], t('rl')[+k[1]]]; const n = k === 'mins' ? 'r24' : ruleKeys.find(x => x[0] === k)[1]; return [t(n), t(n + 's') + '.']; };
/* one demo over whatever is on the screen */
function demoSheet(k, then) {
  const from = sheetFrom, end = () => { if (then) { demoStop(); then(); $('.box').style.animation = 'none'; sheetFrom = from; } else shutSheet(); };
  sheet(`<div class="les"></div><button class="btn" id="x">${t('close')}</button>`); sheetFrom = from; on('#x', end); lesson($('.les', sheetEl), k);
}
/* the rule school: a list of all rules; each one opens a lesson that goes step by step */
const LESS = () => [[t('baserules'), Demos.BASE]].concat(ruleGroups.map(([g, l]) => [t(g), l.map(x => x[0]).concat(g === 'g5' ? ['mins'] : [])]));
let learnY = 0;
function learn(k) {
  const groups = LESS(), all = groups.reduce((a, g) => a.concat(g[1]), []), n = all.filter(x => pref.seen.includes(x)).length;
  show('learn', `<div class="scr lrn">${band('learn', t('learn'))}<div class="lp"><b>${t('lsDone').replace('{n}', n).replace('{m}', all.length)}</b><i><u style="width:${n / all.length * 100}%"></u></i></div>${groups.map(([g, l]) => `<div class="gh">${g}</div>${l.map(x => `<button class="row lrow" data-dk="${x}"><i class="no ${pref.seen.includes(x) ? 'ok' : ''}">${pref.seen.includes(x) ? ICON.ok : all.indexOf(x) + 1}</i><span>${ruleText(x)[0]}<small>${ruleText(x)[1]}</small></span><i class="ch">›</i></button>`).join('')}`).join('')}<div style="height:20px;flex:none"></div></div>`, () => { learnY = 0; shrink('learn'); });
  $('.scr').scrollTop = learnY;
  on('[data-dk]', b => { learnY = $('.scr').scrollTop; morph([[b, '.band', 'm-shape']], () => lessonScreen(b.dataset.dk)); });
  if (k) lessonScreen(k);
}
function lessonScreen(k) {
  const all = LESS().reduce((a, g) => a.concat(g[1]), []), i = all.indexOf(k);
  show('lesson', `<div class="scr lsn">${band('learn', `${i + 1}. ${ruleText(k)[0]}`)}<div class="les"></div><div class="two push"><button class="btn plain" id="lb" ${i ? '' : 'disabled'}>${t('lsPrev')}</button><button class="btn" id="ln">${t(i < all.length - 1 ? 'lsNext' : 'done')}</button></div></div>`, () => { demoStop(); learn(); });
  lesson($('.les'), k);
  on('#lb', () => i && lessonScreen(all[i - 1])); on('#ln', () => i < all.length - 1 ? lessonScreen(all[i + 1]) : (demoStop(), learn()));
}
/* choices that work both before and during a game */
const optHTML = () => `<h3>${t('speed')}</h3><div class="seg" data-sg="spd">${['slow', 'normal', 'fast'].map(x => `<button data-spd="${x}" class="${pref.speed === x ? 'on' : ''}">${t(x)}</button>`).join('')}</div>
  <h3>${t('fx')}</h3><div class="seg" data-sg="fx">${['full', 'fast', 'off'].map(x => `<button data-fx="${x}" class="${pref.fx === x ? 'on' : ''}">${t('fx' + x)}</button>`).join('')}</div>
  <h3>${t('boardd')}</h3><div class="bds">${t('bd').map((n, i) => `<button data-bt="${i}" class="${+pref.bt === i ? 'on' : ''}">${boardSVG(0, null, i)}<span>${n}</span></button>`).join('')}</div>
  <h3>${t('dzT')}</h3><div class="bds dzs">${t('dz').map((n, i) => `<button data-dz="${i}" class="${pref.dz === i ? 'on' : ''}"><i class="dzp dz${i}">${face(5)}</i><span>${n}</span></button>`).join('')}</div>
  <button class="row ${pref.glow ? 'on' : ''}" id="og" style="margin-top:12px"><span>${t('glowT')}<small>${t('glowS')}</small></span><i class="sw"></i></button>
  <button class="row ${pref.rep ? 'on' : ''}" id="orp"><span>${t('repT')}<small>${t('repS')}</small></span><i class="sw"></i></button>
  <button class="row ${pref.marks ? 'on' : ''}" id="om"><span>${t('marks')}<small>${t('marksS')}</small></span><i class="sw"></i></button>
  <h3>${t('chat')}</h3><div class="seg" data-sg="cht">${chatSeg('cht', pref.chat)}</div><p class="note l">${t('chatS')}</p>
  <button class="row ${pref.voice ? 'on' : ''}" id="ov"><span>${t('voT')}<small>${t('voS')}</small></span><i class="sw"></i></button>
  <button class="row go" id="ob"><span>${t('blkd')}<small>${t('blkS')}</small></span><b class="cnt">${pref.blk.length}</b><i class="ch">›</i></button>`;
const chatSeg = (k, v) => [1, 2, 0].map(m => `<button data-${k}="${m}" class="${v === m ? 'on' : ''}">${t('chatm')[m]}</button>`).join('');
/* players this phone has blocked: nothing of theirs is shown, and they cannot come into this player's rooms */
const isBlk = who => pref.blk.some(x => x.id === who);
function setBlk(who, name, v) {
  pref.blk = pref.blk.filter(x => x.id !== who); if (v) pref.blk = pref.blk.concat({ id: who, n: clean(name) }).slice(-100); savePref();
  toast(t(v ? 'blked' : 'unblked').replace('{n}', () => name)); if (!ROOM) return;
  if (v) {
    ROOM.log = (ROOM.log || []).filter(o => o.who !== who); ROOM.unread = 0; unread(); $$('.bub').forEach(b => b.remove());
    const i = ROOM.role === 'host' && !G ? ROOM.slots.findIndex(x => x.type === 'human' && x.pid === who) : 0;
    if (i > 0) { ROOM.slots[i] = { type: 'open' }; ROOM.net.send({ t: 'no', to: who, why: 'blk' }); snd('leave'); sendLobby(); }
  }
  if (screen === 'lobby') lobby();
}
function blkSheet(back) {
  sheet(`<h2>${t('blkd')}</h2><p class="note l">${t('blkS')}</p>${pref.blk.length ? pref.blk.map((x, i) => `<div class="row"><span>${esc(x.n || t('player'))}</span><button class="btn plain ub" data-ub="${i}">${t('unblock')}</button></div>`).join('') : `<p class="note">${t('noblk')}</p>`}<button class="btn" id="x">${t('done')}</button>`);
  on('[data-ub]', b => { const x = pref.blk[+b.dataset.ub]; setBlk(x.id, x.n || t('player'), false); stay(() => blkSheet(back)); }, sheetEl); on('#x', () => back());
}
function askBlk(who, name, then) {
  sheet(`<h2>${t('blkQ').replace('{n}', () => esc(name))}</h2><p>${t('blkS')}</p><button class="btn red" id="by">${t('block')}</button><button class="btn plain" id="x">${t('cancel')}</button>`);
  on('#by', () => { closeSheet(); setBlk(who, name, true); then && then(); }); on('#x', () => { closeSheet(); then && then(); });
}
function bindOpt(re) {
  const done = () => { savePref(); looks(); if (G && screen === 'game') { const v = $('#board>svg'); v.outerHTML = boardSVG(G.rot, G.eng.rules, pref.bt); frame(); tools(); } re(); };
  on('[data-spd]', b => { pref.speed = b.dataset.spd; done(); }, sheetEl); on('[data-fx]', b => { pref.fx = b.dataset.fx; done(); }, sheetEl); on('[data-bt]', b => { pref.bt = +b.dataset.bt; done(); }, sheetEl);
  on('#om', () => { pref.marks = !pref.marks; done(); }); on('#og', () => { pref.glow = !pref.glow; done(); if (G) refresh(); }); on('[data-dz]', b => { pref.dz = +b.dataset.dz; const d = $('#dice'); if (d) d.className = d.className.replace(/dz\d/, 'dz' + pref.dz); done(); }, sheetEl); on('[data-cht]', b => { pref.chat = +b.dataset.cht; done(); }, sheetEl); on('#ob', () => blkSheet(re)); on('#orp', () => { pref.rep = !pref.rep; done(); }); on('#ov', () => { pref.voice = !pref.voice; done(); });
}
const soundHTML = () => `${['sound', 'music'].map(k => `<button class="row ${pref[k] && !pref.mute ? 'on' : ''}" data-p="${k}"><span>${t(k)}</span><i class="sw"></i></button>`).join('')}<button class="row ${pref.vib ? 'on' : ''}" data-p="vib"><span>${t('vib')}</span><i class="sw"></i></button>`;
function bindSound() {
  on('[data-p]', b => { const k = b.dataset.p, was = b.classList.contains('on');
    if (k !== 'vib' && pref.mute) { pref.mute = false; pref.sound = pref.music = false; }
    pref[k] = !was; savePref(); b.classList.toggle('on', !was); music(); if (k === 'sound' && !was) snd('on'); buzz(20); if ($('#gs')) $('#gs').innerHTML = pref.mute ? ICON.mute : ICON.snd; }, sheetEl);
}
const stay = f => { const y = $('.box').scrollTop, from = sheetFrom; f(); $('.box').style.animation = 'none'; $('.box').scrollTop = y; sheetFrom = from; };
function gameSettings() {
  sheet(`<h2>${t('settings')}</h2>${soundHTML()}${optHTML()}<button class="btn" id="x">${t('close')}</button>`);
  bindSound(); bindOpt(() => stay(gameSettings)); on('#x', shutSheet);
}
function settings() {
  sheet(`<h2>${t('settings')}</h2><button class="row go" id="lr"><span>${t('learn')}<small>${t('learnS')}</small></span><i class="ch">›</i></button>${soundHTML()}
<button class="row ${pref.fest ? 'on' : ''}" id="ft"><span>${t('fest')}<small>${t('festS')}</small></span><i class="sw"></i></button>
  <h3>${t('lang')}</h3><div class="seg" data-sg="lang">${[['en', 'English'], ['gu', 'ગુજરાતી'], ['hi', 'हिन्दी']].map(([k, n]) => `<button data-l="${k}" class="${pref.lang === k ? 'on' : ''}">${n}</button>`).join('')}</div>${optHTML()}<h3>${t('about')}</h3>${['terms', 'privacy'].map(k => `<button class="row go" data-doc="${k}"><span>${t(k)}</span><i class="ch">›</i></button>`).join('')}<p style="margin-top:16px">${t('credit')}${verText()}</p>${window.JK && JK.check ? `<button class="row go" id="uc"><span>${t('upchk')}<small>${t('upchkS')}</small></span><i class="ch">›</i></button>` : ''}<button class="btn" id="x">${t('close')}</button>`);
  const again = () => { const y = $('.box').scrollTop; applyFest(); home(); settings(); $('.box').style.animation = 'none'; $('.box').scrollTop = y; };
  bindSound(); bindOpt(() => stay(settings)); on('#lr', () => { closeSheet(); learn(); });
  on('#ft', () => { pref.fest = !pref.fest; savePref(); again(); });
  on('[data-l]', b => { pref.lang = b.dataset.l; savePref(); looks(); again(); }, sheetEl);
  on('[data-doc]', b => openDoc(b.dataset.doc), sheetEl); on('#uc', () => { toast(t('uplook')); JK.check(); });
  on('#x', shutSheet);
}
/* choosing a picture: get and set are given, then is run when it is closed */
let avTab = null;
function avatarSheet(get, set, then) {
  const [a, c, f] = Avatar.parse(get()) || [0, 0, 0], put = (x, y, z) => { set([x, y, z].join('.')); savePref(); again(); }, again = () => { const y0 = $('.box').scrollTop; avatarSheet(get, set, then); $('.box').style.animation = 'none'; $('.box').scrollTop = y0; };
  const G0 = Avatar.GROUPS, tab = avTab == null || !G0[avTab] ? Math.max(0, G0.findIndex(g => g[1].includes(a))) : avTab;
  sheet(`<div class="avh"><div class="av3">${Avatar.pic(get())}</div><h2>${t('avatar')}</h2></div><div class="avg">${G0.map((g, i) => `<button data-ag="${i}" class="${i === tab ? 'on' : ''}">${t('ag_' + g[0])}</button>`).join('')}</div><div class="avs">${G0[tab][1].map(i => `<button data-a="${i}" class="${i === a ? 'on' : ''}" aria-label="${i + 1}">${Avatar.pic(i + '.' + c + '.0')}</button>`).join('')}</div>
  <h3>${t('avc')}</h3><div class="avc">${Avatar.BG.map((x, i) => `<button data-ac="${i}" class="${i === c ? 'on' : ''}" style="background:${x}" aria-label="${i + 1}"></button>`).join('')}</div>
  <h3>${t('avf')}</h3><div class="avs">${[...Array(Avatar.FN)].map((_, i) => `<button data-af="${i}" class="${i === f ? 'on' : ''}" aria-label="${i + 1}">${Avatar.pic([a, c, i].join('.'))}</button>`).join('')}</div><button class="btn" id="x">${t('done')}</button>`, true);
  on('[data-ag]', b => { avTab = +b.dataset.ag; again(); }, sheetEl);
  on('[data-a]', b => put(+b.dataset.a, c, f), sheetEl); on('[data-ac]', b => put(a, +b.dataset.ac, f), sheetEl); on('[data-af]', b => put(a, c, +b.dataset.af), sheetEl);
  on('#x', () => { avTab = null; closeSheet(); then && then(); });
}
const avBtn = (v, id, c) => `<button class="avb" ${id} style="--c:${c || '#fff'}" aria-label="${t('avatar')}">${v}</button>`;
/* Terms and Privacy: kept inside the game, so they open without internet */
let docShut = null;
function openDoc(k, after) {
  if (docShut) return;
  const d = document.createElement('div'); d.id = 'doc'; d.setAttribute('role', 'dialog');
  d.innerHTML = `<div class="bar"><button class="ic" aria-label="Back">${ICON.back}</button><h1>${t(k)}</h1></div><div class="tx">${Legal(k, pref.lang)}<button class="btn">${t('close')}</button></div>`;
  document.body.append(d);
  docShut = () => { docShut = null; d.remove(); after && after(); };
  $$('button', d).forEach(b => b.addEventListener('click', () => docShut && docShut()));
}
const modeHTML = () => `<div class="lbl" data-key="ml">${t('mode')}</div><div class="seg" data-sg="mode" data-key="ms"><button data-m="orig" class="${pref.mode === 'orig' ? 'on' : ''}">${t('orig')}</button><button data-m="custom" class="${pref.mode === 'custom' ? 'on' : ''}">${t('custom')}</button></div>
${pref.mode === 'custom' ? `<div class="lbl rl" data-key="rl"><span>${t('rulesOn')}: ${ruleKeys.filter(([k]) => pref.cr[k]).length + (pref.cr.mins ? 1 : 0)}/24</span><button data-r0>${t('alloff')}</button></div>
<div class="gh" data-key="g0">${t('r24')}</div><div class="seg" data-sg="mins" data-key="mins">${[0, 5, 10, 15].map(m => `<button data-mn="${m}" class="${(pref.cr.mins || 0) === m ? 'on' : ''}">${m ? m + ' ' + t('min') : t('nolimit')}</button>`).join('')}</div><p class="note l" data-key="mn">${t('r24s')}</p>${watchLine('mins')}`
  + ruleGroups.map(([g, l]) => `<div class="gh" data-key="${g}">${t(g)}</div>` + l.map(([r, k]) => `<div class="rr" data-key="r${r}"><button class="row ${pref.cr[r] ? 'on' : ''}" data-r="${r}"><span>${t(k)}<small>${t(k + 's')}</small></span><i class="sw"></i></button>${watchBtn(r)}</div>`).join('')).join('')
  + `<div class="gh" data-key="gs6">${t('soonT')}</div><div class="seg" data-sg="soon" data-key="soon">${[0, 10, 6].map(m => `<button data-so="${m}" class="${(pref.cr.soon || 0) === m ? 'on' : ''}">${m ? t('soonN').replace('{n}', m) : t('soon0')}</button>`).join('')}</div><p class="note l" data-key="sn6">${t('soonS')}</p>`
  + `<div class="gh" data-key="gp">${t('pzset')}</div><div class="seg" data-sg="pz" data-key="pz">${[0, 3, 1, 9].map(m => `<button data-pz="${m}" class="${(pref.cr.pz || 0) === m ? 'on' : ''}">${pzName(m)}</button>`).join('')}</div>${ROOM ? `<div class="lbl" data-key="pl">${t('pzmax')}</div><div class="seg" data-sg="pzt" data-key="pzt">${[1, 2, 5, 10].map(m => `<button data-pzt="${m}" class="${(pref.cr.pzt || 2) === m ? 'on' : ''}">${m} ${t('min')}</button>`).join('')}</div>` : ''}<p class="note l" data-key="pn">${t('pzsetS')}</p>` : ''}`;
const watchLine = k => `<button class="wl" data-dm="${k}">${ICON.play}${t('watch')}</button>`;
function bindMode(re) {
  on('[data-m]', b => { pref.mode = b.dataset.m; savePref(); re(); }, app);
  on('[data-r]', b => { setRule(pref.cr, b.dataset.r, !pref.cr[b.dataset.r]); savePref(); re(); }, app);
  on('[data-mn]', b => { pref.cr.mins = +b.dataset.mn; savePref(); re(); }, app);
  on('[data-so]', b => { pref.cr.soon = +b.dataset.so; savePref(); re(); }, app);
  on('[data-pz]', b => { pref.cr.pz = +b.dataset.pz; savePref(); re(); }, app); on('[data-pzt]', b => { pref.cr.pzt = +b.dataset.pzt; savePref(); re(); }, app);
  on('[data-dm]', b => demoSheet(b.dataset.dm), app);
  on('[data-r0]', () => { pref.cr = {}; savePref(); re(); }, app);
}
const lvSeg = (i, lv) => `<div class="seg lv" data-sg="lv${i}">${['easy', 'hard', 'master'].map(x => `<button data-i="${i}" data-sl-lv="${x}" class="${lv === x ? 'on' : ''}">${t(x)}</button>`).join('')}</div>`;
const tySeg = (i, ty, list) => `<div class="seg ty" data-sg="ty${i}">${list.map(([k, ic, lb]) => `<button data-i="${i}" data-ty="${k}" class="${ty === k ? 'on' : ''}" aria-label="${t(lb)}" aria-pressed="${ty === k}">${ICON[ic]}</button>`).join('')}</div>`;
const rulesNow = () => pref.mode === 'custom' ? L.tidy(pref.cr) : L.tidy({});
function countHTML() { return `<div class="lbl">${t('players')}</div><div class="seg" data-sg="n">${[2, 3, 4].map(n => `<button data-n="${n}" class="${pref.n === n ? 'on' : ''}">${n}</button>`).join('')}</div>`; }
function setup(kind) {
  const y = $('.scr') && screen === 'setup' ? $('.scr').scrollTop : 0, re = () => flow(() => setup(kind));
  let mid = '';
  if (kind === 'comp') mid = `<div class="row seat me">${avBtn(Avatar.pic(pref.av), 'id="av"', COL[pref.colour])}<span><input id="mynm" maxlength="14" value="${esc(pref.name)}" placeholder="${t('name')}" aria-label="${t('name')}"></span></div><div class="lbl">${t('colour')}</div><div class="cols">${[0, 1, 2, 3].map(c => `<button class="dot ${pref.colour === c ? 'on' : ''}" data-c="${c}" style="--c:${COL[c]}" aria-label="${c + 1}"></button>`).join('')}</div>
    <div class="lbl">${t('level')}</div><div class="seg" data-sg="lv"><button data-lv="easy" class="${pref.level === 'easy' ? 'on' : ''}">${t('easy')}</button><button data-lv="hard" class="${pref.level === 'hard' ? 'on' : ''}">${t('hard')}</button><button data-lv="master" class="${pref.level === 'master' ? 'on' : ''}">${t('master')}</button></div>`;
  else mid = meBtn() + `<div class="lbl">${t('who')}</div>` + pref.seats.map((s, i) => `<div class="row seat" data-key="s${i}">${s.t === 'human' ? avBtn(Avatar.pic(seatAv(i)), `data-av="${i}"`, COL[i]) : s.t === 'bot' ? `<i class="avb" style="--c:${COL[i]}">${Avatar.bot(s.lv)}</i>` : `<i class="dot" style="--c:${COL[i]};opacity:.35"></i>`}<span>${s.t === 'human' ? `<input data-nm="${i}" maxlength="14" value="${esc(pref.names[i] || '')}" placeholder="${t('player')} ${i + 1}" aria-label="${t('name')}">` : s.t === 'bot' ? lvSeg(i, s.lv) : `<em>${t('empty')}</em>`}</span>${tySeg(i, s.t, [['human', 'man', 'player'], ['bot', 'bot', 'comp'], ['off', 'no', 'empty']])}</div>`).join('') + `<p class="note" style="margin:2px 0">${t('whoS')}</p>`;
  show('setup', `<div class="scr">${band(kind, t(kind === 'comp' ? 'computer' : 'pass'))}${kind === 'comp' ? countHTML() : ''}${mid}${modeHTML()}<div class="push"><button class="btn" id="go">${t('start')}</button></div></div>`, () => shrink(kind));
  $('.scr').scrollTop = y; on('#me', b => openSheet(b, () => profile(() => { if (screen === 'setup') setup(kind); })));
  on('[data-n]', b => { pref.n = +b.dataset.n; savePref(); re(); }, app);
  on('[data-c]', b => { pref.colour = +b.dataset.c; savePref(); re(); }, app);
  on('[data-lv]', b => { pref.level = b.dataset.lv; savePref(); re(); }, app);
  on('#av', () => avatarSheet(() => pref.av, v => { pref.av = v; }, () => setup(kind)));
  on('[data-av]', b => { const i = +b.dataset.av; avatarSheet(() => seatAv(i), v => { pref.avs[i] = v; }, () => setup(kind)); }, app);
  if ($('#mynm')) $('#mynm').addEventListener('input', e => { pref.name = clean(e.target.value); savePref(); });
  $$('[data-nm]').forEach(i => i.addEventListener('input', () => { pref.names[i.dataset.nm] = clean(i.value); savePref(); }));
  on('[data-ty]', b => { pref.seats[+b.dataset.i].t = b.dataset.ty; savePref(); re(); }, app);
  on('[data-sl-lv]', b => { pref.seats[+b.dataset.i].lv = b.dataset.slLv; savePref(); re(); }, app);
  bindMode(re); on('#go', b => {
    if (kind === 'pass') {
      const a = pref.seats.filter(x => x.t !== 'off'); if (rulesNow().team && a.length !== 4) return toast(t('need4')); if (a.length < 2) return toast(t('need2'));
      if (!a.some(x => x.t === 'human')) return toast(t('need1'));
    }
    if (kind === 'comp' && rulesNow().team && pref.n !== 4) return toast(t('need4'));
    morph([[b, '#board', 'm-stage']], () => startLocal(kind)); });
}
function startLocal(kind) {
  if (shut()) return;
  let seats;
  if (kind === 'comp') {
    let c = 0;
    seats = L.SEATS[pref.n].map(s => (s + pref.colour) % 4).sort().map(s => s === pref.colour ? { seat: s, name: pref.name || t('player'), type: 'human', av: pref.av } : { seat: s, name: t('comp') + ' ' + (++c), type: 'bot' });
  } else {
    let c = 0;
    seats = pref.seats.map((x, i) => ({ x, i })).filter(o => o.x.t !== 'off').map(({ x, i }) => x.t === 'bot' ? { seat: i, name: t('comp') + ' ' + (++c), type: 'bot', level: x.lv } : { seat: i, name: pref.names[i] || t('player') + ' ' + (i + 1), type: 'human', av: seatAv(i) });
  }
  const eng = L.create(seats, rulesNow());
  eng.turn = kind === 'comp' ? seats.findIndex(s => s.type === 'human') : Math.floor(Math.random() * seats.length);
  openGame({ kind, eng, level: pref.level, me: kind === 'comp' ? pref.colour : soleHuman(seats) });
}
const soleHuman = seats => { const h = seats.filter(p => p.type === 'human'); return h.length === 1 ? h[0].seat : null; };
function resume(s) {
  if (shut()) return;
  s = JSON.parse(JSON.stringify(s)); if (s.eng) L.fix(s.eng);
  if (s.kind === 'comp' || s.kind === 'pass') openGame(s);
  else if (s.kind === 'host') { hostRoom(s.room); startHostGame(s.eng, s.seq); if (G) G.log = s.log; }
  else joinRoom(s.code, true);
}

/* ---------- game screen + presenter ---------- */
let G = null;   // {kind, eng, disp, me, level, seq, q, ...}
function openGame(o) {
  if (G) endGame();
  G = Object.assign({ q: [], busy: false, seq: 0, off: [], tm: 0 }, o);
  if (G.kind === 'host' || G.kind === 'client') G.id = G.kind[0] + ROOM.code; else if (!G.id) G.id = newId();
  G.disp = JSON.parse(JSON.stringify(G.eng.tokens)); G.shown = JSON.parse(JSON.stringify(G.eng));
  G.rot = G.me == null ? 0 : (4 - G.me) % 4;
  closeSheet();
  const online = G.kind === 'host' || G.kind === 'client';
  const name = t(custom(G.eng.rules) ? 'custom' : 'orig') + (custom(G.eng.rules) ? '' : ' Ludo'), code = online ? `${t('roomcode')} ${esc(ROOM.code)}` : name;
  const title = `<small>${online ? code : name}</small>` + (G.eng.rules.mins ? '<span id="clk"></span>' : `<span class="el">${ICON.watch}<b id="elt"></b></span>`);
  const at = v => (v - G.rot + 4) % 4;    // seat shown at view corner v
  const P = v => {
    const s = at(v), pl = G.eng.seats.find(x => x.seat === s), r = v > 1;
    if (!pl) return `<div class="pl none"></div>`;
    return `<div class="pl ${r ? 'r' : ''}" data-s="${s}" style="--c:${COL[s]}"><div class="pn"><div class="av"></div><div class="ct"></div><b></b><small></small></div><div class="slot"></div><div class="tm"></div></div>`;
  };
  show('game', `<div class="scr game"><div class="bar"><button class="ic" data-back aria-label="Back">${ICON.back}</button><h1 class="gt">${title}</h1><button class="ic" id="gp" aria-label="${t('pause')}">${ICON.pause}</button><button class="ic" id="gs" aria-label="${t('sound')}">${pref.mute ? ICON.mute : ICON.snd}</button><button class="ic" id="gh" aria-label="${t('gamerules')}">${ICON.list}</button></div>${toran()}
  <div class="mid"><div class="prow">${P(1)}${P(2)}</div><div class="bw"><div id="board">${boardSVG(G.rot, G.eng.rules, pref.bt)}</div></div><div class="prow">${P(0)}${P(3)}</div><div id="dice" class="dz${pref.dz} ${G.eng.rules.two ? 'two' : ''}" role="button" aria-label="${t('roll')}"><i class="halo"></i><i class="dsh"></i>${(G.eng.rules.two ? [0, 1] : [0]).map(cubeHTML).join('')}<i class="hand">${ICON.tapme}</i></div></div>
  <div class="emos"></div></div>`, askLeave);
  frame(); tools();
  G.toks = {};
  G.eng.seats.forEach(p => { G.toks[p.seat] = [0, 1, 2, 3].map(i => { const d = document.createElement('div'); d.className = 'tok'; d.innerHTML = '<i class="gs"></i>' + pawn(p.seat); d.addEventListener('click', () => tapToken(p.seat, i)); peek(d, p.seat, i); $('#board').append(d); return d; }); });
  on('#gs', b => { pref.mute = !pref.mute; savePref(); b.innerHTML = pref.mute ? ICON.mute : ICON.snd; music(); snd('on'); });
  on('#gh', b => openSheet(b, rulesSheet)); on('#gp', pauseBtn);
  if (online) on('.pl .av', (b, e) => { const p = G.eng.seats.find(x => x.seat === +b.closest('.pl').dataset.s); if (!p || p.type !== 'human' || p.pid === pid) return; e.stopPropagation(); openSheet(b, () => manSheet(p.pid), `.pl[data-s="${p.seat}"] .av`); });
  if (!online) { on('.pl .av', (b, e) => { e.stopPropagation(); const s = +b.closest('.pl').dataset.s; openSheet(b, () => seatSheet(s), `.pl[data-s="${s}"] .av`); }); if (!store.get('hint')) { store.set('hint', 1); setTimeout(() => G && toast(t('hint')), 900); } } on('#dice', tapDice); shakeDice(); on('.pl', b => { if (+b.dataset.s === L.cur(G.eng)) tapDice(); });
  G.dx = 0; G.dy = 0; layout(); setDice(G.eng.die || 6, true); if (G.eng.rules.two) setDice(G.eng.die2 || 6, true, 1);
  clock(true); gameTime();
  if (G.eng.over) { result(); return; }
  snd('start'); music();
  save(); refresh(); pump();
}
const PIPS = { 1: [5], 2: [1, 9], 3: [1, 5, 9], 4: [1, 3, 7, 9], 5: [1, 3, 5, 7, 9], 6: [1, 3, 4, 6, 7, 9] };
const FROT = { 1: [0, 0], 6: [0, 180], 2: [0, -90], 5: [0, 90], 3: [-90, 0], 4: [90, 0] };   // cube rotation that shows a face
const FACE = { 1: '', 6: 'rotateY(180deg)', 2: 'rotateY(90deg)', 5: 'rotateY(-90deg)', 3: 'rotateX(90deg)', 4: 'rotateX(-90deg)' };
const face = n => `<div class="f p${n}" style="transform:${FACE[n]} translateZ(calc(var(--D)/2)) scale(.3333)">${PIPS[n].map(p => `<i style="grid-area:${Math.ceil(p / 3)}/${(p - 1) % 3 + 1}"></i>`).join('')}</div>`;
/* turns a cube to a number; x and y add whole turns before it stops */
function turnCube(c, v, x, y, still) {
  c.dx = (c.dx || 0) + x; c.dy = (c.dy || 0) + y; c.style.transition = still ? 'none' : '';
  c.style.transform = `translateZ(calc(var(--D)/-2)) rotateX(${c.dx + FROT[v][0]}deg) rotateY(${c.dy + FROT[v][1]}deg)`;
}
function setDice(v, still, k) {
  const c = $$('#dice .cube')[k || 0]; if (!c) return;
  if (!still) { G.dx += 720; G.dy += 360 * (Math.random() < .5 ? 1 : 2); }
  c.style.transition = still ? 'none' : ''; c.style.transform = `translateZ(calc(var(--D)/-2)) rotateX(${G.dx + FROT[v][0]}deg) rotateY(${G.dy + FROT[v][1]}deg)`;
}
/* the frame round the board follows its design; the classic one takes the festival's colours */
function frame() { $('.bw').classList.toggle('dk', +pref.bt > 1); const q = BT[pref.bt] && BT[pref.bt].q, st = $('#board').style; q ? (st.setProperty('--frame', q[0]), st.setProperty('--frame2', q[1])) : (st.removeProperty('--frame'), st.removeProperty('--frame2')); }
/* the row under the board: chat and emojis in a room, big board, and how fast the computer plays */
function tools() {
  const e = $('.emos'), online = !local(); if (!e) return;
  e.innerHTML = (online && chatOn() ? `<button class="tb" id="gc" aria-label="${t('chat')}">${ICON.chat}<em hidden></em></button>` : '') + (online ? (canTalk() ? `<button class="tb mic" aria-label="${t('holdmic')}">${ICON.mic}</button>` : '') + recentE().slice(0, 3).map(i => `<button data-e="${i}" aria-label="${esc(emName(i))}">${EM[i][0]}</button>`).join('') + `<button class="tb" id="ge" aria-label="${t('emoT')}">${ICON.smile}</button>` : '')
    + `<button class="tb ${G.zoom ? 'on' : ''}" id="gz" aria-label="${t('big')}">${ICON.zoom}${online ? '' : `<span>${t('big')}</span>`}</button>` + (!online && G.eng.seats.some(p => p.type === 'bot') ? `<button class="tb" id="gv" aria-label="${t('speed')}">${ICON.bot}<span>${t(pref.speed)}</span></button>` : '');
  on('[data-e]', b => { ROOM.to = null; sendEmoji(+b.dataset.e); }, e); on('#ge', b => openSheet(b, emojiSheet)); bindMic($('.mic', e));
  on('#gc', b => openSheet(b, chatSheet)); on('#gz', () => { G.zoom = !G.zoom; tools(); focus(); });
  on('#gv', () => { pref.speed = { slow: 'normal', normal: 'fast', fast: 'slow' }[pref.speed] || 'normal'; savePref(); tools(); });
  unread();
}
function layout() {
  if (screen !== 'game') return;
  const m = $('.mid'), H = m.clientHeight, B = Math.max(195, Math.floor(Math.min(innerWidth - 16, 660, H - 78 * 2 - 38) / 15) * 15), ch = Math.max(74, Math.min(120, Math.floor((H - B - 38) / 2))), st = m.style;
  const D = Math.round(Math.max(B < 290 ? 38 : 44, Math.min(ch - 28, B * .16, 76)));
  st.setProperty('--B', B + 'px'); st.setProperty('--u', B / 15 + 'px'); st.setProperty('--ch', ch + 'px'); st.setProperty('--D', D + 'px'); G.u = B / 15;
  place(true); placeDice(true); focus();
}
/* big board: the part where something can happen fills the frame */
function focus() {
  const g = G, bd = $('#board'); if (!g || !bd) return;
  $('.bw').classList.toggle('z', !!g.zoom); $('.bw').classList.toggle('z3', !!g.zoom); if (!g.zoom) { bd.style.transform = ''; return; }
  const c = [], add = (s, i, p) => c.push(turnCell(cellOf(s, i, p), g.rot));
  if (g.moving) add(g.moving[0], g.moving[1], g.disp[g.moving[0]][g.moving[1]]);
  else if (!g.busy && g.eng.phase === 'move') { const a = L.actor(g.eng); L.actions(g.eng).forEach(x => { add(a, x.i, g.disp[a][x.i]); add(a, x.i, x.path[x.path.length - 1]); }); }
  if (!c.length) { const a = L.actor(g.shown); g.disp[a].forEach((p, i) => { if (p >= 0 && p < 56) add(a, i, p); }); }
  if (!c.length) c.push(...[[4, 4], [10, 10]]);
  const X = c.map(q => q[0]), Y = c.map(q => q[1]), x0 = Math.min(...X), x1 = Math.max(...X) + 1, y0 = Math.min(...Y), y1 = Math.max(...Y) + 1, k = Math.max(1.22, Math.min(1.9, 15 / (Math.max(x1 - x0, y1 - y0) + 3)));
  const off = (a, b) => Math.max(15 - 15 * k, Math.min(0, 7.5 - (a + b) / 2 * k)) * g.u;
  bd.style.transform = `translate(${off(x0, x1)}px,${off(y0, y1)}px) scale(${k})`;
}
addEventListener('resize', () => G && layout());
function place(instant, o) {
  const at = {}, g0 = o || G;
  for (const p of g0.eng.seats) g0.disp[p.seat].forEach((pos, i) => {
    const c = turnCell(cellOf(p.seat, i, pos), g0.rot), key = pos === -1 || pos === 56 ? 'y' + p.seat + i : c.join();
    (at[key] = at[key] || []).push([p.seat, i, c, pos]);
  });
  for (const k in at) {
    const g = at[k], n = g.length;
    g.forEach(([s, i, c, pos], j) => {
      const el = g0.toks[s][i], mv = g0.moving && g0.moving[0] === s && (g0.moving[1] === i || g0.moving[2] === i);
      el.classList.toggle('sh', !!(g0.shown.shield && g0.shown.shield[s][i]) && pos >= 0 && pos < 56);
      let sc = pos === -1 ? 1.12 : pos === 56 ? .56 : 1, ox = 0, oy = 0;
      if (n > 1 && !mv) {
        const per = n > 4 ? 3 : 2, rows = Math.ceil(n / per), inRow = Math.min(per, n - Math.floor(j / per) * per);
        sc = n > 4 ? .5 : n > 2 ? .6 : .72; ox = ((j % per) - (inRow - 1) / 2) * (n > 4 ? .32 : .44); oy = (Math.floor(j / per) - (rows - 1) / 2) * .4 + .06;
      }
      if (mv && g0.moving[2] >= 0) { ox = g0.moving[1] === i ? -.2 : .2; sc = .85; }
      if (instant) el.style.transition = 'none';
      el.style.transform = `translate(${(c[0] + ox) * g0.u}px,${(c[1] + oy) * g0.u}px) scale(${sc})`;
      el.style.zIndex = mv ? 60 : Math.round((c[1] + oy) * 3) + 2 + (el.classList.contains('can') ? 50 : 0);
      if (instant) { el.offsetWidth; el.style.transition = ''; }
    });
  }
}
function placeDice(instant) {
  const d = $('#dice'), sl = $(`.pl[data-s="${L.cur(G.shown)}"] .slot`); if (!d || !sl) return;
  const a = sl.getBoundingClientRect(), b = $('.mid').getBoundingClientRect();
  if (instant) d.style.transition = 'none';
  d.style.transform = `translate(${a.left - b.left + 6}px,${a.top - b.top + 6}px)`;
  if (instant) { d.offsetWidth; d.style.transition = ''; }
}
const local = () => G.kind === 'pass' || G.kind === 'comp';
const mine = seat => { const p = G.eng.seats.find(x => x.seat === seat); return p.type === 'human' && (local() || seat === G.me); };
/* change a seat between player and computer while the game is on */
function seatSheet(seat) {
  const p = G.eng.seats.find(x => x.seat === seat), lv = p.level || G.level || 'hard';
  sheet(`<h2>${esc(p.name)}</h2>${p.type === 'human' ? `<label class="row" data-key="nm">${avBtn(pic(p), 'id="sa"', COL[seat])}<input id="sn" maxlength="14" value="${esc(p.name)}" aria-label="${t('name')}"></label>` : ''}
  <div class="seg" data-sg="st"><button data-t="human" class="${p.type === 'human' ? 'on' : ''}">${t('player')}</button><button data-t="bot" class="${p.type === 'bot' ? 'on' : ''}">${t('comp')}</button></div>
  ${p.type === 'bot' ? `<h3 data-key="lh">${t('level')}</h3><div class="seg" data-sg="sl" data-key="ls"><button data-v="easy" class="${lv === 'easy' ? 'on' : ''}">${t('easy')}</button><button data-v="hard" class="${lv === 'hard' ? 'on' : ''}">${t('hard')}</button><button data-v="master" class="${lv === 'master' ? 'on' : ''}">${t('master')}</button></div>` : ''}<button class="btn" id="x">${t('done')}</button>`);
  $('.box').style.animation = 'none';
  const from = `.pl[data-s="${seat}"] .av`, re = () => { save(); refresh(); if (!G.busy) drive(); flow(() => seatSheet(seat)); sheetFrom = from; };
  on('#x', shutSheet); on('#sa', (b, e) => { e.preventDefault(); avatarSheet(() => p.av || seatAv(seat), v => { p.av = v; if (G.kind === 'comp') pref.av = v; else pref.avs[seat] = v; }, () => { save(); refresh(); seatSheet(seat); sheetFrom = from; }); });
  const sn = $('#sn'); if (sn) sn.addEventListener('input', () => { const v = clean(sn.value); if (v) { p.name = v; $('.box h2').textContent = v; save(); refresh(); } });
  on('[data-v]', b => { p.level = b.dataset.v; re(); }, sheetEl);
  on('[data-t]', b => {
    if (b.dataset.t === p.type) return;
    if (b.dataset.t === 'bot') { if (G.eng.seats.filter(x => x.type === 'human').length < 2) return toast(t('need1')); p.level = lv; }
    p.type = b.dataset.t; { const w = t(p.type === 'bot' ? 'comp' : 'player'); let n = 1; while (G.eng.seats.some(x => x !== p && x.name === w + ' ' + n)) n++; p.name = w + ' ' + n; } re();
  }, sheetEl);
}
const pic = p => p.type === 'bot' ? Avatar.bot(p.level || G && G.level || 'hard') : Avatar.pic(p.av || seatAv(p.seat));
function refresh() {
  if (!G || screen !== 'game') return;
  const idle = !G.busy && !G.q.length && !G.eng.over, s = L.cur(G.shown), my = idle && mine(s) && !G.wait;
  const places = standing(G.shown);
  G.eng.seats.forEach(p => {
    const e = $(`.pl[data-s="${p.seat}"]`), act = p.seat === s && !G.eng.over, rk = G.shown.ranks.indexOf(p.seat), off = G.off.includes(p.seat);
    e.classList.toggle('act', act); e.classList.toggle('off', off || rk >= 0 && !G.eng.over);
    const ak = [p.type, p.av, p.level, rk].join(); if ($('.av', e).dataset.k !== ak) { $('.av', e).dataset.k = ak; $('.av', e).innerHTML = pic(p) + (rk >= 0 ? `<em class="rkb k${rk + 1}">${trophy(rk + 1)}</em>` : ''); }
    { const w = places[p.seat]; let z = $('.plc', e); if (rk >= 0 || !w) { if (z) z.remove(); } else { if (!z) { z = document.createElement('i'); $('.av', e).append(z); } z.className = 'plc c' + w; z.textContent = w; } }
    cupOn(p.seat, rk);
    const kc = [0, 1, 2, 3].map(o => [o, kmOf(G.shown, p.seat, o)]).filter(x => x[1]), known = kc.reduce((a, x) => a + x[1], 0), all = G.shown.kills[p.seat] || 0;
    { const h = `<span>${ICON.hm}${G.shown.tokens[p.seat].filter(x => x === 56).length}</span><span class="kc">${kc.length && known >= all ? '' : ICON.hit}${kc.length && known >= all ? kc.map(([o, n]) => `<i style="--c:${COL[o]}">${n}</i>`).join('') : all}</span>`, c = $('.ct', e); if (c.dataset.h !== h) { c.dataset.h = h; c.innerHTML = h; }
      let z = $('.rcb', e); if (!z) { z = document.createElement('span'); z.className = 'rcb'; z.innerHTML = ICON.die + '<b></b>'; e.append(z); } $('b', z).textContent = num0((G.shown.rc || {})[p.seat]); }
    $('.pn>b', e).textContent = p.name; if (G.eng.rules.team && !$('.tg', e)) { const g = document.createElement('i'); g.className = 'tg t' + p.seat % 2; g.textContent = p.seat % 2 ? 'B' : 'A'; $('.av', e).append(g); }
    let st = '';
    if (off) st = t('offline'); else if (act) st = my ? t(G.eng.phase === 'move' ? G.eng.rules.mustKill && L.actions(G.eng).some(a => L.hits(G.eng, a)) ? 'must' : 'pick' : G.shown.tries && G.eng.rules.try3 ? 'try' + (G.shown.tries + 1) : 'roll') : t('think');
        if (G.eng.rules.mins) { let z = $('.ptb', e); if (!z) { z = document.createElement('u'); z.className = 'ptb'; $('.av', e).append(z); } z.textContent = L.score(G.shown, p.seat); }
    const tray = act && G.shown.dice && G.shown.dice.length && (G.shown.dice.length > 1 || G.eng.rules.two || G.eng.rules.bank6);
    const sl = $('.slot', e), lk = act ? '' : (G.lastd || {})[p.seat] || ''; if (sl.dataset.k !== String(lk)) { sl.dataset.k = lk; sl.innerHTML = lk ? String(lk).split('').map(n => pip(+n)).join('') : ''; }
    if (tray) $('small', e).innerHTML = G.shown.dice.map(pip).join(''); else $('small', e).textContent = st || '\u00a0';
    const tm = $('.tm', e), key = act && idle && (!local() || G.eng.rules.turn15) && p.type === 'human' ? G.seq + '' : '';
    if (tm.dataset.k !== key) { tm.dataset.k = key; tm.innerHTML = key ? `<i style="animation-duration:${turnSec()}s"></i>` : ''; }
  });
  $('#dice').classList.toggle('go', my && G.eng.phase === 'roll');
  if (idle) { if (my && G.prev !== s && (!local() || G.eng.seats.some(p => p.type === 'bot'))) { snd('turn'); if (!local()) buzz(35); } G.prev = s; }
  const tk = my && (!local() || G.eng.rules.turn15) ? G.seq : -1;            // last five seconds of an online turn tick
  if (tk !== G.tk) { G.tk = tk; clearInterval(G.ti); let n = 0; if (tk >= 0) { const g = G; g.ti = setInterval(() => { if (G !== g) return clearInterval(g.ti); if (held(g)) return; if (++n >= turnSec()) return clearInterval(g.ti); if (n >= turnSec() - 5) snd('tick'); }, 1000); } }
  const can = my && G.eng.phase === 'move' ? L.movable(G.eng) : [];
  const who = L.actor(G.eng);
  for (const x in G.toks) G.toks[x].forEach((el, i) => el.classList.toggle('can', +x === who && can.includes(i)));
  $$('#board>.tgt').forEach(e => e.remove());
  if (can.length && pref.glow) {                  // where the tokens can stop, and whom they can capture
    const seen = {};
    L.actions(G.eng).forEach(a => {
      const to = a.path[a.path.length - 1], c = turnCell(cellOf(who, a.i, to), G.rot), hit = L.hits(G.eng, a), k = c.join(); if (seen[k]) return; seen[k] = 1;
      const e = document.createElement('i'); e.className = 'tgt' + (hit ? ' hit' : to === 56 ? ' hme' : ''); e.style.cssText = `left:${c[0] * G.u}px;top:${c[1] * G.u}px;--c:${COL[who]}`; $('#board').append(e);
    });
  }
  $('.bw').classList.toggle('pickm', can.length > 0); $('.mid').classList.toggle('hold', !!G.pz);
  closePick();
  place(); focus();
}
/* who is ahead right now: 1 for the player whose tokens have come furthest; nobody has a place before the first token is out */
function standing(st) {
  if (st.rules.team) return {};
  const v = st.seats.filter(p => !st.ranks.includes(p.seat)).map(p => [p.seat, st.rules.mins ? L.score(st, p.seat) : st.tokens[p.seat].reduce((a, x) => a + (x === 56 ? 70 : x === 60 ? 0 : x + 1), 0)]), out = {};
  if (!v.some(x => x[1] > 0)) return out; v.forEach(x => { out[x[0]] = 1 + st.ranks.length + v.filter(y => y[1] > x[1]).length; }); return out;
}
const TRC = [['#fff3b0', '#ffc93c', '#c98a10'], ['#ffffff', '#c3d0dc', '#7d8fa0'], ['#ffd9b0', '#d98a4a', '#8f4d1c'], ['#d9f3ee', '#4fa9a4', '#1d6764']];
/* a cup for the first three, a medal for the fourth; the number is on it */
function trophy(n) {
  const [a, b, c] = TRC[n - 1] || TRC[3], id = 'tr' + n;
  return `<svg class="tro" viewBox="0 0 64 72" aria-label="${n}"><defs><linearGradient id="${id}"><stop offset="0" stop-color="${a}"/><stop offset=".45" stop-color="${b}"/><stop offset="1" stop-color="${c}"/></linearGradient></defs>` + (n < 4 ?
    `<path d="M15 12H4c0 15 6 22 17 23M49 12h11c0 15-6 22-17 23" fill="none" stroke="${c}" stroke-width="5" stroke-linecap="round"/><path d="M13 5h38c0 24-6 38-19 38S13 29 13 5z" fill="url(#${id})" stroke="${c}" stroke-width="2"/><path d="M28 42h8v11h-8z" fill="${c}"/><path d="M17 53h30l4 14H13z" fill="url(#${id})" stroke="${c}" stroke-width="2"/><path d="M19 9c0 12 2 20 6 26" fill="none" stroke="#fff" stroke-width="3.500" stroke-linecap="round" opacity=".7"/>` :
    `<path d="M18 2l14 26L46 2H36l-4 9-4-9z" fill="#c8321a"/><circle cx="32" cy="44" r="22" fill="url(#${id})" stroke="${c}" stroke-width="3"/>`)
    + `<text x="32" y="${n < 4 ? 33 : 53}" text-anchor="middle" font-family="Baloo,sans-serif" font-weight="800" font-size="${n < 4 ? 26 : 27}" fill="#2b1a00">${n}</text></svg>`;
}
/* a player who is home gets his trophy in his own empty yard, big, for the rest of the game */
function cupOn(seat, rk) {
  const o = $(`#board>.wcup[data-s="${seat}"]`); if (rk < 0 || G.eng.rules.team) { if (o) o.remove(); return; } if (o) return;
  const c = turnCell([2.5, 11.5], (seat + G.rot) % 4), e = document.createElement('div'); e.className = 'wcup w' + (rk + 1); e.dataset.s = seat; e.style.cssText = `left:${(c[0] + .5) / 15 * 100}%;top:${(c[1] + .5) / 15 * 100}%;--c:${COL[seat]}`; e.innerHTML = `<i></i>${trophy(rk + 1)}`; $('#board').append(e);
}
const turnSec = () => G.eng.rules.turn15 ? 15 : 20;
const pip = n => `<svg class="md" viewBox="0 0 24 24"><rect x="1" y="1" width="22" height="22" rx="6" fill="#fff8e8"/>${PIPS[n].map(p => `<circle cx="${6 + 6 * ((p - 1) % 3)}" cy="${6 * Math.ceil(p / 3)}" r="2.300" fill="${n === 1 ? '#dc2f38' : '#1c1c22'}"/>`).join('')}</svg>`;
/* one token, several ways to move it: ask which */
const closePick = () => { const e = $('#pick'); if (e) e.remove(); };
function askPick(s, i, list) {
  closePick(); snd('tap');
  const c = turnCell(cellOf(s, i, G.disp[s][i]), G.rot), d = document.createElement('div'); d.id = 'pick';
  d.innerHTML = list.map(a => `<button data-k="${a.key}">${pip(a.d)}<span>${a.m === 'p' ? '×2' : a.m === 'b' ? '↩' : ''}</span></button>`).join('');
  $('#board').append(d);
  const w = d.offsetWidth, h = d.offsetHeight, B = G.u * 15, x = Math.max(0, Math.min(B - w, (c[0] + .5) * G.u - w / 2)), y = c[1] * G.u - h - G.u * .7;
  d.style.left = x + 'px'; d.style.top = (y < 0 ? (c[1] + 1.4) * G.u : y) + 'px';
  $$('button', d).forEach(b => b.addEventListener('click', e => { e.stopPropagation(); const k = b.dataset.k; closePick(); if (ready()) act('move', k); }));
}
/* ---------- when the game began, how long it was played, when it ended ----------
   tm: s start and e end (real time), p time played without pauses (ms), r rolls */
const timeOf = eng => { const x = eng.tm; if (!x || ![x.s, x.e, x.p, x.r].every(Number.isFinite)) eng.tm = { s: nowMs(), e: 0, p: 0, r: 0 }; return eng.tm; };
const mmss = ms => { const s = Math.floor(ms / 1000), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60; return (h ? h + ':' + String(m).padStart(2, '0') : m) + ':' + String(s % 60).padStart(2, '0'); };
function longTime(ms) { const s = Math.max(0, Math.round(ms / 1000)), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60; return [h && h + ' ' + t('uH'), (m || h) && m + ' ' + t('uM'), !h && s % 60 + ' ' + t('uS')].filter(Boolean).join(' '); }
const LOC = () => ({ gu: 'gu-IN-u-nu-latn', hi: 'hi-IN-u-nu-latn' })[pref.lang] || 'en-IN';
const hour = ms => new Date(ms).toLocaleTimeString(LOC(), { hour: 'numeric', minute: '2-digit' });
const day = ms => new Date(ms).toLocaleDateString(LOC(), { day: 'numeric', month: 'short' });
function timeHTML(x, end) {
  const e = x.e || end || nowMs(), other = day(x.s) !== day(e), f = v => `<b>${hour(v)}</b>${other ? `<i>${day(v)}</i>` : ''}`;
  return `<div class="tmx"><div><small>${t('tmS')}</small>${f(x.s)}</div><div><small>${t(x.e ? 'tmE' : 'tmN')}</small>${f(e)}</div><div class="hi"><small>${t('tmT')}</small><b>${longTime(x.p)}</b></div></div>${e - x.s - x.p > 60000 ? `<p class="note l">${t('tmB').replace('{t}', longTime(e - x.s))}</p>` : ''}`;
}
function gameTime() {
  const g = G; clearInterval(g.ek); timeOf(g.eng); let last = Date.now();
  const draw = () => { const e = $('#elt'); if (e) e.textContent = mmss(g.eng.tm.p); };
  draw(); g.ek = setInterval(() => { const n = Date.now(), dt = Math.min(1500, n - last); last = n; if (G !== g || g.eng.over) return clearInterval(g.ek); if (held(g)) return; timeOf(g.eng).p += dt; { const c = L.cur(g.eng), q = g.eng.tt = g.eng.tt || {}; q[c] = num0(q[c]) + dt; } draw(); }, 500);
}
const solo0 = g => g.kind === 'pass' ? soleHuman(g.eng.seats) : g.me;
/* finished games: the last 30, newest first */
let HIST = store.get('hist', []); if (!Array.isArray(HIST)) HIST = [];
function finish() {
  const g = G, x = timeOf(g.eng); if (!x.e) x.e = nowMs(); if (g.logged) return; g.logged = true;
  const id = g.id + x.s; if (HIST.some(h => h.id === id)) return;
  HIST = [{ id, s: x.s, e: x.e, p: x.p, m: solo0(g), tm: g.eng.rules.team ? 1 : 0, c: custom(g.eng.rules) ? 1 : 0, o: g.kind === 'host' || g.kind === 'client' ? 1 : 0, r: g.eng.ranks.map(s => { const q = g.eng.seats.find(z => z.seat === s); return [s, q.name, g.eng.kills[s] || 0]; }) }].concat(HIST).slice(0, 30); store.set('hist', HIST);
}
/* timed games: the phone that runs the game counts the time, the others follow it */
function clock(now) {
  const g = G; if (!g || !g.eng.rules.mins) return;
  clearInterval(g.ck); let last = Date.now();
  const draw = () => { const e = $('#clk'), s = Math.max(0, Math.ceil(g.eng.left / 1000)); if (e) { e.textContent = Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); e.classList.toggle('low', s <= 30); } };
  draw();
  g.ck = setInterval(() => {
    const n = Date.now(), dt = Math.min(1000, n - last); last = n;
    if (G !== g || g.eng.over) return clearInterval(g.ck);
    if (held(g)) return;
    const was = g.eng.left; g.eng.left = Math.max(0, was - dt); draw();
    if (Math.ceil(was / 1000) !== Math.ceil(g.eng.left / 1000) && g.eng.left < 6000 && g.eng.left > 0) snd('tick');
    if (!g.eng.left && g.kind !== 'client' && !g.busy && !g.q.length) apply(L.timeUp(g.eng));
  }, 250);
}
function flash(m, ms) { const e = document.createElement('div'); e.className = 'msg'; e.textContent = m; $('.bw').append(e); setTimeout(() => e.remove(), ms || 800); }

/* ---------- moves with depth: thrown dice, three kinds of capture, stars ---------- */
const FX = () => matchMedia('(prefers-reduced-motion:reduce)').matches ? 'off' : pref.fx;
const alive = g => g === G || g === DM;
const puff = (host, x, y, cls, frames, o) => { const e = document.createElement('i'); e.className = cls; e.style.left = x + 'px'; e.style.top = y + 'px'; host.append(e); const a = e.animate(frames, Object.assign({ fill: 'forwards', easing: 'cubic-bezier(.1,.7,.3,1)' }, o)); a.onfinish = () => e.remove(); setTimeout(() => e.remove(), (o.duration + (o.delay || 0)) * 2 + 500); return e; };
function burst(host, x, y, u, cols, n, star) {
  puff(host, x, y, 'ring', [{ transform: 'translate(-50%,-50%) scale(.3)', opacity: .9 }, { transform: 'translate(-50%,-50%) scale(1)', opacity: 0 }], { duration: 420 });
  for (let i = 0; i < n; i++) {
    const a = i / n * 6.283 + Math.random() * .4, d = u * (1.3 + Math.random() * 1.2), z = .6 + Math.random() * .7;
    puff(host, x, y, star ? 'pt st' : 'pt', [{ transform: `translate(-50%,-50%) scale(${z})`, opacity: 1 }, { transform: `translate(calc(-50% + ${Math.cos(a) * d}px),calc(-50% + ${Math.sin(a) * d}px)) rotate(${Math.random() * 400}deg) scale(${z * .3})`, opacity: 0 }], { duration: 480 + Math.random() * 260 }).style.setProperty('--c', cols[i % cols.length]);
  }
}
/* the dice fly off the player's card, tumble across the board and come back */
async function throwDice(e, pace) {
  const g = G, d = $('#dice'), b = $('.bw').getBoundingClientRect(), m = $('.mid').getBoundingClientRect(), home = d.style.transform, D = d.offsetWidth, T = 620 * pace;
  const p = /translate\(([-\d.]+)px, ?([-\d.]+)px\)/.exec(home); if (!p) return;
  const x0 = +p[1], y0 = +p[2], q = k => b.width * (.5 + (Math.random() - .5) * k) - D / 2, x1 = b.left - m.left + q(.34), y1 = b.top - m.top + q(.34), at = (k, z) => `translate(${x0 + (x1 - x0) * k}px,${y0 + (y1 - y0) * k}px) scale(${z})`;
  $$('#dice .cube').forEach((c, k) => { c.style.transition = `transform ${T * .94}ms cubic-bezier(.18,.6,.35,1)`; });
  setDice(e.v); if (e.w) setDice(e.w, false, 1);
  const a = d.animate([{ transform: home, easing: 'ease-out' }, { transform: at(.42, 1.75), offset: .3, easing: 'ease-in' }, { transform: at(.72, 1.12), offset: .52, easing: 'ease-out' }, { transform: at(.87, 1.42), offset: .68, easing: 'ease-in' }, { transform: at(.95, 1.12), offset: .82, easing: 'ease-out' }, { transform: at(.98, 1.2), offset: .9, easing: 'ease-in' }, { transform: at(1, 1.12) }], { duration: T, fill: 'forwards' });
  $('.dsh', d).animate([{ transform: 'translate(4%,8%) scale(.9)', opacity: .5 }, { transform: 'translate(34%,46%) scale(.62)', opacity: .22, offset: .3 }, { transform: 'translate(4%,8%) scale(.95)', opacity: .5, offset: .52 }, { transform: 'translate(18%,24%) scale(.75)', opacity: .3, offset: .68 }, { transform: 'translate(4%,8%) scale(.95)', opacity: .5 }], { duration: T });
  // it hits the board twice: a ring of light and a small knock
  const hit = (z, big) => sleep(T * z).then(() => { if (G !== g) return; const u = g.u, x = (x0 + (x1 - x0) * .72 + D / 2 - (b.left - m.left)), y = y0 + (y1 - y0) * .72 + D / 2 - (b.top - m.top); if (pref.fx === 'full') puff($('.bw'), x + (big ? 0 : u), y + D * .3, 'ring rd', [{ transform: 'translate(-50%,-50%) scale(.25)', opacity: .8 }, { transform: 'translate(-50%,-50%) scale(' + (big ? .8 : .5) + ')', opacity: 0 }], { duration: 340 }); $('.bw').animate([{ transform: 'none' }, { transform: `translateY(${big ? 3 : 1.5}px)` }, { transform: 'none' }], { duration: 110 }); buzz(big ? 14 : 7); });
  hit(.52, true); hit(.82);
  await sleep(T); if (G !== g) return; numUp(e, pace); await sleep(330 * pace); if (G !== g) return;
  const z = d.animate([{ transform: at(1, 1.12) }, { transform: home }], { duration: 190 * pace, easing: 'cubic-bezier(.4,0,.2,1)', fill: 'forwards' });
  await sleep(190 * pace); a.cancel(); z.cancel(); $$('#dice .cube').forEach(c => { c.style.transition = 'none'; });
}
/* the number that came, big and in the player's colour; a 6 gets gold and sparks */
function numUp(e, pace) {
  const six = e.v === 6 && (!e.w || e.w === 6), d = $('#dice'), r = d.getBoundingClientRect(), b = $('.bw').getBoundingClientRect(), n = document.createElement('b'); n.className = 'num' + (six ? ' six' : ''); n.style.setProperty('--c', COL[e.s]); n.textContent = e.w ? e.v + ' + ' + e.w : e.v;
  n.style.left = r.left + r.width / 2 - b.left + 'px'; n.style.top = r.top - b.top - 6 + 'px'; $('.bw').append(n); setTimeout(() => n.remove(), 900 * pace + 200); d.classList.toggle('six', six); d.classList.add('lit'); setTimeout(() => d.classList.remove('lit', 'six'), 1300);
  if (six && pref.fx === 'full') burst($('.bw'), r.left + r.width / 2 - b.left, r.top + r.height / 2 - b.top, G.u * 1.2, ['#ffd34d', '#fff', '#f5a524'], 12, true);
}
/* one token captures another: smash from above, a push that slides it home, or a spin through the air */
async function killFx(g, e, pace, bw) {
  const u = g.u, bd = $('.bdy', bw) || $('#board', bw), cell = p => turnCell(cellOf(e.s, e.i, p), g.rot), c = cell(e.from), y = cell(-1), el = g.toks[e.s][e.i], sv = $('svg', el), cx = (c[0] + .5) * u, cy = (c[1] + .5) * u;
  const full = pref.fx === 'full', big = full && e.from >= 32 && !g.zoom, k = pace * (big ? 1.5 : 1), kinds = ['smash', 'slide', 'spin', 'shatter'].filter(x => x !== g.lastFx), kind = g.lastFx = e.kind || kinds[Math.floor(Math.random() * kinds.length)];
  const hit = e.by == null ? [] : g.disp[e.by].map((p, i) => i).filter(i => { const p = g.disp[e.by][i], q = p >= 0 && turnCell(cellOf(e.by, i, p), g.rot); return q && q[0] === c[0] && q[1] === c[1]; }).map(i => $('svg', g.toks[e.by][i]));
  const T = (q, z) => `translate(${q[0] * u}px,${q[1] * u}px) scale(${z})`, dir = y[0] > c[0] ? 1 : -1, nap = ms => sleep(ms * k);
  el.style.zIndex = 75; el.style.transition = 'none';
  let zoom = null;
  if (big) { bw.classList.add('z'); bd.style.transformOrigin = `${cx}px ${cy}px`; zoom = bd.animate([{ transform: 'none' }, { transform: 'scale(1.8)' }], { duration: 260, easing: 'cubic-bezier(.3,.8,.3,1)', fill: 'forwards' }); snd('slow'); await sleep(300); }
  const tilt = () => { bw.animate([{ transform: 'none' }, { transform: `perspective(700px) rotateX(${cy > 7.5 * u ? -9 : 9}deg) rotateY(${cx > 7.5 * u ? 9 : -9}deg) scale(.975)` }, { transform: `perspective(700px) rotateX(${cy > 7.5 * u ? 4 : -4}deg) rotateY(${cx > 7.5 * u ? -4 : 4}deg)` }, { transform: 'none' }], { duration: 440 * pace, easing: 'ease-out' }); };
  const land = n => { snd('kill'); snd(n); buzz([40, 40, 80]); if (g === G) { flash(t('captured'), 800 * k); const m = $('.msg'); if (m) m.style.top = cy < 7.5 * u ? '86%' : '14%'; } tilt(); burst(bd, cx, cy, u, [COL[e.s], LT[e.s], '#fff'], full ? 12 : 7); };
  const quake = () => uproar(g, cx, cy, k, [el].concat(e.by == null ? [] : g.toks[e.by]), bd);
  if (kind === 'smash') {
    hit.forEach(x => x.animate([{ transform: 'none', easing: 'ease-out' }, { transform: 'translateY(-230%) scale(1.7) rotate(360deg)', offset: .6, easing: 'ease-in' }, { transform: 'translateY(8%) scale(1.35,.74) rotate(360deg)', offset: .88 }, { transform: 'rotate(360deg)' }], { duration: 500 * k }));
    await nap(425); if (!alive(g)) return; land('smash'); quake();
    sv.animate([{ transform: 'none' }, { transform: 'translateY(6%) scale(1.8,.16)', offset: .14 }, { transform: 'translateY(6%) scale(1.8,.16)', offset: .62 }, { transform: 'scale(.8,1.35)', offset: .84 }, { transform: 'none' }], { duration: 460 * k });
    await nap(430);
  } else if (kind === 'shatter') {      // it breaks into pieces that hang in the air, turn, and close up again
    hit.forEach(x => x.animate([{ transform: 'none' }, { transform: `translate(${-dir * 60}%,-60%) rotate(${-dir * 40}deg) scale(1.2)`, offset: .5, easing: 'ease-in' }, { transform: `translate(${dir * 20}%,0) rotate(${dir * 30}deg) scale(1.15)`, offset: .75 }, { transform: 'none' }], { duration: 440 * k }));
    await nap(320); if (!alive(g)) return; land('smash'); quake(); sv.style.opacity = 0;
    const cut = ['0 0,55% 0,46% 38%,0 46%', '55% 0,100% 0,100% 48%,46% 38%', '0 46%,46% 38%,52% 100%,0 100%', '46% 38%,100% 48%,100% 100%,52% 100%'], out = [[-95, -80, -210], [90, -95, 190], [-80, 40, 160], [95, 30, -240]];
    const bits = cut.map((q, n) => { const c2 = sv.cloneNode(true); c2.style.cssText = `opacity:1;clip-path:polygon(${q})`; el.append(c2); c2.animate([{ transform: 'none', easing: 'cubic-bezier(.1,.8,.3,1)' }, { transform: `translate(${out[n][0]}%,${out[n][1]}%) rotate(${out[n][2]}deg) scale(1.15)`, offset: .5, easing: 'cubic-bezier(.6,0,.8,.3)' }, { transform: 'none' }], { duration: 620 * k, fill: 'forwards' }); return c2; });
    await nap(620); bits.forEach(x => x.remove()); sv.style.opacity = '';
  } else {
    hit.forEach(x => x.animate([{ transform: 'none' }, { transform: `translate(${-dir * 45}%,-30%) rotate(${-dir * 26}deg)`, offset: .45, easing: 'ease-in' }, { transform: `translate(${dir * 30}%,0) rotate(${dir * 24}deg)`, offset: .68 }, { transform: 'none' }], { duration: 420 * k }));
    await nap(270); if (!alive(g)) return; land(kind === 'slide' ? 'push' : 'whirl'); quake();
    sv.animate(kind === 'slide' ? [{ transform: 'none' }, { transform: `translate(${dir * 60}%,-40%) rotate(${dir * 70}deg)`, offset: .4 }, { transform: `translate(${dir * 14}%,0) rotate(${-dir * 16}deg)`, offset: .75 }, { transform: 'none' }] : [{ transform: 'none' }, { transform: `translateY(-190%) scale(1.9) rotate(${dir * 540}deg)`, offset: .5 }, { transform: `rotate(${dir * 1080}deg) scale(1.2,.75)`, offset: .92 }, { transform: `rotate(${dir * 1080}deg)` }], { duration: 480 * k });
    await nap(470);
  }
  if (!alive(g)) return;
  if (zoom) { zoom.reverse(); await sleep(230); zoom.cancel(); zoom = null; bd.style.transformOrigin = ''; bw.classList.toggle('z', !!g.zoom); }
  await rewind(g, e, bd, pace, el, sv, T, y);
  if (!alive(g)) return;
  g.disp[e.s][e.i] = -1; place(false, g); el.getAnimations().forEach(a => a.cancel()); el.offsetWidth; el.style.transition = '';
  if (zoom) { zoom.reverse(); await sleep(240); zoom.cancel(); bd.style.transformOrigin = ''; bw.classList.toggle('z', !!g.zoom); }
  await sleep(60);
}
/* the whole table feels a capture: every other token is thrown up, the nearest ones first and highest, and cracks of light run over the board */
function uproar(g, cx, cy, k, not, bd) {
  const full = pref.fx === 'full', u = g.u;
  for (const s in g.toks) g.toks[s].forEach((el, i) => {
    const p = g.disp[s] && g.disp[s][i]; if (p == null || not.includes(el)) return; const c = turnCell(cellOf(+s, i, p), g.rot), dx = (c[0] + .5) * u - cx, dy = (c[1] + .5) * u - cy, d = Math.hypot(dx, dy) / u, h = Math.max(10, 95 - d * 7), z = dx > 0 ? 1 : -1, v = $('svg', el); if (!v) return;
    v.animate([{ transform: 'none', easing: 'cubic-bezier(.2,.7,.4,1)' }, { transform: `translate(${z * h * .16}%,${-h}%) rotate(${z * h * .34}deg)`, offset: .38, easing: 'cubic-bezier(.6,0,.9,.5)' }, { transform: `translateY(4%) scale(1.12,.86) rotate(${-z * 4}deg)`, offset: .68 }, { transform: `translateY(${-h * .2}%)`, offset: .83 }, { transform: 'none' }], { duration: (430 + h * 2) * k, delay: d * 24 * k });
  });
  for (let n = 0; n < (full ? 2 : 1); n++) puff(bd, cx, cy, 'ring shk', [{ transform: 'translate(-50%,-50%) scale(.2)', opacity: .9 }, { transform: 'translate(-50%,-50%) scale(3.2)', opacity: 0 }], { duration: 620 * k, delay: n * 110 * k });
  if (full) { const lines = [...Array(9)].map((_, n) => { const a = n * .698 + Math.random() * .3; let x = 0, y = 0, d = 'M0 0'; for (let q = 1; q < 5; q++) { const b = a + (Math.random() - .5) * .9; x += Math.cos(b) * (6 + q * 2); y += Math.sin(b) * (6 + q * 2); d += `L${x.toFixed(1)} ${y.toFixed(1)}`; } return `<path d="${d}"/>`; }).join('');
    const c = puff(bd, cx, cy, 'crk', [{ transform: 'translate(-50%,-50%) scale(.2)', opacity: 1 }, { transform: 'translate(-50%,-50%) scale(1)', opacity: 1, offset: .25 }, { transform: 'translate(-50%,-50%) scale(1.04)', opacity: 0 }], { duration: 760 * k }); c.innerHTML = `<svg viewBox="-50 -50 100 100">${lines}</svg>`; }
}
/* a captured token slides all the way back over the squares it had walked, turning in the air, and leaves its colour behind */
async function rewind(g, e, bd, pace, el, sv, T, y) {
  const u = g.u, from = e.from === 60 ? 50 : Math.min(50, e.from), at = p => turnCell(cellOf(e.s, e.i, p), g.rot), step = from > 26 ? 2 : 1, cells = [at(e.from)]; for (let p = from - step; p > 0; p -= step) cells.push(at(p)); if (from > 0) cells.push(at(0)); cells.push(y);
  const D = Math.min(1250, 380 + from * 24) * pace, N = cells.length - 1, turns = Math.max(1, Math.round(from / 12)), full = pref.fx === 'full'; snd('push', 1.15, .7);
  // slow off the mark, fast through the middle, soft at the end
  const ease = x => x < .5 ? 2 * x * x : 1 - Math.pow(-2 * x + 2, 2) / 2, when = n => { let a = 0, b = 1; for (let z = 0; z < 18; z++) { const m = (a + b) / 2; ease(m) < n / N ? a = m : b = m; } return a; };
  el.animate(cells.map((c, n) => ({ transform: n === N ? T(c, 1.12) : T(c, n ? 1.18 : 1), offset: n === N ? 1 : n ? when(n) : 0 })), { duration: D, fill: 'forwards', easing: 'linear' });
  sv.animate([{ transform: 'perspective(420px) rotateY(0) translateY(0)' }, { transform: `perspective(420px) rotateY(${-turns * 180}deg) translateY(-34%) scale(1.15,.92)`, offset: .5 }, { transform: `perspective(420px) rotateY(${-turns * 340}deg) translateY(-22%) scale(1.05)`, offset: .9 }, { transform: `perspective(420px) rotateY(${-turns * 360}deg)` }], { duration: D });
  if (full) cells.slice(0, -1).forEach((c, n) => puff(bd, (c[0] + .5) * u, (c[1] + .5) * u, 'trl rw', [{ transform: 'translate(-50%,-50%) scale(1.25)', opacity: .85 }, { transform: 'translate(-50%,-50%) scale(.2) rotate(180deg)', opacity: 0 }], { duration: 640 * pace, delay: when(n) * D }).style.setProperty('--c', COL[e.s]));
  await sleep(D); if (alive(g)) burst(bd, (y[0] + .5) * u, (y[1] + .5) * u, u * .7, [COL[e.s], '#fff'], 7);
}
function homeFx(g, s, i, bw) {
  const bd = $('.bdy', bw) || $('#board', bw), c = turnCell(cellOf(s, i, 56), g.rot), x = (c[0] + .5) * g.u, y = (c[1] + .5) * g.u, el = g.toks[s][i], full = pref.fx === 'full', D = 1050;
  // it rises out of the middle in a turning light, takes a crown, bows, and settles
  if (full) { const sun = puff(bd, 7.5 * g.u, 7.5 * g.u, 'sun', [{ transform: 'translate(-50%,-50%) scale(.1) rotate(0)', opacity: 0 }, { transform: 'translate(-50%,-50%) scale(1) rotate(70deg)', opacity: .95, offset: .3 }, { transform: 'translate(-50%,-50%) scale(1.05) rotate(160deg)', opacity: .9, offset: .75 }, { transform: 'translate(-50%,-50%) scale(1.5) rotate(230deg)', opacity: 0 }], { duration: D * 1.15 }); sun.style.setProperty('--c', COL[s]); }
  el.style.zIndex = 76; $('svg', el).animate([{ transform: 'perspective(500px) none' }, { transform: 'perspective(500px) translateY(-120%) scale(3) rotateY(200deg)', offset: .32 }, { transform: 'perspective(500px) translateY(-125%) scale(3.1) rotateY(520deg)', offset: .62 }, { transform: 'perspective(500px) translateY(-110%) scale(3,2.6) rotateY(720deg)', offset: .74 }, { transform: 'perspective(500px) translateY(6%) scale(1.25,.7) rotateY(720deg)', offset: .92 }, { transform: 'perspective(500px) rotateY(720deg)' }], { duration: D, easing: 'ease-in-out' });
  if (full) { const cr = puff(bd, x, y - g.u * 2.9, 'crn', [{ transform: 'translate(-50%,-260%) rotate(-40deg) scale(.5)', opacity: 0 }, { transform: 'translate(-50%,-260%) rotate(-40deg) scale(.5)', opacity: 0, offset: .4 }, { transform: 'translate(-50%,-50%) rotate(6deg) scale(1.15)', opacity: 1, offset: .58 }, { transform: 'translate(-50%,-50%) scale(1)', opacity: 1, offset: .78 }, { transform: 'translate(-50%,40%) scale(.4)', opacity: 0 }], { duration: D }); cr.innerHTML = '<svg viewBox="0 0 48 36"><path d="M4 32L1 8l12 10L24 2l11 16L47 8l-3 24z" fill="#ffc93c" stroke="#a86a00" stroke-width="2" stroke-linejoin="round"/><circle cx="24" cy="24" r="3.500" fill="#e2342d"/><circle cx="12" cy="25" r="2.600" fill="#2572cf"/><circle cx="36" cy="25" r="2.600" fill="#1c9b55"/></svg>'; }
  burst(bd, x, y, g.u * 1.5, ['#ffd34d', '#fff', LT[s], COL[s]], full ? 20 : 12, true); setTimeout(() => { if (alive(g)) burst(bd, 7.5 * g.u, 7.5 * g.u, g.u * 2, [COL[s], '#fff', '#ffd34d'], full ? 18 : 8, true); }, D * .9);
}
function trail(g, bd, s, p) { const c = turnCell(cellOf(s, 0, p), g.rot); if (p < 0) return; puff(bd, (c[0] + .5) * g.u, (c[1] + .5) * g.u, 'trl', [{ transform: 'translate(-50%,-50%) scale(1)', opacity: .7 }, { transform: 'translate(-50%,-50%) scale(.55)', opacity: 0 }], { duration: 650, easing: 'linear' }).style.setProperty('--c', COL[s]); }

async function pump() {          // plays queued events one after another
  const g = G; if (g.busy) return; g.busy = true;
  while (g.q.length && G === g) {
    const { ev, st } = g.q.shift(), fast = g.q.length > 2 || document.hidden;
    for (const e of ev) { if (G !== g) return; await play(e, fast); }
    if (G !== g) return;
    if (st) { g.disp = JSON.parse(JSON.stringify(st.tokens)); g.shown = JSON.parse(JSON.stringify(st)); music(); }
  }
  if (G !== g) return;
  g.busy = false; g.wait = false; refresh(); placeDice();
  if (g.eng.over) { dropGame(g.id); result(); return; }
  drive();
}
/* the moments worth seeing again: every capture and every token that comes home, with the board as it was before that move */
function remember(g, e) {
  if (e.k === 'roll') g.rl = e.w ? [e.v, e.w] : [e.v];
  if (e.k === 'move') g.pre = { d: JSON.parse(JSON.stringify(g.disp)), m: [e.s, e.i, e.j == null ? -1 : e.j, e.from], p: e.path.slice(), r: g.rl || [], n: 0 };
  if (!g.pre || !['kill', 'home'].includes(e.k) || e.k === 'kill' && e.by == null) return;
  g.log = Array.isArray(g.log) ? g.log : []; const v = g.pre, last = g.log[g.log.length - 1];
  if (last && last.id === g.seq && last.k === e.k && last.m[0] === v.m[0]) last.x.push([e.s, e.i, num0(e.from)]);
  else g.log.push({ id: g.seq, k: e.k, by: e.k === 'kill' ? e.by : e.s, x: [[e.s, e.i, num0(e.from)]], d: v.d, m: v.m, p: v.p, r: v.r, at: Math.round(timeOf(g.eng).p) });
  if (g.log.length > 60) { const i = g.log.findIndex(z => z.k === 'home'); g.log.splice(i < 0 ? 0 : i, 1); }
}
/* how good a moment was: a far-travelled token captured, two at once, the last token home */
const worth = z => z.k === 'kill' ? 20 + z.x.reduce((a, q) => a + q[2], 0) + (z.x.length - 1) * 30 : 6 + z.d[z.by].filter(p => p === 56).length * 14;
const okLog = l => Array.isArray(l) ? l.filter(z => z && z.d && Array.isArray(z.m) && Array.isArray(z.p) && Array.isArray(z.x) && Array.isArray(z.r)) : [];
async function play(e, fast) {
  try { remember(G, e); } catch (x) {}
  const g = G, bot = g.eng.seats[g.shown.turn].type === 'bot', fx = fast ? 'off' : FX(), pace = (fx === 'fast' ? .62 : 1) * (bot ? { slow: 1.4, fast: .55 }[pref.speed] || 1 : 1), w = ms => sleep(fast ? ms / 6 : ms * pace);
  const bw = $('.bw'), bd = $('#board');
  switch (e.k) {
    case 'roll':
      g.shown.dice = (g.shown.dice || []).concat(e.w ? [e.v, e.w] : e.v); (g.lastd = g.lastd || {})[e.s] = '' + e.v + (e.w || ''); refresh(); placeDice(fx !== 'off'); snd('roll');
      if (fx !== 'off') { await throwDice(e, pace); if (G !== g) return; } else { $$('#dice .cube').forEach(c => { c.style.transition = ''; }); setDice(e.v); if (e.w) setDice(e.w, false, 1); await w(620); if (G !== g) return; numUp(e, pace); await w(120); }
      if (e.v === 6 || e.w === 6) { snd('six'); buzz(25); } await w(fx === 'off' ? 170 : 40); break;
    case 'bank': flash(t('banked'), 800); snd('bank'); await w(420); break;
    case 'skip': flash(t('skipped'), 1000); snd('skip'); await w(700); break;
    case 'revenge': flash(t('revenge'), 1100); snd('revenge'); await w(800); break;
    case 'time': flash(t('timeup'), 1300); snd('timeup'); await w(1200); break;
    case 'jump':
      flash(t('jumped'), 700); snd('jump'); g.moving = [e.s, e.i, -1]; g.disp[e.s][e.i] = e.to; { const el = g.toks[e.s][e.i]; el.style.transition = 'transform .4s cubic-bezier(.3,1.5,.5,1)'; el.classList.add('fly'); place(); await w(430); el.style.transition = ''; el.classList.remove('fly'); }
      g.moving = null; if (G === g) place(); break;
    case 'shield': flash(t('shielded'), 700); snd('shield'); if (g.shown.shield) g.shown.shield[e.s][e.i] = 1; place(); await w(350); break;
    case 'lucky': flash(t('lucky'), 800); snd('lucky'); await w(500); break;
    case 'void': flash(t('six3'), 1100); snd('void'); await w(1000); break;
    case 'nomove': if (g.shown.tokens[e.s].some(p => p !== -1 && p !== 56)) { flash(t('nomove'), 600); snd('nomove'); } await w(450); break;
    case 'move':
      for (const el of g.toks[e.s]) el.classList.remove('can');
      $$('#board>.tgt:not(.hit)').forEach(x => x.remove()); closePick(); g.moving = [e.s, e.i, e.j == null ? -1 : e.j];
      if (g.shown.shield) g.moving.slice(1).forEach(i => { if (i >= 0) g.shown.shield[e.s][i] = 0; });
      bw.classList.remove('pickm'); $$('.tok.can').forEach(x => x.classList.remove('can')); { const sm = $(`.pl[data-s="${e.s}"] small`); if (sm) sm.textContent = '\u00a0'; }
      let hop = 0, was = e.from; $('.mid').style.setProperty('--hp', Math.round(140 * pace) + 'ms'); focus();
      for (const p of e.path) {
        if (fx === 'full') trail(g, bd, e.s, was); was = p;
        g.moving.slice(1).forEach(i => { if (i < 0) return; g.disp[e.s][i] = p; const el = g.toks[e.s][i]; el.classList.remove('hop'); el.offsetWidth; el.classList.add('hop'); });
        place(); e.from === -1 ? snd('out' + e.s) : fast || snd('hop' + e.s, 1 + (e.back ? -.05 : .045) * hop++); if (g.zoom) focus(); await w(155); if (G !== g) return;
      }
      g.toks[e.s].forEach(el => el.classList.remove('hop')); g.moving = null; place();
      $$('#board>.tgt,#board>.lst').forEach(x => x.remove());     // the last move stays marked until the next one
      if (pref.glow) [e.from, e.path[e.path.length - 1]].forEach((p, z) => { if (p < 0 || p === 56) return; const c = turnCell(cellOf(e.s, e.i, p), g.rot), m = document.createElement('i'); m.className = 'lst' + (z ? ' to' : ''); m.style.cssText = `left:${c[0] * g.u}px;top:${c[1] * g.u}px;--c:${COL[e.s]}`; bd.append(m); });
      { const z = e.path[e.path.length - 1]; if (e.from !== -1 && L.abs(e.s, z) >= 0 && L.safe(g.eng, L.abs(e.s, z))) snd('safe'); }
      await w(90); break;
    case 'kill':
      if (g.shown.kills) g.shown.kills[e.by]++;
      if (fx !== 'off') { if (g.shown.shield) g.shown.shield[e.s][e.i] = 0; await killFx(g, e, pace, bw); break; }
      snd('kill'); buzz([40, 40, 80]); flash(t('captured'), 800);
      if (g.shown.shield) g.shown.shield[e.s][e.i] = 0;
      g.disp[e.s][e.i] = -1; g.toks[e.s][e.i].style.transition = 'transform .45s ease-in'; place(); await w(520); if (G === g) g.toks[e.s][e.i].style.transition = ''; break;
    case 'back':
      snd('kill'); buzz([40, 40, 80]);
      if (g.shown.shield) g.shown.shield[e.s][e.i] = 0;
      g.disp[e.s][e.i] = -1; g.toks[e.s][e.i].style.transition = 'transform .45s ease-in'; place(); await w(520); if (G === g) g.toks[e.s][e.i].style.transition = ''; break;
    case 'home': if (fx !== 'off') homeFx(g, e.s, e.i, bw); snd('home'); buzz(50); { const n = g.disp[e.s].filter(x => x === 56).length; flash(t('homeok') + ' ' + n + '/' + (g.eng.rules.quick ? 1 : 4), 1000); } await w(fx === 'off' ? 600 : 1050); break;
    case 'rank': g.shown.ranks.push(e.s); if (!g.eng.over) snd('rank'); if (e.r === 1) confetti(); cupOn(e.s, g.shown.ranks.length - 1); refresh(); await w(fx === 'off' ? 400 : 1000); break;
    case 'turn': g.shown.turn = g.eng.seats.findIndex(p => p.seat === e.s); g.shown.dice = []; g.shown.tries = 0; placeDice(); refresh(); await w(260); break;
    case 'again': g.shown.dice = []; if (e.t) { flash(t('try' + (e.t + 1)), 700); await w(300); } await w(60); break;
  }
}

/* authority: local game or room host */
function apply(ev) {
  if (!ev) return;
  G.seq++; G.last = Date.now();
  tally(G.eng, ev);
  { const x = timeOf(G.eng); if (ev.some(e => e.k === 'roll')) x.r++; if (G.eng.over && !x.e) x.e = nowMs(); }
  G.q.push({ ev, st: JSON.parse(JSON.stringify(G.eng)) });
  if (G.kind === 'host') ROOM.net.send({ t: 's', seq: G.seq, st: G.eng, ev });
  save(); clearTimeout(G.tm); pump();
}
const doRoll = () => apply(L.roll(G.eng, cast()));
const doMove = i => apply(L.move(G.eng, i));
function act(a, i) {
  if (G.kind === 'client') {
    const seq = G.seq, g = G, m = { t: 'act', a, i, seq }; G.wait = true; refresh(); ROOM.net.send(m);
    let n = 0; const again = setInterval(() => { if (G !== g || g.seq !== seq) return clearInterval(again); if (++n > 4) { clearInterval(again); g.wait = false; refresh(); } else ROOM.net.send(m); }, 1800);
  } else a === 'roll' ? doRoll() : doMove(i);
}
const ready = () => G && !G.pz && !G.busy && !G.q.length && !G.wait && !G.eng.over && mine(L.cur(G.eng));
/* held in the hand the dice rattle; they fly when the finger is lifted */
function shakeDice() {
  const d = $('#dice'); let iv = 0; const stop = () => { clearInterval(iv); d.classList.remove('shk'); };
  d.addEventListener('pointerdown', () => { if (!ready() || G.eng.phase !== 'roll') return; stop(); d.classList.add('shk'); let n = 0; iv = setInterval(() => { if (!d.isConnected) return stop(); if (n++ % 2 === 0) snd('press', 1.3, .5); buzz(9); }, 130); });
  ['pointerup', 'pointercancel', 'pointerleave'].forEach(x => d.addEventListener(x, stop));
}
function tapDice() { audio(); if (ready() && G.eng.phase === 'roll') { buzz(15); act('roll'); } }
/* press and hold any token: its shining path. With a number on the dice it is the exact move, otherwise the next six squares */
function peek(d, s, i) {
  let tm = 0, seen = false; const clear = () => { clearTimeout(tm); if (seen) { $$('#board>.glw').forEach(x => x.remove()); $('.bw') && $('.bw').classList.remove('peek'); d.classList.remove('hot'); } };
  d.addEventListener('pointerdown', () => { clear(); seen = false; tm = setTimeout(() => {
    if (!G || G.busy || G.q.length || G.eng.over) return; const st = G.eng, T = st.tokens[s], p = T[i]; if (p === 56) return;
    seen = true; buzz(12); snd('pick', 1, .6); $('.bw').classList.add('peek'); d.classList.add('hot');
    const l = st.phase === 'move' && s === L.actor(st) ? L.actions(st).filter(a => a.i === i || a.j === i) : []; let msg = '';
    if (l.length) { const w = l.map(a => glow($('#board'), G, st, s, a)); msg = w.includes('kill') ? 'pkKill' : w.includes('home') ? 'pkHome' : w.includes('jump') ? 'pkJump' : w.includes('safe') ? 'pkSafe' : 'pkGo'; }
    else { let far = null; for (let n = 1; n <= 6; n++) { const a = L.path(st, s, i, n); if (a && (!far || a.length > far.length)) far = a; } if (far) { glow($('#board'), G, st, s, { i, j: -1, path: far }, true); msg = p === -1 ? 'pkOut' : 'pkAll'; } else msg = 'pkNo'; }
    toast(t(msg));
  }, 260); });
  ['pointerup', 'pointercancel', 'pointerleave'].forEach(n => d.addEventListener(n, clear));
  d.addEventListener('click', e => { if (seen) { seen = false; e.stopImmediatePropagation(); } }, true);
}
function tapToken(s, i) {
  audio(); if (!ready() || s !== L.actor(G.eng)) return;
  const T = G.eng.tokens[s], l = L.actions(G.eng).filter(a => a.i === i || a.m === 'p' && T[a.i] === T[i]);
  if (l.length === 1) act('move', send(l[0])); else if (l.length) askPick(s, i, l);
}
const send = a => G.oldHost ? a.i : a.key;     // a host with the first version of the game only knows token numbers
function botAct() {
  const g = G, seq = g.seq, p = g.eng.seats[g.eng.turn], lv = p.type === 'bot' ? p.level || g.level || 'hard' : 'hard';
  if (g.eng.phase === 'roll') return doRoll();
  if (lv !== 'master' || !window.Brain) return doMove(L.choose(g.eng, lv));
  if (g.brain === seq) return; g.brain = seq;            // already thinking about this move
  Brain.think(g.eng, i => { const go = () => { if (G !== g || g.seq !== seq || g.eng.over) return; if (held(g)) return void setTimeout(go, 250); g.brain = -1; const q = g.eng.seats[g.eng.turn]; if (q.type === 'bot' || g.kind === 'host') doMove(i); }; go(); });
}
/* nothing goes on while the game is paused, or, in a game on this phone, while something is open over it */
const held = g => !!g.pz || (g.kind === 'comp' || g.kind === 'pass') && (away || document.hidden || !sheetEl.hidden);
function drive() {               // decides who acts next once the board is still
  const g = G; clearTimeout(g.tm);
  const s = L.cur(g.eng), p = g.eng.seats.find(x => x.seat === s);
  const single = () => { const T = g.eng.tokens[L.actor(g.eng)], m = L.actions(g.eng), q = a => T[a.i] + a.m + a.d; return m.length && m.every(x => q(x) === q(m[0])) ? send(m[0]) : null; };
  if (g.eng.rules.mins && g.eng.left <= 0 && g.kind !== 'client') return apply(L.timeUp(g.eng));
  const later = (ms, f) => {               // waits, and does not count the time the game is held
    let left = ms, last = Date.now();
    const tick = () => { if (G !== g || g.busy) return; const n = Date.now(); if (!held(g)) left -= Math.min(1000, n - last); last = n; if (left <= 5 && !held(g)) return f(); g.tm = setTimeout(tick, Math.max(30, Math.min(left, 250))); };
    g.tm = setTimeout(tick, Math.min(ms, 250));
  };
  if (mine(s) && g.eng.phase === 'move' && single() != null) { g.wait = false; const m = single(); return later(260, () => { if (g.eng.phase === 'move') act('move', m); }); }
  if (g.kind === 'client') return;
  if (p.type === 'bot') return later((g.eng.phase === 'roll' ? 420 : 380) * ({ slow: 2.2, fast: .4 }[pref.speed] || 1), botAct);
  const slow = () => apply(L.pass(g.eng));
  if (g.eng.rules.turn15 && !g.off.includes(s)) return later(15300, slow);
  if (g.kind === 'host') return later(g.off.includes(s) ? 1200 : 20500, botAct);
}
function endGame() { if (RP) { RP.done = null; replayStop(); } if (G) { clearTimeout(G.tm); clearInterval(G.ti); clearInterval(G.ck); clearInterval(G.ek); clearInterval(G.pi); } G = null; }
function quitGame() { morph([[$('#board'), '.stage', 'm-stage']], () => { const online = ROOM, tell = G && !G.eng.over ? 'pause' : true; endGame(); closeSheet(); if (online) leaveRoom(tell); home(); }, 'close'); }
/* ---------- pause ----------
   Each player may pause as often as the rules say. In a room the host keeps the pause, and it ends by itself. */
const pauseId = () => local() ? 'L' : G.me, pausesLeft = id => { const m = G.eng.rules.pz; return m === 9 ? 0 : m ? Math.max(0, m - ((G.eng.pzu || {})[id] || 0)) : 99; };
const canResume = () => G.pz && (local() || G.kind === 'host' || G.pz.by === G.me);
function pauseBtn() {
  if (!G || G.eng.over) return; if (G.pz) return pauseSheet();
  if (G.eng.rules.pz === 9) return toast(t('pzoff')); if (!pausesLeft(pauseId())) return toast(t('pznone'));
  if (G.kind === 'client') return ROOM.net.send({ t: 'pz', on: 1 });
  startPause(local() ? -1 : G.me);
}
function startPause(by) {
  const id = by < 0 ? 'L' : by; if (G.pz || G.eng.over || !pausesLeft(id)) return;
  G.eng.pzu = G.eng.pzu || {}; G.eng.pzu[id] = (G.eng.pzu[id] || 0) + 1;
  G.pz = { by, left: local() ? 0 : (G.eng.rules.pzt || 2) * 60000 }; paused(); save();
  if (G.kind === 'host') sendPause();
}
const sendPause = () => ROOM.net.send({ t: 'pz', pz: G.pz || 0, pzu: G.eng.pzu || {} });
function paused() {                        // on every phone: the screen, and the time that is left
  const g = G; snd('pause'); clearInterval(g.pi); refresh(); pauseSheet();
  if (g.pz.left) { let last = Date.now(); g.pi = setInterval(() => {
    if (G !== g || !g.pz) return clearInterval(g.pi);
    const n = Date.now(); g.pz.left = Math.max(0, g.pz.left - (n - last)); last = n; const e = $('#pc'); if (e) e.textContent = pauseTime();
    if (!g.pz.left && g.kind === 'host') endPause();
  }, 500); }
}
const pauseTime = () => { const s = Math.ceil(G.pz.left / 1000); return t('pzin').replace('{t}', Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0')); };
function pauseSheet() {
  const who = G.pz.by >= 0 && G.eng.seats.find(p => p.seat === G.pz.by), left = local() ? pausesLeft('L') : pausesLeft(G.me);
  sheet(`<div class="pz"><i>${ICON.pause}</i><h2>${t('pausedT')}</h2>${who ? `<p>${t('pausedBy').replace('{n}', () => esc(who.name))}</p>` : ''}${G.pz.left ? `<p id="pc">${pauseTime()}</p>` : ''}<div style="height:8px"></div>${timeHTML(timeOf(G.eng))}${left < 99 && !G.pz.auto ? `<p>${t('pzleft').replace('{n}', left)}</p>` : ''}</div>
  ${canResume() ? `<button class="btn" id="pr">${ICON.play}${t('resume')}</button>` : `<p class="note">${t('pzwho').replace('{n}', () => esc(who ? who.name : ''))}</p>`}
  <div class="two"><button class="btn plain" id="pg">${t('gamerules')}</button><button class="btn plain" id="ps">${t('settings')}</button></div><button class="btn plain" id="pl">${t('leaveBtn')}</button>`, true);
  on('#pr', unpause); on('#pg', rulesSheet); on('#ps', gameSettings); on('#pl', leaveSheet);
}
function unpause() { if (!canResume()) return; G.kind === 'client' ? ROOM.net.send({ t: 'pz', on: 0 }) : endPause(); }
function endPause() {
  const g = G; if (!g || !g.pz) return; g.pz = null; clearInterval(g.pi); closeSheet(); snd('resume'); refresh();
  if (g.kind === 'host') sendPause(); if (!g.busy && g.kind !== 'client') drive(); else if (!g.busy) { g.wait = false; refresh(); drive(); }
}
/* what a phone in the room hears from the host about the pause */
function hearPause(pz, pzu) {
  if (!G || G.eng.over) return; if (pzu && typeof pzu === 'object') G.eng.pzu = pzu;
  if (pz && Number.isInteger(pz.by) && +pz.left > 0) { const had = G.pz; G.pz = { by: pz.by, left: Math.min(36e5, +pz.left) }; if (!had) paused(); }
  else if (G.pz) endPause();
}

const askLeave = () => openSheet($('[data-back]'), leaveSheet, '[data-back]');
function leaveSheet() {
  const k = G.kind;
  sheet(`<h2>${t('leave')}</h2><p>${t(k === 'host' ? 'leaveHost' : k === 'client' ? 'leaveRoom' : 'leaveLocal')}</p><button class="btn" id="st">${t('stay')}</button><button class="btn plain" id="lv">${t('leaveBtn')}</button>`);
  on('#st', shutSheet); on('#lv', () => { save(); quitGame(); });
}
function result() {
  finish();
  const r = G.eng.ranks, w = G.eng.seats.find(p => p.seat === r[0]), solo = local() ? soleHuman(G.eng.seats) : G.me, tm = G.eng.rules.team, me = solo != null && (w.seat === solo || tm && r[1] === solo), nm = x => esc(G.eng.seats.find(p => p.seat === x).name);
  if (solo == null || me) { snd('win'); confetti(); } else snd('lose');
  const open = () => { if (G && G.eng.over && screen === 'game' && sheetEl.hidden) morph([[$(`.pl[data-s="${r[0]}"]`), '.rk.w', 'm-stage']], resultSheet); }, g0 = G, log = okLog(G.log), best = log.slice().sort((a, b) => worth(b) - worth(a)).slice(0, 4).sort((a, b) => a.at - b.at);
  if (pref.rep && best.length && FX() !== 'off' && !g0.seen) { g0.seen = true; setTimeout(() => { if (G === g0) replay(best, open); }, 1500); } else open();
  function resultSheet() {
  const S0 = s => (G.eng.stat || {})[s] || {}, seatOf = s => G.eng.seats.find(p => p.seat === s), big = tm ? r.slice(0, 2) : r.slice(0, 3), order = tm ? big : big.length > 2 ? [big[1], big[0], big[2]] : [big[1], big[0]];
  sheet(`<h2>${me ? t('youwin') : tm ? t('winteam').replace('{a}', () => nm(r[0])).replace('{b}', () => nm(r[1])) : t('wins').replace('{n}', () => esc(w.name))}</h2>${greeting('wingreet')}
  <div class="pod">${order.map(s => { const n = tm ? 1 : r.indexOf(s) + 1; return `<div class="p${n}" style="--c:${COL[s]}">${n === 1 ? CUP : ''}<div class="pa">${pic(seatOf(s))}</div><div class="pb"><b>${n}</b></div></div>`; }).join('')}</div>
  ${timeHTML(G.eng.tm)}${best.length ? `<button class="btn red rpb" id="rp">${ICON.play}${t('bestm')}</button>` : ''}<h3>${t('summary')}</h3>${r.map((s, i) => { const q = o => [0, 1, 2, 3].map(x => [x, o(x)]).filter(x => x[1]).map(([x, n]) => `<i style="--c:${COL[x]}">${n}</i>`).join('') || '<i class="z">0</i>', E = G.eng; return `<div class="rk ${i && !(tm && i === 1) ? '' : 'w'} rkd"><div class="rkt"><em>${trophy(tm ? i < 2 ? 1 : 2 : i + 1)}</em><i class="dot" style="--c:${COL[s]}"></i><span>${nm(s)}</span>${E.rules.mins ? `<u>${L.score(E, s)} ${t('pts')}</u>` : ''}</div>
  <div class="rkg"><div>${ICON.hm}<b>${E.tokens[s].filter(x => x === 56).length}</b><small>${t('homes')}</small></div><div>${ICON.die}<b>${num0((E.rc || {})[s])}</b><small>${t('rolls')}</small></div><div><b class="six">6</b><b>${S0(s).x || 0}</b><small>${t('stx')}</small></div><div>${ICON.watch}<b>${mmss(num0((E.tt || {})[s]))}</b><small>${t('ownt')}</small></div></div>
  <div class="rkk"><span>${t('stk')}</span>${q(x => kmOf(E, s, x))}<span>${t('stl')}</span>${q(x => kmOf(E, x, s))}<q>${t('stf')} <b>${S0(s).f || 0}</b></q></div></div>`; }).join('')}
  ${log.some(z => z.k === 'kill') ? `<h3>${t('whocap')}</h3>${log.map((z, n) => z.k !== 'kill' ? '' : `<button class="row krw" data-kr="${n}"><span class="kr" style="--n:${n % 5}"><i class="ka">${pawn(z.by)}</i><i class="kb">${pawn(z.x[0][0])}</i></span><span>${t('capd').replace('{a}', () => nm(z.by)).replace('{b}', () => nm(z.x[0][0]))}<small>${mmss(z.at)} · ${t('backn').replace('{n}', z.x.reduce((a, q) => a + q[2], 0))}</small></span><i class="kp">${ICON.play}</i></button>`).join('')}` : ''}
  ${G.kind === 'client' ? `<p>${t('waithost2')}</p>` : `<button class="btn" id="ag">${t('again2')}</button>`}<button class="btn plain" id="hm">${t('home')}</button>`, true);
  on('#hm', quitGame); on('#rp', () => replay(best)); on('[data-kr]', b => replay([log[+b.dataset.kr]]), sheetEl);
  on('#ag', () => {
    if (shut()) return;
    const g = G;
    if (g.kind === 'host') { closeSheet(); endGame(); ROOM.slots.forEach(s => { if (s.gone) s.type = 'open', s.pid = null, s.gone = false; }); lobby(); sendLobby(); return; }
    const eng = L.create(g.eng.seats, g.eng.rules); eng.turn = eng.seats.findIndex(p => p.seat === r[0]); morph([[$('.rk.w'), '#board', 'm-stage']], () => openGame({ kind: g.kind, eng, level: g.level, me: g.me }));
  });
  }
}
const CUP = '<svg class="cup" viewBox="0 0 48 48" aria-hidden="true"><path d="M12 9H4c0 9 4 14 11 15M36 9h8c0 9-4 14-11 15" fill="none" stroke="#c98a10" stroke-width="3.500"/><path d="M11 5h26c0 15-4 24-13 24S11 20 11 5z" fill="#ffc93c"/><path d="M15 5h6c-1 12 0 18 3 24C16 28 14 18 15 5z" fill="#fff0b8" opacity=".8"/><path d="M21 28h6v7h-6z" fill="#e0a21a"/><path d="M14 36h20v6H14z" fill="#8a4b00"/></svg>';
/* ---------- the big moments once more ----------
   A camera goes slowly round the table; every moment starts from the board as it was, with the dice that were thrown. */
let RP = null;
function replayStop() { if (!RP) return; const q = RP; RP = null; q.run++; if (DM === q.d) DM = null; q.el.remove(); if (AU.duck) AU.duck(1); q.done && q.done(); }
function replay(list, done) {
  if (RP) replayStop(); if (!list.length) return done && done(); const eng = G.eng, rot = G.rot, el = document.createElement('div'); el.id = 'rep'; const q = RP = { el, done, run: 0, at: 0, d: null }, who = s => (eng.seats.find(p => p.seat === s) || {}).name || '';
  el.innerHTML = `<div class="rph"><b>${t('bestm')}</b><button class="btn plain" id="rx">${t(done ? 'skipall' : 'close')}</button></div><div class="rps">${list.map(() => '<i><u></u></i>').join('')}</div><div class="rpv"><div class="cam"><div class="bw"><div class="bdy"></div></div></div></div><div class="rpc"><div class="ld"></div><p></p></div><div class="rpk"><button class="ic" id="ra">${ICON.again}</button><button class="btn" id="rn">${t('rnext')}${ICON.next}</button></div>`;
  document.body.append(el); const bw = $('.bw', el), bd = $('.bdy', el), cap = $('.rpc p', el), dice = $('.rpc .ld', el), live = n => RP === q && q.run === n && el.isConnected;
  if (FX() !== 'off') $('.cam', el).animate([{ transform: 'perspective(900px) rotateX(34deg) rotateZ(-13deg) scale(.9)' }, { transform: 'perspective(900px) rotateX(27deg) rotateZ(11deg) scale(.94)' }], { duration: 9000, iterations: Infinity, direction: 'alternate', easing: 'ease-in-out' });
  async function one(i) {
    const n = ++q.run, z = list[q.at = i], d = q.d = DM = { rot, eng, shown: { shield: null, tokens: z.d }, disp: JSON.parse(JSON.stringify(z.d)), moving: null, toks: {}, zoom: true }; $$('.rps u', el).forEach((u, k) => { u.style.transition = 'none'; u.style.width = k < i ? '100%' : '0'; });
    bd.innerHTML = boardSVG(rot, eng.rules, pref.bt); d.u = bd.clientWidth / 15; el.style.setProperty('--u', d.u + 'px'); eng.seats.forEach(x => { d.toks[x.seat] = [0, 1, 2, 3].map(() => { const e = document.createElement('div'); e.className = 'tok'; e.innerHTML = '<i class="gs"></i>' + pawn(x.seat); bd.append(e); return e; }); }); place(true, d);
    const [s, a, b, from] = z.m, victim = z.x[0], more = z.k === 'kill' ? z.x.reduce((k, x) => k + x[2], 0) : 0, u = $$('.rps u', el)[i], T = 1500 + z.p.length * 165 + (z.k === 'kill' ? 2300 * z.x.length : 1700) + 900; u.offsetWidth; u.style.transition = `width ${T}ms linear`; u.style.width = '100%';
    cap.textContent = t('rolled').replace('{a}', () => who(s)).replace('{n}', z.r.join(' + ')); el.style.setProperty('--w', COL[s]); dice.innerHTML = z.r.map(cubeHTML).join(''); dice.classList.toggle('d2', z.r.length > 1); $$('.cube', dice).forEach((c, k) => { turnCube(c, z.r[k] % 6 + 1, 0, 0, true); c.offsetWidth; turnCube(c, z.r[k], 720, 360); }); snd('roll', 1, .7);
    await sleep(1300); if (!live(n)) return; const run = [a, b].filter(x => x >= 0); let was = from;
    for (const p of z.p) { d.moving = [s, a, b]; trail(d, bd, s, was); was = p; run.forEach(k => { d.disp[s][k] = p; const e = d.toks[s][k]; e.classList.remove('hop'); e.offsetWidth; e.classList.add('hop'); }); place(false, d); snd('hop' + s, 1, .6); await sleep(165); if (!live(n)) return; }
    d.moving = null; place(false, d); cap.textContent = z.k === 'kill' ? t('capd').replace('{a}', () => who(z.by)).replace('{b}', () => who(victim[0])) + '. ' + t('backn').replace('{n}', more) : t('homed').replace('{a}', () => who(z.by)).replace('{n}', z.d[z.by].filter(x => x === 56).length + z.x.length);
    if (z.k === 'kill') for (const x of z.x) { await killFx(d, { k: 'kill', s: x[0], i: x[1], from: x[2], by: z.by }, 1.15, bw); if (!live(n)) return; } else { z.x.forEach(x => homeFx(d, x[0], x[1], bw)); snd('home', 1, .8); await sleep(1500); }
    await sleep(900); if (!live(n)) return; i < list.length - 1 ? one(i + 1) : list.length > 1 || done ? replayStop() : (cap.classList.add('end'));
  }
  on('#rx', replayStop, el); on('#rn', () => q.at < list.length - 1 ? one(q.at + 1) : replayStop(), el); on('#ra', () => one(q.at), el); one(0);
}
function confetti() { for (let i = 0; i < 46; i++) { const c = document.createElement('i'); c.className = 'cf'; c.style.cssText = `left:${Math.random() * 100}vw;background:${COL[i % 4]};--x:${Math.random() * 120 - 60}px;animation-duration:${1.8 + Math.random() * 1.6}s;animation-delay:${Math.random() * .5}s`; document.body.append(c); setTimeout(() => c.remove(), 4200); } }

/* ---------- closed letters ----------
   Every phone makes a key pair when the app starts. What is typed, spoken or sent to one player is locked for exactly that
   phone (ECDH P-256, AES-GCM); the host passes it on and the public servers carry it, but neither can open it. */
const SEC = { me: null, pub: '', all: {} };
(function () { try { crypto.subtle.generateKey({ name: 'ECDH', namedCurve: 'P-256' }, false, ['deriveKey']).then(k => crypto.subtle.exportKey('raw', k.publicKey).then(b => { SEC.me = k; SEC.pub = b64(new Uint8Array(b)); if (ROOM) ROOM.role === 'host' ? shareKeys() : hello(); })).catch(() => {}); } catch (e) {} })();
function b64(u) { let x = ''; for (let i = 0; i < u.length; i += 8192) x += String.fromCharCode.apply(null, u.subarray(i, i + 8192)); return btoa(x); }
const unb64 = x => Uint8Array.from(atob(x), c => c.charCodeAt(0));
const okPk = k => typeof k === 'string' && /^[A-Za-z0-9+/]{87}=$/.test(k);
function keyWith(who) {
  const pk = ROOM && (ROOM.pk || {})[who]; if (!pk || !SEC.me) return Promise.reject(0);
  const id = who + pk; return SEC.all[id] || (SEC.all[id] = crypto.subtle.importKey('raw', unb64(pk), { name: 'ECDH', namedCurve: 'P-256' }, false, []).then(k => crypto.subtle.deriveKey({ name: 'ECDH', public: k }, SEC.me.privateKey, { name: 'AES-GCM', length: 256 }, false, ['encrypt', 'decrypt'])));
}
function shareKeys() { if (ROOM && ROOM.role === 'host') { ROOM.pk = ROOM.pk || {}; if (SEC.pub) ROOM.pk[pid] = SEC.pub; ROOM.net.send({ t: 'pk', m: ROOM.pk }); } }
const PIECE = 5200;
/* o: an object, bytes: sound that goes with it. Long letters travel in pieces */
async function sealTo(who, o, bytes) {
  const R = ROOM, key = await keyWith(who), iv = crypto.getRandomValues(new Uint8Array(12)), head = new TextEncoder().encode(JSON.stringify(o)), n = bytes ? bytes.length : 0, u = new Uint8Array(2 + head.length + n);
  u[0] = head.length >> 8; u[1] = head.length & 255; u.set(head, 2); if (n) u.set(bytes, 2 + head.length);
  const c = b64(new Uint8Array(await crypto.subtle.encrypt({ name: 'AES-GCM', iv }, key, u))), id = Math.random().toString(36).slice(2, 9), parts = Math.ceil(c.length / PIECE), v = b64(iv);
  for (let i = 0; i < parts; i++) { if (ROOM !== R) return; R.net.send(Object.assign({ t: 'prv', to: who, v: id, i, n: parts, iv: v, c: c.slice(i * PIECE, (i + 1) * PIECE) }, R.role === 'host' ? { who: pid } : {})); if (parts > 1) await sleep(45); }
}
/* a piece for me; from: who really sent it */
function opened(from, m) {
  if (!ROOM || typeof from !== 'string' || typeof m.v !== 'string' || typeof m.c !== 'string' || typeof m.iv !== 'string' || !(m.n >= 1 && m.n <= 16) || !(m.i >= 0 && m.i < m.n)) return;
  const B = ROOM.box = ROOM.box || {}, id = from + m.v, q = B[id] = B[id] || { p: [], got: 0, at: Date.now() }; for (const k in B) if (Date.now() - B[k].at > 20000) delete B[k];
  if (Object.keys(B).length > 24) return void delete B[id]; if (q.p[m.i] === undefined) { q.p[m.i] = m.c; q.got++; } if (q.got < m.n) return; delete B[id]; const R = ROOM;
  keyWith(from).then(k => crypto.subtle.decrypt({ name: 'AES-GCM', iv: unb64(m.iv) }, k, unb64(q.p.join('')))).then(b => {
    if (ROOM !== R || isBlk(from)) return; const u = new Uint8Array(b), h = u[0] << 8 | u[1], o = JSON.parse(new TextDecoder().decode(u.subarray(2, 2 + h))); if (o && typeof o === 'object') letter(from, o, u.slice(2 + h));
  }).catch(() => {});
}
/* a letter that could be opened: words, an emoji, a reaction, a request to speak, or a voice */
function letter(from, o, bytes) {
  const pv = !!o.pv;
  if (o.k === 'say') return void heardSay(from, o.x || {}, o.id, pv);
  if (o.k === 'emo') return emoji(from, o.e, pv ? pid : null);
  if (o.k === 'rct') return react(from, o.id, o.e);
  if (o.k === 'ask') return askedToSpeak(from);
  if (o.k === 'vo' && bytes.length > 100 && bytes.length < 60000) return heardVoice(from, o, bytes);
}
const folk = () => (G ? G.eng.seats : ROOM && ROOM.slots || []).filter(x => x.type === 'human' && x.pid && x.pid !== pid), canSeal = who => !!(SEC.me && ROOM && (ROOM.pk || {})[who]);
/* ---------- rooms ---------- */
let ROOM = null;   // {role, code, net, slots:[{type:'open'|'human'|'bot', pid, name, last}], conn}
function roomHome() {
  show('room', `<div class="scr">${band('room', t('room'))}<div class="lbl">${t('name')}</div><div class="row seat me">${avBtn(Avatar.pic(pref.av), 'id="av"')}<span><input id="nm" maxlength="14" value="${esc(pref.name)}" placeholder="${t('name')}" aria-label="${t('name')}"></span></div>
  <div class="lbl">${t('create')}</div><button class="btn blue" id="mk">${ICON.room}${t('create')}</button>
  <div class="lbl" style="margin-top:34px">${t('join')}</div><input class="fld code" id="cd" inputmode="numeric" maxlength="6" placeholder="000000" aria-label="${t('code')}"><div style="height:14px"></div><button class="btn green" id="jn">${t('joinBtn')}</button></div>`, () => shrink('room'));
  const nm = $('#nm'), ok = () => { pref.name = clean(nm.value); savePref(); if (!pref.name) { toast(t('noname')); nm.focus(); } return pref.name; };
  on('#av', () => { pref.name = clean(nm.value); avatarSheet(() => pref.av, v => { pref.av = v; }, roomHome); });
  $('#cd').addEventListener('input', e => { e.target.value = e.target.value.replace(/\D/g, ''); });
  on('#mk', b => { if (!ok()) return; const a = new Uint32Array(1); crypto.getRandomValues(a); morph([[b, '.codebox', 'm-shape'], [$('.band'), '.band', 'm-band']], () => { hostRoom({ code: String(100000 + a[0] % 900000) }); lobby(); }); });
  on('#jn', () => { if (!ok()) return; const c = $('#cd').value; /^\d{6}$/.test(c) ? morph([[$('.band'), '.band', 'm-band']], () => joinRoom(c)) : toast(t('badcode')); });
}
function leaveRoom(tell) {
  if (!ROOM) return;
  if (tell) ROOM.net.send({ t: ROOM.role === 'host' ? (tell === 'pause' ? 'pause' : 'closed') : 'bye' });
  talkOff(true); VQ.length = Math.min(VQ.length, 1); clearInterval(ROOM.iv); ROOM.net.close(); ROOM = null;
}
function connChanged(n) {
  if (!ROOM) return; ROOM.conn = n;
  if (n) { ROOM.ever = true; if (ROOM.role === 'client') hello(); else if (G) beat(); else sendLobby(); }
  if (screen === 'lobby') lobby(); else if (!n && ROOM.ever && G) toast(t('reconn'));
}
function shareCode() {
  snd('share');
  const s = t('shareText') + ROOM.code;
  if (window.JK) JK.share(s); else if (navigator.share) navigator.share({ text: s }).catch(() => {}); else if (navigator.clipboard) navigator.clipboard.writeText(ROOM.code).then(() => toast(t('copied')));
}
function lobby() {
  if (shut()) return;
  const h = ROOM.role === 'host', y = screen === 'lobby' && $('.scr') ? $('.scr').scrollTop : 0;
  if (!h && !ROOM.slots) { show('lobby', `<div class="scr">${band('room', t('roomcode') + ' ' + ROOM.code)}<p class="note" style="margin:auto">${t('connecting')}...</p></div>`, () => shrink('room', () => { leaveRoom(true); home(); })); return; }
  const live = ROOM.slots.filter(s => s.type !== 'open').length, rl = h ? rulesNow() : ROOM.rules;
  show('lobby', `<div class="scr">${band('room', t('room'))}<div class="codebox">${t('roomcode')}<b>${esc(ROOM.code)}</b></div><div class="two"><button class="btn blue" id="sh">${ICON.share}${t('share')}</button>${chatOn() ? `<button class="btn plain cb" id="gc" aria-label="${t('chat')}">${ICON.chat}<em hidden></em></button>` : ''}</div>
  ${ROOM.conn ? '' : `<p class="note">${t(ROOM.slow ? 'noNet' : 'connecting')}</p>`}
  <div class="lbl">${t('players')} ${live}/4</div>${ROOM.slots.map((s, i) => `<div class="row seat" data-key="l${i}">${s.type === 'open' ? `<i class="dot" style="--c:${COL[i]};opacity:.4"></i>` : `<i class="avb" style="--c:${COL[i]}">${s.type === 'bot' ? Avatar.bot(s.lv || 'hard') : Avatar.pic(s.av || AVD[i])}</i>`}<span>${s.type === 'open' ? `<em>${t('waiting')}</em>` : s.type === 'bot' ? h ? lvSeg(i, s.lv || 'hard') : t('comp') + ', ' + t(s.lv || 'hard') : esc(s.name)}</span>${h && i && s.type !== 'human' ? tySeg(i, s.type, [['open', 'man', 'waiting'], ['bot', 'bot', 'comp']]) : ''}${s.type === 'human' && s.pid !== pid ? `<button class="bk" data-bk="${i}" aria-label="${t('block')}">${ICON.block}</button>` : ''}</div>`).join('')}
  ${h ? `<div class="lbl" data-key="cl">${t('rchat')}</div><div class="seg" data-sg="rch" data-key="rch">${chatSeg('rch', pref.rchat)}</div>` + modeHTML() + `<div class="push"><button class="btn" id="go">${t('start')}</button></div>`
      : `${roomChat() === 1 ? '' : `<p class="note">${t(roomChat() ? 'chatready' : 'chatoff')}</p>`}<div class="lbl">${t('mode')}: ${t(custom(rl) ? 'custom' : 'orig')}</div>${activeRules(rl).map(([a, b, k]) => `<div class="rr"><div class="row"><span>${a}<small>${b}</small></span></div>${watchBtn(k)}</div>`).join('')}<p class="note push">${t('waithost')}</p>`}</div>`,
  () => shrink('room', () => { leaveRoom(true); home(); }));
  $('.scr').scrollTop = y;
  on('#sh', shareCode); on('#gc', b => openSheet(b, chatSheet)); unread();
  on('[data-bk]', b => { const x = ROOM.slots[+b.dataset.bk]; if (isBlk(x.pid)) setBlk(x.pid, x.name, false); else askBlk(x.pid, x.name); }, app);
  if (!h) return on('[data-dm]', b => demoSheet(b.dataset.dm), app);
  on('[data-rch]', b => { pref.rchat = +b.dataset.rch; savePref(); flow(lobby); sendLobby(); }, app);
  const re = () => { flow(lobby); sendLobby(); };
  bindMode(re);
  on('[data-ty]', b => { const s = ROOM.slots[+b.dataset.i]; if (s.type === 'human') return; s.type = b.dataset.ty; s.lv = s.lv || 'master'; re(); }, app);
  on('[data-sl-lv]', b => { ROOM.slots[+b.dataset.i].lv = b.dataset.slLv; re(); }, app);
  on('#go', () => {
    const act = ROOM.slots.map((s, i) => ({ s, i })).filter(x => x.s.type !== 'open');
    if (act.length < 2) return toast(t('need2'));
    if (rulesNow().team && act.length !== 4) return toast(t('need4'));
    // two players always sit opposite each other
    let order = act.map(x => x.i);
    if (order.length === 2 && order[1] - order[0] !== 2) { const o = act[1].s, d = (order[0] + 2) % 4; ROOM.slots[order[1]] = ROOM.slots[d]; ROOM.slots[d] = o; }
    let c = 0;
    const seats = ROOM.slots.map((s, i) => ({ s, i })).filter(x => x.s.type !== 'open').map(({ s, i }) => ({ seat: i, type: s.type, level: s.lv || 'hard', pid: s.pid || '', av: s.av || '', name: s.type === 'bot' ? t('comp') + ' ' + (++c) : s.name }));
    const eng = L.create(seats, rulesNow()); eng.turn = Math.floor(Math.random() * seats.length);
    morph([[$('#go'), '#board', 'm-stage']], () => startHostGame(eng, 0));
  });
}
function hostRoom(r) {
  leaveRoom();
  const now = Date.now();
  ROOM = { role: 'host', code: r.code, conn: 0, slots: r.slots || [{ type: 'human', pid, name: pref.name, av: pref.av }, { type: 'open' }, { type: 'open' }, { type: 'open' }] };
  ROOM.slots.forEach(s => { s.last = now; });
  ROOM.net = new Net(r.code, 'host', pid, hostMsg, connChanged);
  ROOM.iv = setInterval(hostTick, 2500);
  const R = ROOM; setTimeout(() => { if (ROOM === R && !R.conn) { R.slow = true; if (screen === 'lobby') lobby(); } }, 9000);
}
function sendLobby() { if (ROOM && !G) ROOM.net.send({ t: 'lobby', ch: pref.rchat, rules: rulesNow(), slots: ROOM.slots.map(s => ({ type: s.type, lv: s.lv, pid: s.pid, name: s.name, av: s.av || '' })) }); }
function beat() { if (G && G.kind === 'host' && !(ROOM.pn = (ROOM.pn || 0) + 1 & 3)) shareKeys(); if (G && G.kind === 'host') ROOM.net.send({ t: 'hb', seq: G.seq, st: G.eng, off: G.off, pz: G.pz || 0, ch: pref.rchat }); }
function hostTick() {
  const now = Date.now();
  if (!G) {
    let ch = false;
    ROOM.slots.forEach((s, i) => { if (i && s.type === 'human' && s.pid !== pid && now - s.last > 15000) { ROOM.slots[i] = { type: 'open' }; ch = true; snd('leave'); } });
    if (ch && screen === 'lobby') lobby(); if (!(ROOM.pn = (ROOM.pn || 0) + 1 & 3)) shareKeys(); return sendLobby();
  }
  if (ROOM.conn) {   // while our own line is down, nobody else is counted as offline
    const off = G.eng.seats.filter(p => p.type === 'human' && p.pid !== pid && (() => { const s = ROOM.slots.find(x => x.pid === p.pid); return !s || s.gone || now - s.last > 12000; })()).map(p => p.seat);
    if (off.join() !== G.off.join()) { snd(off.length > G.off.length ? 'leave' : 'join'); G.off = off; if (G.pz && off.includes(G.pz.by)) endPause(); refresh(); if (!G.busy && !G.eng.over) drive(); }
  } else ROOM.slots.forEach(s => { s.last = now; });
  beat();
}
function hostMsg(m) {
  if (!ROOM || typeof m.f !== 'string' || m.f === pid) return;
  let s = ROOM.slots.find(x => x.type === 'human' && x.pid === m.f);
  if (s) { s.last = Date.now(); if (m.t !== 'bye') s.gone = false; }
  if (m.t === 'prv' && s && typeof m.to === 'string') { if (m.to === pid) return opened(m.f, m); if (ROOM.slots.some(x => x.pid === m.to)) ROOM.net.send({ t: 'prv', to: m.to, who: m.f, v: m.v, i: m.i, n: m.n, iv: m.iv, c: m.c }); return; }
  if (m.t === 'join') {
    if (s && okPk(m.pk)) { ROOM.pk = ROOM.pk || {}; ROOM.pk[m.f] = m.pk; shareKeys(); }
    if (G) return s ? beat() : ROOM.net.send({ t: 'no', to: m.f, why: 'busy' });
    if (!s) {
      if (isBlk(m.f)) return ROOM.net.send({ t: 'no', to: m.f, why: 'blk' });
      // third player onwards fills any free seat; the second sits opposite the host
      const i = [2, 1, 3].find(k => ROOM.slots[k].type === 'open');
      if (!i) return ROOM.net.send({ t: 'no', to: m.f, why: 'full' });
      ROOM.slots[i] = { type: 'human', pid: m.f, name: clean(m.name) || t('player'), av: Avatar.ok(m.av), last: Date.now() }; snd('join');
    }
    if (okPk(m.pk)) { ROOM.pk = ROOM.pk || {}; ROOM.pk[m.f] = m.pk; }
    lobby(); sendLobby(); shareKeys();
  } else if (!s) return;
  else if (m.t === 'bye') { if (G) { s.gone = true; hostTick(); } else { ROOM.slots[ROOM.slots.indexOf(s)] = { type: 'open' }; snd('leave'); lobby(); sendLobby(); } }
  else if (m.t === 'emo') { emoji(m.f, m.e); ROOM.net.send({ t: 'emo', who: m.f, e: m.e }); }
  else if (m.t === 'rct') { react(m.f, m.k, m.e); ROOM.net.send({ t: 'rct', who: m.f, k: m.k, e: m.e }); }
  else if (m.t === 'say') { if (Date.now() - (s.sayAt || 0) < 700) return; s.sayAt = Date.now(); const x = heardSay(m.f, m, m.k); if (x) ROOM.net.send(Object.assign({ t: 'say', who: m.f, k: m.k }, x)); }
  else if (m.t === 'pz' && G && !G.eng.over) { const p = G.eng.seats.find(x => x.pid === m.f); if (!p) return; if (m.on) startPause(p.seat); else if (G.pz && G.pz.by === p.seat) endPause(); sendPause(); }
  else if (m.t === 'act' && G && G.pz) sendPause();
  else if (m.t === 'act' && G && !G.eng.over && m.seq === G.seq) {
    const p = G.eng.seats.find(x => x.seat === L.cur(G.eng)); if (!p || p.pid !== m.f) return;
    if (m.a === 'roll' && G.eng.phase === 'roll') doRoll();
    else if (m.a === 'move' && (L.actions(G.eng).some(a => a.key === m.i) || L.movable(G.eng).includes(m.i))) doMove(m.i);
  } else if (m.t === 'act' && G && m.seq !== G.seq) beat();
}
function startHostGame(eng, seq) {
  if (shut()) return;
  openGame({ kind: 'host', eng, seq: seq || 0, me: eng.seats.find(p => p.pid === pid).seat, level: 'hard' });
  if (!seq) { ROOM.net.send({ t: 'hb', seq: 0, st: eng, off: [], first: 1, ch: pref.rchat }); }
}

function joinRoom(code, again) {
  leaveRoom();
  ROOM = { role: 'client', code, conn: 0, heard: 0, slots: null };
  const R = ROOM;
  ROOM.net = new Net(code, 'client', pid, clientMsg, connChanged);
  lobby();
  ROOM.iv = setInterval(() => {
    if (!ROOM.conn) return;
    if (!ROOM.heard) return hello();
    const lost = Date.now() - ROOM.heard > 12000;
    ROOM.net.send({ t: 'ping' });
    if (lost) { hello(); if (Date.now() - (ROOM.said || 0) > 6000) { ROOM.said = Date.now(); toast(t('hostoff')); } }
  }, 3000);
  setTimeout(() => { if (ROOM === R && !R.heard) { const c = R.conn; leaveRoom(); home(); toast(t(!c ? 'noNet' : again ? 'hostclosed' : 'notFound')); } }, 14000);
}
const hello = () => ROOM && ROOM.net.send({ t: 'join', pk: SEC.pub, name: pref.name || t('player'), av: pref.av });
function okState(st) {
  try {
    return Array.isArray(st.seats) && st.seats.length >= 2 && st.seats.length <= 4 && st.seats.every(p => [0, 1, 2, 3].includes(p.seat) && typeof p.name === 'string' && st.tokens[p.seat].length === 4 && st.tokens[p.seat].every(x => Number.isInteger(x) && (x >= -1 && x <= 56 || x === 60)))
      && Number.isInteger(st.turn) && !!st.seats[st.turn] && st.die >= 0 && st.die <= 6 && Array.isArray(st.ranks) && ['roll', 'move', 'over'].includes(st.phase) && !!st.rules && (st.dice === undefined || Array.isArray(st.dice) && st.dice.length < 9 && st.dice.every(x => x >= 1 && x <= 6));
  } catch (e) { return false; }
}
function clientMsg(m) {
  if (!ROOM) return;
  if (m.t === 'no') { if (m.to === pid) { dropGame('c' + ROOM.code); endGame(); leaveRoom(); home(); toast(t(m.why === 'full' ? 'full' : m.why === 'blk' ? 'noentry' : 'busy')); } return; }
  ROOM.heard = Date.now();
  if ([0, 1, 2].includes(m.ch) && ROOM.chat !== m.ch) { ROOM.chat = m.ch; if (G) tools(); if (chatOpen) chatOn() ? stay(chatSheet) : closeSheet(); }
  if (m.t === 'closed' || m.t === 'pause') { if (m.t === 'closed') dropGame('c' + ROOM.code); else save(); endGame(); closeSheet(); leaveRoom(); home(); return toast(t(m.t === 'pause' ? 'paused' : 'closed')); }
  if (m.t === 'pk' && m.m && typeof m.m === 'object') { ROOM.pk = {}; Object.keys(m.m).slice(0, 8).forEach(k => { if (okPk(m.m[k])) ROOM.pk[k] = m.m[k]; }); if (SEC.pub && ROOM.pk[pid] !== SEC.pub) hello(); return; }
  if (m.t === 'prv') return m.to === pid && m.who !== pid ? opened(m.who, m) : null;
  if (m.t === 'rct') return m.who === pid ? null : react(m.who, m.k, m.e);
  if (m.t === 'emo') return m.who === pid ? null : emoji(m.who, m.e);
  if (m.t === 'say') return m.who === pid ? null : void heardSay(m.who, m, m.k);
  if (m.t === 'pz') return hearPause(m.pz, m.pzu);
  if (m.t === 'lobby' && Array.isArray(m.slots) && m.slots.length === 4) {
    if (G && !G.eng.over) return;               // stray copy during a game
    if (!m.slots.some(s => s.pid === pid)) return hello();
    const slots = m.slots.map(s => ({ type: s.type, lv: ['easy', 'master'].includes(s.lv) ? s.lv : 'hard', pid: s.pid, name: clean(s.name), av: Avatar.ok(s.av) })), key = JSON.stringify([slots, m.rules, m.ch]);
    if (G) { endGame(); closeSheet(); }
    if (key === ROOM.key && screen === 'lobby') return;
    { const n = a => (a || []).filter(x => x.type === 'human').length; if (ROOM.slots && n(slots) !== n(ROOM.slots) || !ROOM.slots) snd(n(slots) >= n(ROOM.slots) ? 'join' : 'leave'); }
    ROOM.key = key; ROOM.slots = slots; ROOM.rules = L.tidy(m.rules); return lobby();
  }
  if ((m.t === 's' || m.t === 'hb') && okState(m.st) && Number.isInteger(m.seq)) {
    const me = m.st.seats.find(p => p.pid === pid), oldHost = !m.st.dice; if (!me) return;
    L.fix(m.st); if (G) G.oldHost = oldHost;
    m.st.seats.forEach(p => { p.name = clean(p.name); p.av = Avatar.ok(p.av); });
    if (!G || G.kind !== 'client' || G.eng.over && !m.st.over) { if (shut()) return; ROOM.key = ''; openGame({ kind: 'client', eng: m.st, seq: m.seq, me: me.seat, off: m.off || [], oldHost }); hearPause(m.pz); return; }
    if (m.t === 's' && m.seq === G.seq + 1 && Array.isArray(m.ev)) { G.eng = m.st; G.seq = m.seq; G.q.push({ ev: m.ev, st: m.st }); save(); pump(); }
    else if (m.seq > G.seq) { G.eng = m.st; G.seq = m.seq; G.q.push({ ev: [], st: m.st }); save(); setDice(m.st.die || 6, true); if (m.st.rules.two) setDice(m.st.die2 || 6, true, 1); pump(); }
    if (m.t === 'hb' && G && m.seq === G.seq) { if (m.st.rules.mins) G.eng.left = m.st.left; if (m.st.tm && Number.isFinite(m.st.tm.p) && Math.abs(m.st.tm.p - timeOf(G.eng).p) > 2500) G.eng.tm = m.st.tm; }
    if (m.t === 'hb' && Array.isArray(m.off) && m.off.join() !== G.off.join()) { G.off = m.off.filter(x => x !== G.me); refresh(); }
    if (m.t === 'hb' && m.pz !== undefined) hearPause(m.pz, m.st.pzu);
  }
}
/* every emoji: the sign, its name in English, Gujarati and Hindi, its sound and how high that sound is */
const EM = [["😂","Laughing","હસવું","हंसी","v_ha",1],["😮","Surprised","નવાઈ","हैरान","v_wow",1],["😡","Angry","ગુસ્સો","गुस्सा","v_grr",1],["👏","Clapping","તાળીઓ","तालियां","e3",1],["😭","Crying","રડવું","रोना","v_waah",1],["❤️","Love","પ્રેમ","प्यार","e5",1],["🤣","Rolling with laughter","લોટપોટ","लोटपोट","v_ha",0.82],["😁","Big smile","મોટી સ્માઇલ","बड़ी मुस्कान","v_hehe",1],["😄","Happy","ખુશ","खुश","v_hehe",1.15],["😊","Smile","સ્માઇલ","मुस्कान","v_mm",1.1],["😉","Wink","આંખ મારી","आंख मारना","v_oi",1.2],["😜","Teasing","ચીડવવું","चिढ़ाना","v_neh",1.1],["😎","Cool","કૂલ","कूल","v_mm",0.82],["🤩","Star eyes","વાહ","वाह","v_wow",1.15],["🥳","Party","પાર્ટી","पार्टी","v_yay",1],["😇","Innocent","ભોળો","भोला","v_mm",1.3],["🤗","Hug","ભેટવું","गले लगना","v_aww",1.1],["😱","Scream","ચીસ","चीख","v_aah",1.1],["🤬","Very angry","બહુ ગુસ્સો","बहुत गुस्सा","v_grr",0.8],["😤","Huff","ધૂંઆપૂંઆ","तमतमाना","v_huff",1],["😢","Sad","ઉદાસ","उदास","v_aww",0.85],["😔","Let down","નિરાશ","निराश","v_sigh",1],["😴","Sleeping","ઊંઘ","नींद","v_snore",1],["🥱","Yawn","બગાસું","जम्हाई","v_yawn",1],["🤔","Thinking","વિચાર","सोच","v_mm",0.95],["🙄","Eye roll","આંખ ફેરવી","आंखें घुमाना","v_sigh",1.2],["😬","Oops","અરેરે","अरेरे","v_eek",0.9],["🤧","Sneeze","છીંક","छींक","v_achoo",1],["🤯","Mind blown","મગજ ફાટ્યું","दिमाग उड़ा","v_wow",0.85],["🥶","Freezing","ઠંડી","ठंड","v_brr",1],["😍","Love eyes","ગમી ગયું","पसंद आया","v_aww",1.2],["😘","Kiss","પપ્પી","चुम्मी","v_kiss",1],["💔","Broken heart","દિલ તૂટ્યું","दिल टूटा","v_aww",0.75],["🌹","Rose","ગુલાબ","गुलाब","v_mm",1.2],["🎁","Gift","ભેટ","तोहफ़ा","v_yay",1.2],["🎂","Cake","કેક","केक","v_yay",1.1],["☕","Tea","ચા","चाय","v_slurp",1],["👍","Good","સરસ","बढ़िया","v_yes",1],["👎","Bad","ખરાબ","बुरा","v_boo",1],["🙏","Namaste","નમસ્તે","नमस्ते","v_mm",0.9],["💪","Strong","તાકાત","ताकत","v_hey",0.85],["👊","Punch","મુક્કો","मुक्का","smash",1.2],["✌️","Victory","જીત","जीत","v_yes",1.2],["👋","Hello, bye","આવજો","नमस्ते, अलविदा","v_hey",1.15],["🤝","Deal","હાથ મિલાવો","हाथ मिलाओ","v_yes",0.85],["🤞","Fingers crossed","નસીબ સાથ દે","किस्मत साथ दे","v_mm",1.25],["🙌","Hurray","હુર્રે","हुर्रे","v_yay",0.9],["🤷","No idea","ખબર નહીં","पता नहीं","v_neh",0.85],["🎲","Roll it","પાસો ફેંક","पासा फेंको","roll",1],["🏆","Winner","વિજેતા","विजेता","v_yay",0.85],["👑","King","રાજા","राजा","rank",1],["🔥","On fire","આગ","आग","v_hey",1],["💣","Bomb","બોમ્બ","बम","kill",1],["💥","Boom","ધડાકો","धमाका","smash",1],["⚡","Fast","જલ્દી","जल्दी","whirl",1.2],["🐢","Too slow","બહુ ધીમું","बहुत धीमा","v_yawn",1.25],["🍀","Lucky","નસીબદાર","किस्मत वाला","lucky",1],["👀","Watching","જોઉં છું","देख रहा हूं","v_oi",0.95],["🏃","Run","ભાગો","भागो","v_eek",1.1],["🎯","Target","નિશાન","निशाना","v_yes",1.1],["😈","Naughty","શેતાની","शैतानी","v_evil",1],["👻","Ghost","ભૂત","भूत","v_boo",1.35],["💀","Dead","મરી ગયો","मर गया","v_sigh",0.8],["🤡","Joker","જોકર","जोकर","v_hehe",1.35],["🙈","Not looking","નથી જોતો","नहीं देख रहा","v_eek",1.2],["🐒","Monkey","વાંદરો","बंदर","v_monkey",1],["🐱","Cat","બિલાડી","बिल्ली","v_meow",1],["🐶","Dog","કૂતરો","कुत्ता","v_woof",1],["🦁","Lion","સિંહ","शेर","v_grr",0.65],["🐔","Hen","મરઘી","मुर्गी","v_cluck",1],["🎉","Celebrate","ઉજવણી","जश्न","v_yay",1.1],["💃","Dance","ડાન્સ","डांस","v_hey",1.3]];
const EMG = [["happy",[0,6,7,8,9,10,11,12,13,14,15,16]],["feel",[1,17,2,18,19,4,20,21,22,23,24,25,26,27,28,29]],["love",[5,30,31,32,33,34,35,36]],["hand",[3,37,38,39,40,41,42,43,44,45,46,47]],["game",[48,49,50,51,52,53,54,55,56,57,58,59]],["fun",[60,61,62,63,64,65,66,67,68,69,70,71]]];
const emName = e => EM[e][1 + NL()], recentE = () => (Array.isArray(pref.em) ? pref.em.filter(x => EM[x]) : []).concat([0, 3, 4, 1, 2]).filter((x, i, a) => a.indexOf(x) === i);
let lastEmo = 0;
/* to: one player, or nobody for the whole room */
function sendEmoji(e, to) {
  if (!ROOM || !EM[e] || Date.now() - lastEmo < 700) return; lastEmo = Date.now(); if (to && !canSeal(to)) return toast(t('nokey'));
  pref.em = [e].concat(recentE()).filter((x, i, a) => a.indexOf(x) === i).slice(0, 12); savePref(); emoji(pid, e, to);
  if (to) return void sealTo(to, { k: 'emo', e, pv: 1 }).catch(() => {}); ROOM.net.send(ROOM.role === 'host' ? { t: 'emo', who: pid, e } : { t: 'emo', e });
}
const cardOf = who => { const p = G && G.eng.seats.find(x => x.pid === who); return p && $(`.pl[data-s="${p.seat}"]`); };
/* an emoji comes up large on the sender's card; one meant for a single player flies over to him and lands with a bounce */
function emoji(who, e, to) {
  if (!Number.isInteger(e) || !EM[e] || isBlk(who) || (ROOM && (ROOM.muted || {})[who])) return; const [ch, , , , sd, rt] = EM[e]; snd(sd, rt);
  if (!G || screen !== 'game') { if (who !== pid) toast(sayer(who) + ': ' + ch + ' ' + emName(e)); return; }
  const el = cardOf(who), tg = to && cardOf(to); if (!el) return; const b = $('.mid').getBoundingClientRect(), mid = x => { const a = x.getBoundingClientRect(); return [a.left - b.left + a.width / 2, a.top - b.top + a.height / 2]; }, A = mid(el), Z = tg ? mid(tg) : A, d = document.createElement('div');
  d.className = 'emo3'; d.innerHTML = `<b>${ch}</b><small>${esc(emName(e))}${to ? ' · ' + esc(to === pid ? t('onlyyou') : sayer(to)) : ''}</small>`; $('.mid').append(d);
  const T = (p, z, q) => `translate(${p[0]}px,${p[1]}px) translate(-50%,-50%) perspective(500px) ${q || ''} scale(${z})`, up = [A[0], A[1] - 34];
  const fr = tg ? [{ transform: T(A, .2, 'rotateY(-90deg)'), opacity: 0 }, { transform: T(up, 1.5), opacity: 1, offset: .14 }, { transform: T([(A[0] + Z[0]) / 2, Math.min(A[1], Z[1]) - 50], 2.1, 'rotateY(360deg)'), offset: .36, easing: 'ease-in' }, { transform: T(Z, 1.1, 'rotateY(720deg)'), offset: .52 }, { transform: T(Z, 1.75, 'rotateY(720deg)'), offset: .6 }, { transform: T(Z, 1.4, 'rotateY(720deg)'), opacity: 1, offset: .86 }, { transform: T([Z[0], Z[1] - 30], .8, 'rotateY(720deg)'), opacity: 0 }]
    : [{ transform: T(A, .2, 'rotateY(-180deg)'), opacity: 0 }, { transform: T(up, 1.8, 'rotateY(20deg)'), opacity: 1, offset: .14 }, { transform: T(up, 1.35, 'rotateY(-16deg)'), offset: .26 }, { transform: T(up, 1.6, 'rotateY(14deg)'), offset: .42 }, { transform: T(up, 1.45, 'rotateY(-10deg)'), offset: .6 }, { transform: T(up, 1.5), opacity: 1, offset: .82 }, { transform: T([up[0], up[1] - 40], 1), opacity: 0 }];
  d.animate(fr, { duration: 2300, fill: 'forwards' }); setTimeout(() => d.remove(), 2350);
}
/* who hears it: everyone, or one player */
const toChips = () => { const l = folk(); if (ROOM.to && !l.some(x => x.pid === ROOM.to)) ROOM.to = null; return l.length < 2 && !ROOM.to && !l.length ? '' : `<div class="toc"><span>${t('sendto')}</span><button data-to="" class="${ROOM.to ? '' : 'on'}">${t('everyone')}</button>${l.map(x => `<button data-to="${esc(x.pid)}" class="${ROOM.to === x.pid ? 'on' : ''}">${ICON.lock}${esc(x.name)}</button>`).join('')}</div>`; };
const bindTo = re => on('[data-to]', b => { ROOM.to = b.dataset.to || null; re(); }, sheetEl);
let emTab = 0;
function emojiSheet() {
  if (!ROOM) return; const g = EMG[emTab] || EMG[0];
  sheet(`<h2>${t('emoT')}</h2>${toChips()}<div class="avg">${EMG.map((x, i) => `<button data-eg="${i}" class="${i === emTab ? 'on' : ''}">${EM[x[1][0]][0]} ${t('eg_' + x[0])}</button>`).join('')}</div><div class="emg">${g[1].map(e => `<button data-e2="${e}"><b>${EM[e][0]}</b><small>${esc(emName(e))}</small></button>`).join('')}</div><button class="btn plain" id="x">${t('close')}</button>`);
  const re = () => stay(emojiSheet); on('[data-eg]', b => { emTab = +b.dataset.eg; re(); }, sheetEl); bindTo(re); on('#x', shutSheet);
  on('[data-e2]', b => { const e = +b.dataset.e2, to = ROOM.to; closeSheet(); if (G) tools(); sendEmoji(e, to); if (G) tools(); }, sheetEl);
}
/* ---------- voice ----------
   Hold the microphone, speak, let go. The recording goes only to the players it is meant for, locked for each of them. Nobody can
   switch on another player's microphone: a player can only be asked to speak. */
const VO = { rec: null, st: null, t0: 0, iv: 0, src: null }, VMAX = 10000;
const canTalk = () => !!(ROOM && window.MediaRecorder && navigator.mediaDevices && navigator.mediaDevices.getUserMedia && typeOn());
async function talkOn(btn) {
  if (VO.rec || VO.busy) return; const l = ROOM.to ? [ROOM.to] : folk().map(x => x.pid); if (!l.length) return toast(t('noone')); if (!l.some(canSeal)) return toast(t('nokey'));
  VO.busy = true; VO.want = true; let st; try { st = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: true, noiseSuppression: true, autoGainControl: true, channelCount: 1 } }); } catch (e) { VO.busy = false; return toast(t('nomic')); }
  VO.busy = false; if (!VO.want || !ROOM) { st.getTracks().forEach(x => x.stop()); return toast(t('holdmic')); }
  const R = ROOM, type = ['audio/webm;codecs=opus', 'audio/webm', 'audio/mp4'].find(x => MediaRecorder.isTypeSupported(x)), parts = [], rec = VO.rec = new MediaRecorder(st, Object.assign({ audioBitsPerSecond: 16000 }, type ? { mimeType: type } : {})); VO.st = st; VO.t0 = Date.now(); VO.no = false;
  rec.ondataavailable = e => { if (e.data.size) parts.push(e.data); };
  rec.onstop = async () => {
    const ms = Date.now() - VO.t0, no = VO.no; clearInterval(VO.iv); st.getTracks().forEach(x => x.stop()); VO.rec = VO.st = null; const h = $('#vrec'); if (h) h.remove(); $$('.mic').forEach(x => x.classList.remove('rec')); AU.fx && AU.fx.gain.setTargetAtTime(1, AU.c.currentTime, .1); if (AU.duck) AU.duck(1);
    if (no || ROOM !== R) return; if (ms < 600) return toast(t('holdmic')); const u = new Uint8Array(await new Blob(parts).arrayBuffer()), id = pid + Date.now().toString(36), to = l.length === 1 && R.to ? l[0] : null; if (u.length > 58000) return;
    showVoice(pid, id, u, ms, to, true); l.filter(canSeal).forEach(w => sealTo(w, Object.assign({ k: 'vo', id, ms }, to ? { pv: 1 } : {}), u).catch(() => {}));
  };
  rec.start(); buzz(20); $$('.mic').forEach(x => x.classList.add('rec')); if (AU.fx) AU.fx.gain.setTargetAtTime(.1, AU.c.currentTime, .05); if (AU.duck) AU.duck(.12);
  const h = document.createElement('div'); h.id = 'vrec'; h.innerHTML = `<i></i><b>0:00</b><span>${esc(ROOM.to ? sayer(ROOM.to) : t('everyone'))}</span><small>${t('letgo')}</small><u></u>`; document.body.append(h);
  VO.iv = setInterval(() => { const d = Date.now() - VO.t0; $('b', h).textContent = mmss(d); $('u', h).style.width = d / VMAX * 100 + '%'; if (d >= VMAX || !ROOM || document.hidden) talkOff(!ROOM || document.hidden); }, 100);
}
function talkOff(no) { VO.want = false; if (VO.rec && VO.rec.state !== 'inactive') { VO.no = !!no; VO.rec.stop(); } }
function bindMic(b) { if (!b) return; b.addEventListener('pointerdown', e => { e.preventDefault(); audio(); try { b.setPointerCapture(e.pointerId); } catch (x) {} talkOn(b); }); ['pointerup', 'pointercancel'].forEach(n => b.addEventListener(n, () => talkOff(n === 'pointercancel'))); }
function heardVoice(who, o, u) { if (!pref.voice || roomChat() !== 1 || !chatOn() || (ROOM.muted || {})[who] || typeof o.id !== 'string') return; showVoice(who, o.id, u, Math.max(300, Math.min(VMAX + 500, num0(o.ms))), o.pv ? pid : null, false); }
function showVoice(who, id, u, ms, to, quiet) {
  addSay(who, { v: 1, ms }, id.slice(0, 40), to, u); if (!quiet) playVoice(who, u);
}
const VQ = [];
function playVoice(who, u) { VQ.push([who, u]); if (VQ.length === 1) nextVoice(); }
function nextVoice() {
  if (!VQ.length) return; const [who, u] = VQ[0], done = () => { VQ.shift(); $$('.pl.spk').forEach(x => x.classList.remove('spk')); if (AU.duck) AU.duck(1); nextVoice(); }; if (!AU.c || !AU.on || pref.mute) return done();
  AU.c.decodeAudioData(u.slice().buffer, d => { const n = AU.c.createBufferSource(), g = AU.c.createGain(); n.buffer = d; g.gain.value = 1.5; n.connect(g).connect(AU.out); if (AU.duck) AU.duck(.15); const c = cardOf(who); if (c) c.classList.add('spk'); n.onended = done; n.start(); }, done);
}
let askAt = 0;
function askToSpeak(who) { if (Date.now() - askAt < 5000) return; if (!canSeal(who)) return toast(t('nokey')); askAt = Date.now(); sealTo(who, { k: 'ask', pv: 1 }).catch(() => {}); toast(t('asked').replace('{n}', () => sayer(who))); }
function askedToSpeak(who) { if (isBlk(who) || (ROOM.muted || {})[who] || !pref.voice) return; ROOM.to = who; snd('chat'); buzz([30, 60, 30]); toast(t('asksyou').replace('{n}', () => sayer(who))); if (G) tools(); $$('.mic').forEach(x => { x.classList.add('call'); setTimeout(() => x.classList.remove('call'), 6000); }); }
/* one player of the room: everything that can be sent to him alone */
function manSheet(who) {
  if (!ROOM) return; const n = sayer(who), mu = (ROOM.muted || {})[who], b = isBlk(who), p = G && G.eng.seats.find(x => x.pid === who);
  sheet(`<div class="avh"><div class="av3">${p ? pic(p) : ''}</div><h2>${esc(n)}</h2></div>${p ? `<p class="note l">${t('stk')}: ${G.eng.kills[p.seat] || 0} · ${t('rolls')}: ${num0((G.eng.rc || {})[p.seat])}</p>` : ''}
  ${who === pid || b ? '' : `<h3>${t('sendto')} ${esc(n)}</h3><div class="mqe">${recentE().slice(0, 5).map(e => `<button data-me="${e}">${EM[e][0]}</button>`).join('')}<button id="me9" aria-label="${t('emoT')}">＋</button></div><div class="two">${chatOn() ? `<button class="btn plain" id="mw">${ICON.lock}${t('pmsg')}</button>` : ''}${canTalk() ? `<button class="btn plain" id="mk2">${ICON.mic}${t('askspk')}</button>` : ''}</div>`}
  ${who === pid ? '' : `<button class="row ${mu ? '' : 'on'}" id="mm"><span>${t('hear')}<small>${t('hearS')}</small></span><i class="sw"></i></button><button class="row go" id="mb"><span>${t(b ? 'unblock' : 'block')}</span><i class="ch">›</i></button>`}<button class="btn" id="x">${t('close')}</button>`);
  on('#x', shutSheet); on('[data-me]', q => { closeSheet(); sendEmoji(+q.dataset.me, who); }, sheetEl); on('#me9', () => { ROOM.to = who; emojiSheet(); }); on('#mw', () => { ROOM.to = who; chatSheet(); }); on('#mk2', () => { closeSheet(); askToSpeak(who); });
  on('#mm', () => { ROOM.muted = ROOM.muted || {}; ROOM.muted[who] = !mu; stay(() => manSheet(who)); }); on('#mb', () => b ? (setBlk(who, n, false), stay(() => manSheet(who))) : askBlk(who, n));
}

/* ---------- chat in a room ----------
   A ready message travels as its number, so everyone reads it in their own language. */
let rxOpen = null, chatOpen = false, lastSay = 0;
const roomChat = () => ROOM ? ROOM.role === 'host' ? pref.rchat : ROOM.chat == null ? 1 : ROOM.chat : 0;      // the host decides for the room
const chatOn = () => !!pref.chat && !!roomChat(), typeOn = () => pref.chat === 1 && roomChat() === 1;
const sayText = x => x.v ? '🎤 ' + t('vmsg') + ' ' + mmss(x.ms) : x.q != null ? t('tpl')[x.q] : x.m;
const sayer = who => { const s = ROOM.slots && ROOM.slots.find(x => x.pid === who), p = G && G.eng.seats.find(x => x.pid === who); return who === pid ? t('you') : (p || s || {}).name || t('player'); };
function unread() { const e = $('#gc em'); if (!e || !ROOM) return; e.hidden = !ROOM.unread; e.textContent = ROOM.unread > 9 ? '9+' : ROOM.unread || ''; }
function heardSay(who, m, k, pv) {
  if (!ROOM || typeof who !== 'string') return null;
  const x = Number.isInteger(m.q) && m.q >= 0 && m.q < t('tpl').length ? { q: m.q } : { m: clean(m.m, 80) }; if (x.m === '') return null;
  if (!roomChat() || x.m && roomChat() !== 1) return null;
  if (chatOn() && !(x.m && !typeOn()) && !isBlk(who) && !(ROOM.muted || {})[who]) addSay(who, x, typeof k === 'string' ? k.slice(0, 40) : '', pv ? pid : null);
  return x;
}
/* k: the message's own number, so that a reaction finds it; to: the one player it is for */
function addSay(who, x, k, to, au) {
  ROOM.log = ROOM.log || []; if (k && ROOM.log.some(o => o.k === k)) return;
  ROOM.log = ROOM.log.concat({ who, x, k: k || '', to: to || null, name: sayer(who), rx: {}, au }).slice(-60);
  if (who !== pid && !x.v) snd('chat');
  if (chatOpen) chatList(); else if (who !== pid) { ROOM.unread = (ROOM.unread || 0) + 1; unread(); if (!G) toast(sayer(who) + ': ' + sayText(x)); }
  if (G) bubble(who, (to ? '🔒 ' : '') + sayText(x));
}
/* one reaction for each player on each message; the same one again takes it away */
function react(who, k, e) {
  if (!ROOM || typeof k !== 'string' || !EM[e] || isBlk(who)) return; const o = (ROOM.log || []).find(z => z.k === k); if (!o) return;
  if (o.rx[who] === e) delete o.rx[who]; else { o.rx[who] = e; if (who !== pid) { snd(EM[e][4], EM[e][5], .5); if (o.who === pid && !chatOpen) toast(sayer(who) + ' ' + EM[e][0] + ' ' + sayText(o.x)); } } if (chatOpen) chatList();
}
function sendReact(k, e) { const o = (ROOM.log || []).find(z => z.k === k); if (!o) return; react(pid, k, e); const one = o.to && (o.who === pid ? o.to : o.who); if (one) return void sealTo(one, { k: 'rct', id: k, e, pv: 1 }).catch(() => {}); ROOM.net.send(ROOM.role === 'host' ? { t: 'rct', who: pid, k, e } : { t: 'rct', k, e }); }
function say(x) {
  if (!ROOM || !chatOn() || x.m && !typeOn() || Date.now() - lastSay < 800) return false; lastSay = Date.now(); snd('press');
  const k = pid + Date.now().toString(36), to = ROOM.to && folk().some(p => p.pid === ROOM.to) ? ROOM.to : null, l = to ? [to] : x.m ? folk().map(p => p.pid) : [];
  if (to && !canSeal(to)) { toast(t('nokey')); return false; }
  if (l.length && l.every(canSeal)) l.forEach(w => sealTo(w, Object.assign({ k: 'say', id: k, x }, to ? { pv: 1 } : {})).catch(() => {}));       // typed words are always locked
  else ROOM.net.send(Object.assign(ROOM.role === 'host' ? { t: 'say', who: pid, k } : { t: 'say', k }, x));
  addSay(pid, x, k, to); return true;
}
function bubble(who, text) {
  const p = G.eng.seats.find(x => x.pid === who), el = p && $(`.pl[data-s="${p.seat}"]`); if (!el) return;
  $$('.bub').forEach(b => { if (b.dataset.s === String(p.seat)) b.remove(); });
  const a = el.getBoundingClientRect(), m = $('.mid').getBoundingClientRect(), up = a.top - m.top > m.height / 2, r = el.classList.contains('r'), d = document.createElement('div');
  d.className = 'bub' + (up ? ' up' : '') + (r ? ' r' : ''); d.dataset.s = p.seat; d.textContent = text; d.style.setProperty('--c', COL[p.seat]);
  d.style[r ? 'right' : 'left'] = (r ? m.right - a.right : a.left - m.left) + 6 + 'px'; d.style[up ? 'bottom' : 'top'] = (up ? m.bottom - a.top : a.bottom - m.top) + 8 + 'px';
  $('.mid').append(d); setTimeout(() => d.remove(), 3800);
}
function chatList() {
  const e = $('#cl'); if (!e) return; const L0 = ROOM.log || [], M0 = ROOM.muted || {};
  const rx = o => { const c = {}; Object.values(o.rx).forEach(z => { c[z] = (c[z] || 0) + 1; }); return Object.keys(c).map(z => `<i>${EM[z][0]}${c[z] > 1 ? c[z] : ''}</i>`).join(''); };
  e.innerHTML = L0.length ? L0.map((o, n) => `<div class="cm ${o.who === pid ? 'me' : ''} ${o.to ? 'pv' : ''} ${rxOpen === o.k && o.k ? 'op' : ''}" data-cm="${n}"><small>${esc(o.name)}${o.to ? ' ' + ICON.lock + esc(o.who === pid ? sayer(o.to) : t('onlyyou')) : ''}</small><span>${o.x.v ? `<button class="vp" data-vp="${n}">${ICON.play}${mmss(o.x.ms)}<s></s></button>` : esc(sayText(o.x))}</span>${rx(o) ? `<em>${rx(o)}</em>` : ''}${rxOpen === o.k && o.k ? `<div class="rxs">${[0, 5, 1, 3, 4, 2].map(z => `<button data-rx="${z}" class="${o.rx[pid] === z ? 'on' : ''}">${EM[z][0]}</button>`).join('')}</div>` : ''}</div>`).join('') : `<p class="note">${t('nochat')}</p>`; if (!rxOpen) e.scrollTop = e.scrollHeight; else { const q = $('.cm.op', e); if (q) q.scrollIntoView({ block: 'nearest' }); }
  on('[data-vp]', b => playVoice(L0[+b.dataset.vp].who, L0[+b.dataset.vp].au), e); on('[data-rx]', b => { const k = rxOpen; rxOpen = null; sendReact(k, +b.dataset.rx); }, e);
  $$('.cm', e).forEach(b => b.addEventListener('click', q => { if (q.target.closest('button')) return; const k = L0[+b.dataset.cm].k; rxOpen = rxOpen === k ? null : k; snd('tap'); chatList(); }));
  const o = (G ? G.eng.seats : ROOM.slots || []).filter(x => x.type === 'human' && x.pid && x.pid !== pid);
  $('#cw').innerHTML = o.map(x => { const b = isBlk(x.pid), m = M0[x.pid], id = esc(x.pid); return `<span class="cp ${b ? 'on' : ''}"><b>${esc(x.name)}</b>${b ? '' : `<button data-mu="${id}" aria-label="${t(m ? 'unmute' : 'mute')}">${m ? ICON.mute : ICON.snd}</button>`}<button data-bl="${id}">${ICON.block}${t(b ? 'unblock' : 'block')}</button></span>`; }).join('');
  on('[data-bl]', b => { const id = b.dataset.bl, n = sayer(id); if (isBlk(id)) { setBlk(id, n, false); chatList(); } else askBlk(id, n, () => { if (ROOM && chatOn()) chatSheet(); }); }, $('#cw'));
  on('[data-mu]', b => { ROOM.muted = ROOM.muted || {}; ROOM.muted[b.dataset.mu] = !ROOM.muted[b.dataset.mu]; chatList(); toast(t(ROOM.muted[b.dataset.mu] ? 'mute' : 'unmute') + ': ' + sayer(b.dataset.mu)); }, $('#cw'));
}
function chatSheet() {
  sheet(`<div class="ch0"><h2>${t('chat')}</h2><div id="cw"></div></div><div id="cl"></div>${toChips()}<div class="cr">${t('tpl').map((x, i) => `<button data-q="${i}">${x}</button>`).join('')}${(typeOn() ? pref.tpl : []).map((x, i) => `<span class="ow"><button data-q="o${i}">${esc(x)}</button><button class="xx" data-xo="${i}" aria-label="${t('del')}">${ICON.no}</button></span>`).join('')}</div>
  ${typeOn() ? `<form class="ci"><input id="ct" maxlength="80" placeholder="${t('write')}" aria-label="${t('write')}" autocomplete="off"><button type="button" id="co" class="ic" aria-label="${t('addown')}">${ICON.star}</button>${canTalk() ? `<button type="button" class="ic mic" aria-label="${t('holdmic')}">${ICON.mic}</button>` : ''}<button type="submit" id="cs" class="ic go" aria-label="${t('send')}">${ICON.send}</button></form><p class="note l">${t('chatwarn')}</p>` : `<p class="note l">${t('chatready')}</p>`}<button class="btn plain" id="x">${t('close')}</button>`);
  chatOpen = true; rxOpen = null; ROOM.unread = 0; unread(); chatList(); bindMic($('.mic', sheetEl)); bindTo(() => { const v = $('#ct') ? $('#ct').value : ''; stay(chatSheet); if ($('#ct')) $('#ct').value = v; });
  const inp = $('#ct'), re = () => { const v = inp.value; stay(chatSheet); $('#ct').value = v; };
  on('#x', () => { inp && inp.blur(); shutSheet(); });
  on('[data-q]', b => { const k = b.dataset.q; say(k[0] === 'o' ? { m: pref.tpl[+k.slice(1)] } : { q: +k }); }, sheetEl);
  on('[data-xo]', b => { pref.tpl.splice(+b.dataset.xo, 1); savePref(); re(); }, sheetEl);
  if (!inp) return;
  on('#co', () => { const v = clean(inp.value, 80); if (!v) return inp.focus(); if (pref.tpl.length >= 8) return toast(t('ownfull')); if (!pref.tpl.includes(v)) pref.tpl.push(v); savePref(); inp.value = ''; re(); });
  $('.ci').addEventListener('submit', e => { e.preventDefault(); const v = clean(inp.value, 80); if (v && say({ m: v })) inp.value = ''; });
}

/* ---------- a rule played on a small board ---------- */
let DM = null;
function demoStop() { if (DM) { const d = DM; DM = null; clearTimeout(d.tm); d.wake && d.wake(); } }
const cubeHTML = () => `<div class="dw"><div class="cube">${[1, 2, 3, 4, 5, 6].map(face).join('')}</div></div>`;
/* A lesson has parts: without the rule, with the rule, and "you try". Every part is cut into single steps.
   The steps come from the real rules engine, so the lesson can never show something the game does not do. */
function lesson(root, k) {
  demoStop();
  const W = (LESSONS[pref.lang] || LESSONS.en)[k], def = Demos.D[k], d = DM = { k, rot: 0 }, P = s => t('cn')[s], copy = x => JSON.parse(JSON.stringify(x));
  const parts = [def.o && 'o', 'w', k === 'turn15' || k === 'mins' ? null : 'y'].filter(Boolean);
  let part = parts[0], steps = [], at = 0, auto = true, run = 0;
  root.innerHTML = `<p class="lw">${W[0]}</p>${parts.length > 1 ? `<div class="lt">${parts.map(x => `<button data-pt="${x}">${t('lp' + x)}</button>`).join('')}</div>` : ''}
  <div class="lb"><div class="bw"><div class="bdy"></div></div></div>
  <div class="lc"><div class="ld"></div><p aria-live="polite"></p></div>
  <div class="lk"><button class="ic" id="kp" aria-label="${t('lsBack')}">${ICON.prev}</button><button class="ic" id="ka" aria-label="${t('pause')}"></button><button class="ic" id="kn" aria-label="${t('lsStep')}">${ICON.next}</button><button class="ic" id="kr" aria-label="${t('lsAgain')}">${ICON.again}</button><i class="lg"><u></u></i></div>
  <div class="tipb">${ICON.star}<span><b>${t('lsKeep')}</b>${W[3]}</span></div>`;
  const bw = $('.bw', root), bd = $('.bdy', root), cap = $('.lc p', root), box = $('.lc', root), dice = $('.ld', root), rules = p => (p === 'o' ? def.o.r : def.r) || {};
  const fill = (key, o) => t(key).replace(/\{(\w)\}/g, (m, x) => o && o[x] != null ? o[x] : m), say0 = (txt, cls) => { cap.textContent = txt; box.className = 'lc ' + (cls || ''); cap.classList.remove('in'); cap.offsetWidth; cap.classList.add('in'); };
  const live = n => DM === d && root.isConnected && run === n;
  const nap = (ms, n) => new Promise((ok, no) => { const end = () => live(n) ? ok() : no(d); d.wake = () => { clearTimeout(d.tm); end(); }; d.tm = setTimeout(end, ms); });
  const spot = (cells, cls) => cells.forEach(c => { const e = document.createElement('i'); e.className = 'spt ' + cls; e.style.left = c[0] * d.u + 'px'; e.style.top = c[1] * d.u + 'px'; bd.append(e); });
  const wipe = () => { $$('.spt,.glw,.tgt', bd).forEach(e => e.remove()); $$('.tok', bd).forEach(e => e.classList.remove('can', 'hot')); };
  const seeDice = (a, spin) => { if (!a.length) { dice.innerHTML = '<div class="dw off"></div>'; return; } dice.innerHTML = a.map(cubeHTML).join(''); dice.classList.toggle('d2', a.length > 1); $$('.cube', dice).forEach((c, i) => { if (spin) { turnCube(c, a[i] % 6 + 1, 0, 0, true); c.offsetWidth; } turnCube(c, a[i], spin ? 720 : 0, spin ? 360 : 0, !spin); }); };

  /* cut a part into steps, each with a picture of the board before it */
  function plan(p) {
    const st = Demos.setup(L, k, p === 'o'), out = [], v = { tokens: copy(st.tokens), shield: copy(st.shield), s: L.cur(st), dice: [] };
    const add = (kind, txt, x) => out.push(Object.assign({ kind, txt, v: copy(v) }, x));
    add('first', k === 'oneOut' && p !== 'o' ? t('nStart') : fill('dT', { p: P(v.s) }));
    const ev = e => {
      const q = P(e.s);
      switch (e.k) {
        case 'roll': v.s = e.s; add('roll', fill(e.w ? 'dR2' : 'dR', { p: q, n: e.v, m: e.w }), { e }); v.dice = e.w ? [e.v, e.w] : [e.v]; break;
        case 'move': add('move', fill(e.from === -1 ? 'dO' : e.back ? 'dMB' : e.j != null ? 'dMP' : 'dM', { p: q, n: e.path.length }), { e }); [e.i, e.j].forEach(i => { if (i != null) { v.tokens[e.s][i] = e.path[e.path.length - 1]; v.shield[e.s][i] = 0; } }); break;
        case 'kill': add('kill', fill('dK', { p: P(e.by), q }), { e }); v.tokens[e.s][e.i] = -1; v.shield[e.s][e.i] = 0; break;
        case 'back': add('back', t('dBk'), { e }); v.tokens[e.s][e.i] = -1; break;
        case 'jump': add('jump', t('dJump'), { e }); v.tokens[e.s][e.i] = e.to; break;
        case 'shield': add('shield', t('dSh'), { e }); v.shield[e.s][e.i] = 1; break;
        case 'lucky': add('note', t('dLu')); break;
        case 'home': add('home', fill('dH', { p: q }), { e }); break;
        case 'again': add('note', fill('dA', { p: q })); v.dice = []; v.s = e.s; break;
        case 'nomove': add('no', fill('dN', { p: q })); break;
        case 'void': add('no', t('dV')); break;
        case 'bank': add('note', fill('dBank', { p: q })); break;
        case 'skip': add('no', t('dSkip')); break;
        case 'time': add('note', t('dTime')); break;
        case 'revenge': add('note', fill('dRev', { p: q })); v.s = e.s; break;
        case 'rank': add('win', fill('dWin', { p: q }), { e }); break;
        case 'turn': v.s = e.s; v.dice = []; add('turn', fill('dT', { p: q })); break;
      }
    };
    (p === 'o' ? def.o : def).s.forEach(x => {
      if (x === 'pass') add('wait', t('lsWait'));
      if (typeof x === 'string' && x !== 'pass' && x !== 'time') { const a = L.actions(st).find(y => y.key === x); add('aim', t(L.hits(st, a) ? 'lsAimK' : 'lsAim'), { a, s: L.actor(st), st: copy(st), x, all: L.movable(st) }); }
      Demos.step(L, st, x).forEach(ev);
    });
    while (out.length > 1 && out[out.length - 1].kind === 'turn') out.pop();
    add('end', p === 'o' ? W[1] : p === 'y' ? t('lsWell') + ' ' + W[2] : W[2]); return out;
  }
  /* the board as it is before step i */
  function draw(q) {
    wipe(); $$('.pt,.trl,.ring,.dust', bd).forEach(e => e.remove());
    Object.assign(d, { eng: d.st0, shown: { shield: copy(q.v.shield), tokens: q.v.tokens }, disp: copy(q.v.tokens), moving: null });
    for (const s in d.toks) d.toks[s].forEach(e => e.getAnimations({ subtree: false }).forEach(a => a.cancel()));
    place(true, d); seeDice(q.v.dice); root.style.setProperty('--w', COL[q.v.s]);
  }
  const read = x => 1100 + x.length * 42;      // time to read a line
  async function act1(q, n) {
    const e = q.e; say0(q.txt, q.kind === 'end' ? 'end ' + part : q.kind === 'no' ? 'bad' : ['kill', 'home', 'win'].includes(q.kind) ? 'good' : '');
    switch (q.kind) {
      case 'roll': root.style.setProperty('--w', COL[e.s]); snd('roll', 1, .5); seeDice(e.w ? [e.v, e.w] : [e.v], true); await nap(900, n); dice.classList.add('lit'); setTimeout(() => dice.classList.remove('lit'), 900); await nap(500, n); break;
      case 'aim': { q.all.forEach(i => d.toks[q.s][i].classList.add('can')); [q.a.i, q.a.j].forEach(i => { if (i >= 0) d.toks[q.s][i].classList.add('hot'); }); glow(bd, d, q.st, q.s, q.a); await nap(1500, n); break; }
      case 'move': {
        wipe(); d.moving = [e.s, e.i, e.j == null ? -1 : e.j]; let was = e.from; if (d.shown.shield) d.moving.slice(1).forEach(i => { if (i >= 0) d.shown.shield[e.s][i] = 0; });
        for (const p of e.path) { trail(d, bd, e.s, was); was = p; d.moving.slice(1).forEach(i => { if (i < 0) return; d.disp[e.s][i] = p; const el = d.toks[e.s][i]; el.classList.remove('hop'); el.offsetWidth; el.classList.add('hop'); }); place(false, d); snd('hop' + e.s, 1, .5); await nap(300, n); }
        d.moving = null; place(false, d); await nap(200, n); break; }
      case 'kill': if (FX() === 'off') { d.disp[e.s][e.i] = -1; place(false, d); } else await killFx(d, e, 1.1, bw); if (!live(n)) throw d; break;
      case 'back': d.disp[e.s][e.i] = -1; place(false, d); snd('kill'); break;
      case 'jump': { d.disp[e.s][e.i] = e.to; const el = d.toks[e.s][e.i]; el.style.transition = 'transform .5s cubic-bezier(.3,1.500,.5,1)'; place(false, d); snd('jump', 1, .6); await nap(600, n); el.style.transition = ''; break; }
      case 'shield': d.shown.shield[e.s][e.i] = 1; place(false, d); snd('shield', 1, .6); break;
      case 'home': if (FX() !== 'off') homeFx(d, e.s, e.i, bw); snd('home', 1, .6); break;
      case 'win': snd('rank', 1, .6); confetti(); break;
      case 'no': snd('nomove', 1, .6); bw.animate([{ transform: 'none' }, { transform: 'translateX(-5px)' }, { transform: 'translateX(5px)' }, { transform: 'none' }], { duration: 260 }); break;
      case 'wait': dice.innerHTML = `<div class="cnt15">15</div>`; for (let c = 15; c >= 0; c -= 3) { $('.cnt15', dice).textContent = c; await nap(420, n); } break;
      case 'turn': case 'first': root.style.setProperty('--w', COL[q.v.s]); break;
    }
  }
  const bar = () => { $('.lg u', root).style.width = (at + 1) / steps.length * 100 + '%'; $('#ka', root).innerHTML = auto ? ICON.pause : ICON.play; $('#kp', root).disabled = !at && part === parts[0]; };
  async function go(i, one) {                    // from step i on; one: only this step
    const n = ++run; clearTimeout(d.tm); if (one) auto = false; at = i;
    try {
      for (;;) {
        const q = steps[at]; bar(); draw(q); await act1(q, n); if (q.kind === 'end') learned();
        if (!auto) return;
        await nap(q.kind === 'end' ? read(q.txt) + 900 : ['turn', 'first'].includes(q.kind) ? 900 : Math.max(700, read(q.txt) * .62), n);
        if (at < steps.length - 1) { at++; continue; }
        const nx = parts[parts.indexOf(part) + 1]; if (nx && nx !== 'y') return open(nx); auto = false; bar(); hint(); return;
      }
    } catch (e) { if (e !== d) throw e; }
  }
  const hint = () => { const b = $('[data-pt="y"]', root); b && b.classList.add('call'); };
  function learned() { if (part === 'o' || pref.seen.includes(k)) return; pref.seen.push(k); savePref(); }
  function open(p, still) {
    part = p; auto = !still; $$('[data-pt]', root).forEach(b => { b.classList.toggle('on', b.dataset.pt === p); if (b.dataset.pt === p) b.classList.remove('call'); });
    bd.innerHTML = boardSVG(0, rules(p), pref.bt); const st = d.st0 = Demos.setup(L, k, p === 'o'); d.u = bd.clientWidth / 15; bd.style.setProperty('--u', d.u + 'px'); d.toks = {}; dice.className = 'ld dz' + pref.dz;
    st.seats.forEach(x => { d.toks[x.seat] = [0, 1, 2, 3].map(i => { const e = document.createElement('div'); e.className = 'tok'; e.innerHTML = '<i class="gs"></i>' + pawn(x.seat); e.addEventListener('click', () => d.tap && d.tap(x.seat, i)); bd.append(e); return e; }); });
    steps = plan(p); at = 0; $('.lk', root).hidden = p === 'y'; d.tap = null; dice.onclick = null;
    p === 'y' ? mine1() : go(0);
  }
  /* the player's own turn: the same place on the board, but now he rolls and he moves */
  async function mine1() {
    const n = ++run; let miss = 0;
    try {
      for (at = 0; at < steps.length; at++) {
        const q = steps[at], me = q.kind === 'roll' ? q.e.s === 0 : q.kind === 'aim' && q.s === 0; bar(); draw(q);
        if (me && q.kind === 'roll') {
          say0(t('lsTapDice'), 'ask'); seeDice(q.v.dice.length ? q.v.dice : [6]); dice.classList.add('go'); dice.insertAdjacentHTML('beforeend', `<i class="hand">${ICON.tapme}</i>`);
          await new Promise((ok, no) => { d.wake = () => no(d); dice.onclick = () => { snd('press'); ok(); }; }); dice.onclick = null; dice.classList.remove('go'); if (!live(n)) throw d;
        } else if (me) {
          const pair = q.a.j >= 0, good = i => i === q.a.i || i === q.a.j; say0(fill('lsTapTok', { n: q.a.d }), 'ask'); q.all.forEach(i => d.toks[0][i].classList.add('can'));
          await new Promise((ok, no) => { d.wake = () => no(d); d.tap = (s, i) => { if (s !== 0 || !q.all.includes(i)) return; if (good(i)) return ok(); miss++; snd('nomove', 1, .6); say0(t('lsOther'), 'bad'); d.toks[0][q.a.i].classList.add('hot'); glow(bd, d, q.st, 0, q.a); }; }); d.tap = null; if (!live(n)) throw d; snd('press');
          if (pair || q.a.m === 'b') { glow(bd, d, q.st, 0, q.a); await nap(700, n); } continue;
        }
        await act1(q, n); if (q.kind === 'end') { learned(); confetti(); snd('rank', 1, .7); return; }
        await nap(['turn', 'first'].includes(q.kind) ? 800 : Math.max(600, read(q.txt) * .5), n);
      }
    } catch (e) { if (e !== d) throw e; }
  }
  $$('[data-pt]', root).forEach(b => b.addEventListener('click', () => { snd('tap'); open(b.dataset.pt); }));
  const btn = (id, f) => $(id, root).addEventListener('click', () => { snd('tap'); f(); });
  btn('#kn', () => { if (at < steps.length - 1) go(at + 1, true); else { const nx = parts[parts.indexOf(part) + 1]; if (nx) open(nx, nx !== 'y'); } });
  btn('#kp', () => { if (at) go(at - 1, true); else { const pv = parts[parts.indexOf(part) - 1]; if (pv) open(pv, true); } });
  btn('#ka', () => { auto = !auto; if (auto) go(at < steps.length - 1 ? at + 1 : 0); else { bar(); clearTimeout(d.tm); } });
  btn('#kr', () => open(part));
  open(part);
}
/* ---------- a shining path on the board ----------
   Shows every square a token walks, with its number, where it stops and what happens there. */
function glow(host, g, st, s, a, soft) {
  const T = st.tokens[s], c = p => turnCell(cellOf(s, a.i, p), g.rot), pts = [c(T[a.i])].concat(a.path.map(c)).map(q => [q[0] + .5, q[1] + .5]), end = pts[pts.length - 1], sim = JSON.parse(JSON.stringify(st)); let ev = [];
  if (!soft) try { ev = L.move(sim, a.key) || []; } catch (e) { ev = []; }
  const j = ev.find(e => e.k === 'jump'), kill = ev.filter(e => e.k === 'kill'), what = kill.length ? 'kill' : ev.some(e => e.k === 'home') ? 'home' : j ? 'jump' : ev.some(e => e.k === 'shield') || !soft && L.abs(s, a.path[a.path.length - 1]) >= 0 && L.safe(st, L.abs(s, a.path[a.path.length - 1])) ? 'safe' : '';
  const line = pts.map(q => q.join()).join(' '), jp = j && turnCell(cellOf(s, a.i, j.to), g.rot), e = document.createElement('div'); e.className = 'glw' + (soft ? ' soft' : ''); e.style.setProperty('--c', COL[s]);
  e.innerHTML = `<svg viewBox="0 0 15 15"><polyline class="g1" points="${line}"/><polyline class="g2" points="${line}"/><polyline class="g3" points="${line}"/>${jp ? `<path class="g4" d="M${end} Q${(end[0] + jp[0] + .5) / 2 - .6},${(end[1] + jp[1] + .5) / 2 - 1.2} ${jp[0] + .5},${jp[1] + .5}"/>` : ''}</svg>`
    + pts.slice(1).map((q, n) => `<b class="${n === pts.length - 2 ? 'end' : ''}" style="left:${q[0] / 15 * 100}%;top:${q[1] / 15 * 100}%;animation-delay:${n * 45}ms">${T[a.i] === -1 ? '' : n + 1}</b>`).join('') + (what && what !== 'jump' ? `<em class="${what}" style="left:${end[0] / 15 * 100}%;top:${(end[1] - 1.150) / 15 * 100}%">${what === 'kill' ? ICON.hit : what === 'home' ? ICON.hm : ICON.star}</em>` : '');
  host.append(e); return what;
}

document.addEventListener('contextmenu', e => e.preventDefault());
looks();
/* Two kinds of news. A patch is a small fix inside this version: it comes by itself and can wait.
   A new version is a new APK from JK Store: that one is compulsory. */
function verText() { if (!window.JK || !JK.version) return ''; const n = JK.patch ? JK.patch() : 0; return ' ' + t('version') + ' ' + esc(JK.version()) + (n ? ', ' + t('patch') + ' ' + n : '') + '.'; }
let patchDue = false;
window.jkPatch = () => { patchDue = true; offerPatch(); };
function offerPatch() {
  if (!patchDue || screen !== 'home' || ROOM || Splash.on || !sheetEl.hidden) return;
  let w = null; try { w = JSON.parse(JK.patchWaiting()); } catch (e) {} if (!w || !w.n) return; patchDue = false;
  const l = w.note && (w.note[pref.lang] || w.note.en) || '';
  sheet(`<span class="chip pt0">${t('patch')} ${+w.n}</span><h2>${t('ptT')}</h2><p>${t('ptS').replace('{k}', +w.kb)}</p>${l ? `<ul class="nl">${String(l).split('\n').map(x => `<li>${esc(x)}</li>`).join('')}</ul>` : ''}<button class="btn" id="pa">${t('ptNow')}</button><button class="btn plain" id="x">${t('ptLater')}</button>`);
  on('#pa', () => { save(); JK.again(); }); on('#x', closeSheet);
}
window.jkChecked = k => { if (k === 'new') return; if (k === 'patch') { patchDue = true; if (screen === 'home') closeSheet(); return offerPatch(); } toast(t(k === 'net' ? 'upnet' : 'uplast')); };
/* a newer version is out: the game is saved, then nothing opens until it is updated */
mustUpdate = false;
window.jkUpdate = () => { mustUpdate = true; if (screen !== 'game' && !ROOM) toGate(); };
function toGate() { if (window.JK && JK.gate) { save(); awake(false); JK.gate(); } }
window.__t = { snd, homeFx, refresh, get HIST() { return HIST; }, get GAMES() { return GAMES; }, AU, packGames, unpackGames, get G() { return G; }, get ROOM() { return ROOM; }, layout, nowMs, lesson, replay, result, emoji, lessonScreen, glow, demoSheet, learn, home, pref, killFx, get DM() { return DM; } };
/* ---------- maintenance ----------
   One small file in JK-Store switches it: {"on":true,"until":"6:00 PM","en":"","gu":"","hi":""}. A game that is already running
   is played to its end; nothing new starts while it is on. Without internet, or without the file, the game stays open. */
const MT = { on: false, until: '', msg: {}, busy: false, told: false }, MTURL = 'https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/com.jk.ludo/maintenance.json';
function shut() {
  if (!MT.on || mustUpdate) return false;
  if (G) { save(); endGame(); } closeSheet(); if (ROOM) leaveRoom(true);
  const m = MT.msg[pref.lang] || t('mtS');
  show('maint', `<div class="scr home mnt">${toran()}<div class="hero"><div class="mgear">${ICON.gear}${ICON.gear}</div><h1>${t('mtT')}</h1><p>${esc(m).replace(/\n/g, '<br>')}</p>${MT.until ? `<b class="mtu">${t('mtU').replace('{t}', () => esc(MT.until))}</b>` : ''}<small>${t('mtK')}</small></div><button class="btn" id="mt">${ICON.again}${t('mtC')}</button></div>`, null);
  on('#mt', b => { b.disabled = true; checkMt(x => { if (MT.on) { const e = $('#mt'); if (e) e.disabled = false; toast(t(x ? 'mtN' : 'upnet')); } }); });
  return true;
}
function readMt(x) {                      // written by hand, so small slips are forgiven
  let o = null; try { o = JSON.parse(x); } catch (e) { const f = k => (x.match(new RegExp('"?' + k + '"?\\s*:\\s*"?([^",}\\n]*)')) || [])[1] || ''; o = { on: f('on').trim(), until: f('until').trim() }; }
  if (!o || typeof o !== 'object') o = {}; const c = (v, n) => typeof v === 'string' ? v.trim().slice(0, n) : '';
  return { on: o.on === true || o.on === 1 || /^(on|true|yes|1)$/i.test(c(o.on, 9)), until: c(o.until, 40), msg: { en: c(o.en, 200), gu: c(o.gu, 200), hi: c(o.hi, 200) } };
}
function setMt(o) {
  const was = MT.on, key = JSON.stringify([MT.until, MT.msg]); Object.assign(MT, o);
  if (!MT.on) { MT.told = false; if (was && screen === 'maint') { home(); toast(t('mtO')); if (patchDue) setTimeout(offerPatch, 900); } return; }
  if (screen === 'game') { if (!MT.told && G && !G.eng.over) { MT.told = true; toast(t('mtG')); } return; }
  if (screen !== 'maint' || key !== JSON.stringify([MT.until, MT.msg])) shut();
}
function checkMt(then) {
  if (MT.busy) return then && then(false); MT.busy = true; const a = new AbortController(), k = setTimeout(() => a.abort(), 9000);
  fetch(MTURL, { cache: 'no-store', signal: a.signal }).then(r => r.ok ? r.text() : r.status === 404 ? '{}' : Promise.reject()).then(x => { setMt(readMt(x)); return true; }, () => false)
    .then(ok => { clearTimeout(k); MT.busy = false; MT.at = Date.now(); then && then(ok); });
}
setInterval(() => { if (!document.hidden && Date.now() - (MT.at || 0) > (MT.on ? 3e4 : 12e4)) checkMt(); }, 5000);
document.addEventListener('visibilitychange', () => { if (!document.hidden) checkMt(); });
applyFest(); home(); checkMt();
window.jkOk = true; if (window.JK && JK.patchGood) JK.patchGood();
/* opening scene: asks for agreement once, and again only when Splash.TERMS goes up */
Splash.start({
  first: store.get('terms', 0) < Splash.TERMS, board: () => boardSVG(0),
  words: { agree: t('agree'), go: t('goOn'), terms: t('terms'), privacy: t('privacy') },
  begin: () => { window.jkBorn = performance.now() + 300; if (AU.buf.logo) opening(); },
  done: () => {
    if (window.JK && JK.drawn) setTimeout(() => JK.drawn(), 600);
    const n = window.JK && JK.patch ? JK.patch() : 0, k = n && JK.version() + '-' + n;
    if (n && store.get('pseen', '') !== k) { store.set('pseen', k); toast(t('ptOn').replace('{n}', n)); }
    if (window.JK && JK.patchWaiting && JK.patchWaiting()) patchDue = true;      // it came while the game was still opening
    setTimeout(offerPatch, 900);
  },
  accept: v => { store.set('terms', v); snd('press'); }, link: openDoc
});
askTime(); if (window.JK && JK.due && JK.due()) jkUpdate();
})();
