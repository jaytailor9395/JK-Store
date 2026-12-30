/* "Master" computer player. A small neural net (trained by self-play, see ai/train.c) scores positions;
   Master tries each move, then every dice result and best reply after it, before choosing. It never sees or changes the dice. */
(function (root) {
  'use strict';
  const L = typeof module !== 'undefined' && module.exports ? require('./engine.js') : root.Ludo;
  const HOME = 56, LAP = 60, NF = 28, NI = NF * 4 + 14, NH = 32;
  const RB = ['exitOn1', 'killToEnter', 'block', 'quick', 'mustKill', 'noStar', 'six3Back', 'oneOut'];
  let W = null;
  function load(b64) {
    const s = atob(b64), u = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i);
    const f = new Float32Array(u.buffer); let o = 0; const t = n => f.subarray(o, o += n);
    W = { w1: t(NH * NI), b1: t(NH), w2: t(NH), b2: t(1)[0] };
  }
  const prog = p => p < 0 ? 0 : p === LAP ? 56 : p + 5;
  const clone = st => { const c = Object.assign({}, st); c.tokens = {}; for (const k in st.tokens) c.tokens[k] = st.tokens[k].slice(); c.kills = Object.assign({}, st.kills); c.ranks = st.ranks.slice(); c.dice = st.dice.slice(); c.hurt = st.hurt.slice(); c.queue = st.queue.slice(); c.shield = {}; for (const k in st.shield) c.shield[k] = st.shield[k].slice(); if (st.ret) c.ret = Object.assign({}, st.ret); c.stat = null; return c; };
  const popc = m => { let n = 0; while (m) { n++; m &= m - 1; } return n; };
  const dest = (st, s, i, d) => { const p = L.path(st, s, i, d); return p ? p[p.length - 1] : -9; };
  function hit(st, act, s, c, lo) {
    let q = 1;
    for (const o of act) {
      if (!L.rival(st, s, o)) continue;
      let m = 0; const lap = st.rules.killToEnter && !st.kills[o];
      for (const p of st.tokens[o]) { const a = L.abs(o, p); if (a < 0) continue; const d = (c - a + 52) % 52; if (d < lo || d > lo + 5 || p !== LAP && p + d > 50 && !lap) continue; m |= 1 << (d - lo); }
      if (st.rules.back && lo === 1) for (const p of st.tokens[o]) { const a = L.abs(o, p), d = (a - c + 52) % 52; if (a >= 0 && d >= 1 && d <= 6 && p - d >= 0 && p <= 50) m |= 1 << (d - 1); }
      q *= 1 - popc(m) / 6;
    }
    return 1 - q;
  }
  function feat(st, me, again) {
    const x = new Float32Array(NI), seats = st.seats.map(p => p.seat), act = seats.filter(s => !st.ranks.includes(s));
    for (const s of seats) {
      const f = ((s - me + 4) & 3) * NF, T = st.tokens[s], fin = st.ranks.includes(s); let mx = 0, mn = 61, any = 1;
      x[f] = 1; x[f + 1] = fin ? 1 : 0; x[f + 10] = st.kills[s] > 0 ? 1 : 0;
      const od = [0, 1, 2, 3].sort((a, b) => prog(T[b]) - prog(T[a]) || a - b);
      for (let z = 0; z < 4; z++) {
        const p = T[od[z]], q = f + 16 + z * 3, g = prog(p) / 61; x[q] = g; mx = Math.max(mx, g); mn = Math.min(mn, g); x[f + 5] += g / 4;
        if (p === HOME) x[f + 2] += .25; else if (p === -1) x[f + 3] += .25; else if (p > 50 && p < HOME) x[f + 4] += .25;
        const c = L.abs(s, p); if (c < 0) continue;
        if (L.safe(st, c) || st.shield[s][od[z]]) { x[f + 6] += .25; x[q + 2] = 1; } else if (!fin) { const h = hit(st, act, s, c, 1); x[q + 1] = h; x[f + 7] += h * g; any *= 1 - h; x[f + 15] += hit(st, act, s, c, 7) * g; }
      }
      x[f + 8] = 1 - any; x[f + 11] = mx; x[f + 14] = mn;
      if (!fin) for (let d = 1; d <= 6; d++) {
        let bg = 0, can = 0, hm = 0;
        for (let i = 0; i < 4; i++) {
          const t = dest(st, s, i, d); if (t === -9) continue; can = 1; if (t === HOME) hm = 1;
          const c = L.abs(s, t); if (c < 0 || L.safe(st, c)) continue;
          let g = 0; for (const o of seats) if (L.rival(st, s, o)) for (const p of st.tokens[o]) if (L.abs(o, p) === c) g += prog(p) / 61;
          if (g > bg) bg = g;
        }
        x[f + 9] += bg / 6; x[f + 12] += can / 6; x[f + 13] += hm / 6;
      }
    }
    const y = NF * 4, nx = ((st.who == null ? L.cur(st) : st.who) - me + 4) & 3;
    x[y] = again ? 1 : 0; x[y + 1] = seats.length === 3 ? 1 : 0; x[y + 2] = seats.length === 4 ? 1 : 0;
    RB.forEach((k, i) => { x[y + 3 + i] = st.rules[k] ? 1 : 0; });
    if (!again && nx) x[y + 10 + nx] = 1;
    return x;
  }
  /* the goal: be first among the players still in the race. k = how many had already finished */
  const rew = (st, s, k) => st.ranks.indexOf(s) === k ? 1 : 0;
  function net(st, me, again) {
    const x = feat(st, me, again); let o = W.b2;
    for (let j = 0; j < NH; j++) { let a = W.b1[j]; const k = j * NI; for (let i = 0; i < NI; i++) a += W.w1[k + i] * x[i]; o += (a > 0 ? a : a * .05) * W.w2[j]; }
    return 1 / (1 + Math.exp(-o));
  }
  function val(st, me, again, k) {
    const m = L.mate(st, me);
    if (m >= 0) {                                 // partners win together, so both count, the one behind a little more
      if (st.over) return st.ranks[0] === me || st.ranks[0] === m ? 1 : 0;
      // each partner is judged against the two rivals alone; a partner being ahead is good, not bad
      const alone = (x, gone, ag) => L.done(st, x) ? 1 : net(Object.assign({}, st, { seats: st.seats.filter(p => p.seat !== gone), who: L.cur(st) }), x, ag);
      return (alone(me, m, again) + alone(m, me, false)) / 2;
    }
    if (st.ranks.includes(me)) return rew(st, me, k);
    if (st.ranks.length > k) return 0;
    return net(st, me, again);
  }
  const again = (c, s) => !c.over && L.cur(c) === s;
  /* use up whatever dice are left, one good move at a time */
  function finish(c) { while (!c.over && c.phase === 'move') L.move(c, best1(c)); return c; }
  function best1(st) {
    const m = options(st), s = L.cur(st), k = st.ranks.length; let b = m[0], bv = -1; if (m.length < 2) return b.i;
    for (const x of m) { const v = val(x.c, s, again(x.c, s), k); if (v > bv) { bv = v; b = x; } }
    return b.i;
  }
  /* average over the dice; dep = how many more turns to look ahead */
  function look(st, me, k, dep) {
    if (st.over || st.ranks.includes(me) || st.ranks.length > k) return val(st, me, false, k);
    let e = 0;
    if (st.rules.two) { let n = 0; for (let d = 1; d <= 6; d++) for (let f = d; f <= 6; f++) { const w = d === f ? 1 : 2; e += w * one(st, me, k, 1, [d, f]); n += w; } return e / n; }
    for (let d = 1; d <= 6; d++) e += one(st, me, k, dep, d);
    return e / 6;
  }
  function one(st, me, k, dep, d) {
    const s = L.cur(st), c = clone(st), void6 = d === 6 && st.sixes === 2;
    L.roll(c, d); finish(c);
    if (c.over || c.ranks.includes(me)) return val(c, me, false, k);
    return dep > 1 && !void6 ? look(c, me, k, dep - 1) : val(c, me, !void6 && s === me && L.cur(c) === me, k);
  }
  function options(st) {
    const T = st.tokens[L.actor(st)], seen = {}, out = [];
    for (const a of L.actions(st)) { const p = T[a.i] + a.m + a.d + (st.shield[L.actor(st)][a.i] ? 's' : ''); if (p in seen) continue; seen[p] = 1; const c = clone(st); L.move(c, a.key); out.push({ i: a.key, c, v: 0 }); }
    return out;
  }
  function choose(st, dep) {
    if (!W) return L.choose(st, 'hard');
    if (dep === 0) return best1(st);
    const s = L.cur(st), k = st.ranks.length, o = options(st); o.forEach(x => finish(x.c)); let b = o[0];
    if (o.length > 1) for (const x of o) { x.v = look(x.c, s, k, dep || 1); if (x.v > b.v) b = x; }
    return b.i;
  }
  /* the same, two turns deep, in small slices so that the screen never freezes; on a slow phone it stops at `ms` with the best so far */
  function think(st, done, ms) {
    st = clone(st); const s = L.cur(st), k = st.ranks.length, o = W ? options(st) : []; o.forEach(x => finish(x.c));
    if (o.length < 2) return done(W ? o[0].i : L.choose(st, 'hard'));
    const t0 = Date.now(), jobs = []; o.forEach(x => { x.v = look(x.c, s, k, 1); });
    const first = o.reduce((a, x) => x.v > a.v ? x : a).i;
    o.forEach(x => { x.v = 0; if (x.c.over || x.c.ranks.length > k || st.rules.two) x.v = 6 * look(x.c, s, k, 2); else for (let d = 1; d <= 6; d++) jobs.push([x, d]); });
    (function slice() {
      const a = Date.now();
      while (jobs.length && Date.now() - a < 9) { const [x, d] = jobs.shift(); x.v += one(x.c, s, k, 2, d); }
      if (!jobs.length) return done(o.reduce((p, x) => x.v > p.v ? x : p).i);
      if (Date.now() - t0 > (ms || 1500)) return done(first);
      setTimeout(slice, 0);
    })();
  }
  const api = { load, feat, val, choose, think };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else { root.Brain = api; if (root.BRAINDATA) { load(root.BRAINDATA); root.BRAINDATA = null; } }
})(this);
