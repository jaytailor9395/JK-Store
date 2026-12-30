/* JK Ludo - pure rules engine. No DOM here, so it can be tested in Node.
   Token position: -1 yard, 0..50 track, 51..55 home column, 56 home,
   60 = the cell just behind own start (only used when a token must lap again).
   A move is an action { key, i, j, d, m, path }: token i (and partner token j), die d,
   m = 'f' forward, 'b' back to capture, 'p' two tokens together. */
(function (root) {
  'use strict';
  const YARD = -1, HOME = 56, LAP = 60;
  const SAFE = new Set([0, 8, 13, 21, 26, 34, 39, 47]);
  const SEATS = { 2: [0, 2], 3: [0, 1, 2], 4: [0, 1, 2, 3] };
  const ORIGINAL = { exitOn1: false, killToEnter: false, block: false, quick: false,
    mustKill: false, noStar: false, six3Back: false, oneOut: false,
    bank6: false, try3: false, no6: false, two: false, back: false, kill2: false, revenge: false, startKill: false,
    pair: false, pairKill: false, over: false, bounce: false, team: false, turn15: false, magic: false, mins: 0,
    soon: 0,                               // with every token still in the yard, a six comes by this roll at the latest (6 or 10; 0 = plain luck)
    pz: 0, pzt: 0 };                       // pauses a player has (0 any, 1, 3, 9 none) and the longest one in a room, in minutes
  const CLASH = [['bank6', 'no6'], ['bank6', 'two'], ['over', 'bounce']];   // cannot be on together
  /* magic squares, the same four times round the board */
  const JUMP = 4, SHIELD = 6, LUCKY = 11;
  const magic = (st, c) => !st.rules.magic || c < 0 ? '' : c % 13 === JUMP ? 'jump' : c % 13 === SHIELD ? 'shield' : c % 13 === LUCKY ? 'lucky' : '';
  /* squares where a token cannot be captured; with noStar only the four start squares count */
  const safe = (st, c) => st.rules.noStar ? c % 13 === 0 : SAFE.has(c);

  /* a set of rules that makes sense together */
  function tidy(rules, players) {
    const r = Object.assign({}, ORIGINAL, rules);
    if (r.pairKill) r.pair = r.block = true;
    CLASH.forEach(([a, b]) => { if (r[a] && r[b]) r[b] = false; });
    if (players && players !== 4) r.team = false;
    r.mins = [5, 10, 15].includes(r.mins) ? r.mins : 0;
    r.soon = [6, 10].includes(r.soon) ? r.soon : 0;
    r.pz = [1, 3, 9].includes(r.pz) ? r.pz : 0; r.pzt = [1, 2, 5, 10].includes(r.pzt) ? r.pzt : 0;
    return r;
  }
  function create(seats, rules) {
    // seats: [{seat, name, type, pid}] sorted clockwise
    const tokens = {}, kills = {}, shield = {}, stat = {}, r = tidy(rules, seats.length);
    seats.forEach(s => { tokens[s.seat] = [r.oneOut ? 0 : -1, -1, -1, -1]; kills[s.seat] = 0; shield[s.seat] = [0, 0, 0, 0]; stat[s.seat] = { x: 0, l: 0, f: 0, c: 0 }; });
    return { seats, rules: r, tokens, kills, shield, turn: 0, phase: 'roll', die: 0, dice: [], sixes: 0, last: -1, lastS: -1,
      bonus: 0, gain: 0, tries: 0, moved: false, hurt: [], queue: [], ret: null, ranks: [], over: false, left: r.mins * 60000, stat, pzu: {} };
  }
  /* stat: sixes, tokens lost, longest run in one turn, run so far. pzu: pauses used by each player */
  /* games saved by, or sent from, an earlier version lack the newer fields */
  function fix(st) {
    const f = create(st.seats, st.rules);
    if (!Array.isArray(st.dice)) { st.dice = st.phase === 'move' ? [st.die] : []; st.gain = st.phase === 'move' && st.die === 6 ? 1 : 0; }
    st.rules = f.rules; for (const k in f) if (st[k] === undefined) st[k] = f[k];
    return st;
  }
  const cur = st => st.seats[st.turn].seat;
  const mate = (st, a) => st.rules.team ? (a + 2) % 4 : -1;
  const rival = (st, a, b) => a !== b && b !== mate(st, a);
  const need = st => st.rules.quick ? 1 : 4;
  const done = (st, seat) => st.tokens[seat].filter(p => p === HOME).length >= need(st);
  /* in a team, a player who is home plays the partner's tokens */
  const actor = st => { const s = cur(st); return st.rules.team && done(st, s) ? mate(st, s) : s; };
  function abs(seat, pos) {
    if (pos >= 0 && pos <= 50) return (seat * 13 + pos) % 52;
    if (pos === LAP) return (seat * 13 + 51) % 52;
    return -1;
  }
  function blocked(st, seat, cell) {
    if (!st.rules.block || cell < 0 || safe(st, cell)) return false;
    /* in a quick team game a player who is home never moves his other tokens again: they are no wall, or both teams could be stuck for ever */
    return st.seats.some(o => rival(st, seat, o.seat) && !(st.rules.team && done(st, o.seat)) && st.tokens[o.seat].filter(p => abs(o.seat, p) === cell).length >= 2);
  }
  /* cells a token would walk through, or null if it cannot move. pair: may break a block by landing on it */
  function path(st, seat, i, die, pair) {
    let p = st.tokens[seat][i], down = false;
    if (p === YARD) return !pair && (die === 6 || (st.rules.exitOn1 && die === 1)) ? [0] : null;
    if (p === HOME) return null;
    const out = [];
    for (let n = 0; n < die; n++) {
      if (p === HOME) { if (st.rules.over) break; if (!st.rules.bounce) return null; down = true; }
      if (down) p--;
      else if (p === LAP) p = 0;
      else if (p === 50 && st.rules.killToEnter && !st.kills[seat]) p = LAP;
      else p++;
      if (blocked(st, seat, abs(seat, p)) && !(pair && st.rules.pairKill && n === die - 1)) return null;
      out.push(p);
    }
    return out;
  }
  function backPath(st, seat, i, die) {
    let p = st.tokens[seat][i]; const out = [];
    if (p < 0 || p > 50 && p !== LAP) return null;
    for (let n = 0; n < die; n++) {
      p = p === LAP ? 50 : p - 1;
      if (p < 0 || blocked(st, seat, abs(seat, p))) return null;
      out.push(p);
    }
    return out;
  }
  /* rival tokens captured when `seat` stops at position `to` */
  function victims(st, seat, to, out) {
    const c = abs(seat, to), v = [];
    if (c < 0 || safe(st, c) && !(out && st.rules.startKill)) return v;
    st.seats.forEach(o => { if (rival(st, seat, o.seat)) st.tokens[o.seat].forEach((p, j) => { if (abs(o.seat, p) === c && !(st.shield && st.shield[o.seat][j])) v.push([o.seat, j]); }); });
    return v;
  }
  const hits = (st, a) => { const s = actor(st); return victims(st, s, a.path[a.path.length - 1], st.tokens[s][a.i] === YARD).length > 0; };
  function captures(st, seat, i, die) {
    const pa = path(st, seat, i, die);
    return !!pa && victims(st, seat, pa[pa.length - 1], st.tokens[seat][i] === YARD).length > 0;
  }
  function actions(st) {
    if (st.over || st.phase !== 'move') return [];
    const s = actor(st), T = st.tokens[s], out = [], add = (i, d, m, pa, j) => out.push({ key: i + m + d, i, j: j == null ? -1 : j, d, m, path: pa });
    [...new Set(st.dice)].forEach(d => {
      for (let i = 0; i < 4; i++) {
        let pa = path(st, s, i, d); if (pa) add(i, d, 'f', pa);
        if (st.rules.back && (pa = backPath(st, s, i, d)) && victims(st, s, pa[pa.length - 1]).length) add(i, d, 'b', pa);
        if (st.rules.pair && d % 2 === 0 && T[i] >= 0 && T[i] !== HOME) {
          const j = T.indexOf(T[i], i + 1);
          if (j > 0 && T.indexOf(T[i]) === i && (pa = path(st, s, i, d / 2, true))) add(i, d, 'p', pa, j);
        }
      }
    });
    if (st.rules.mustKill) { const k = out.filter(a => hits(st, a)); if (k.length) return k; }
    return out;
  }
  const movable = st => [...new Set(actions(st).reduce((a, x) => a.concat(x.i, x.j < 0 ? [] : x.j), []))].sort();

  function start(st, ev, idx) {
    Object.assign(st, { turn: idx, sixes: 0, last: -1, lastS: -1, phase: 'roll', dice: [], bonus: 0, gain: 0, tries: 0, moved: false, hurt: [] });
    if (st.stat) st.stat[cur(st)].c = 0;
    ev.push({ k: 'turn', s: cur(st) });
  }
  function nextTurn(st, ev) {
    let t = st.turn;
    do { t = (t + 1) % st.seats.length; } while (st.ranks.includes(st.seats[t].seat));
    st.queue = []; st.ret = null; start(st, ev, t);
  }
  /* everything rolled has been used, or cannot be used */
  function endRoll(st, ev) {
    st.dice = []; st.bonus += st.gain; st.gain = 0;
    const s = cur(st), out = st.ranks.includes(s);
    if (st.rules.revenge && !st.ret && st.hurt.length) {
      st.ret = { turn: st.turn, bonus: out ? 0 : st.bonus, out }; st.queue = st.hurt.slice(); st.hurt = [];
    }
    if (st.queue.length) {
      const v = st.queue.shift(); ev.push({ k: 'revenge', s: v }); return start(st, ev, st.seats.findIndex(p => p.seat === v));
    }
    if (st.ret) {                                   // the single rolls are over: back to the player who captured
      const r = st.ret; st.ret = null;
      if (st.ranks.includes(st.seats[r.turn].seat) || !r.bonus) { st.turn = r.turn; return nextTurn(st, ev); }
      start(st, ev, r.turn); st.bonus = r.bonus - 1; ev.push({ k: 'again', s: cur(st) }); return;
    }
    if (out) return nextTurn(st, ev);
    if (st.bonus > 0) { st.bonus--; st.phase = 'roll'; st.moved = false; ev.push({ k: 'again', s }); return; }
    if (st.rules.try3 && !st.moved && st.tries < 2 && st.tokens[actor(st)].every(p => p === YARD || p === HOME)) {
      st.tries++; st.sixes = 0; st.phase = 'roll'; ev.push({ k: 'again', s, t: st.tries }); return;
    }
    nextTurn(st, ev);
  }
  function settle(st, ev) {
    if (st.dice.length && actions(st).length) { st.phase = 'move'; return; }
    if (!st.moved) ev.push({ k: 'nomove', s: cur(st) });
    endRoll(st, ev);
  }
  /* v: one number, or two when the two dice rule is on */
  function roll(st, v) {
    if (st.over || st.phase !== 'roll') return null;
    const vs = st.rules.two ? [].concat(v, v).slice(0, 2) : [].concat(v).slice(0, 1), s = cur(st);
    const ev = [st.rules.two ? { k: 'roll', s, v: vs[0], w: vs[1] } : { k: 'roll', s, v: vs[0] }], six = vs.every(x => x === 6);
    st.die = vs[0]; st.die2 = vs[1] || 0; st.moved = false;
    if (st.stat) st.stat[s].x += vs.filter(x => x === 6).length;
    st.sixes = six && !st.rules.no6 && !st.ret ? st.sixes + 1 : 0;
    if (st.sixes === 3) {
      ev.push({ k: 'void', s });
      const i = st.last, T = st.tokens[st.lastS], p = i >= 0 ? T[i] : -1;
      if (st.rules.six3Back && i >= 0 && p !== YARD && p !== HOME) { T[i] = YARD; st.shield[st.lastS][i] = 0; ev.push({ k: 'back', s: st.lastS, i, from: p }); }
      st.hurt = []; nextTurn(st, ev); return ev;
    }
    st.dice = st.dice.concat(vs);
    if (six && st.rules.bank6 && !st.ret) { ev.push({ k: 'bank', s, d: st.dice.slice() }); return ev; }
    if (six && !st.rules.no6 && !st.ret) st.gain = 1;
    st.phase = 'move';
    settle(st, ev);
    return ev;
  }
  const pick = (st, a) => { const all = actions(st); return typeof a === 'number' ? all.find(x => x.i === a && x.m === 'f') || all.find(x => x.i === a || x.j === a) : all.find(x => x.key === a); };
  /* a: an action key, or a token number (its plain forward move) */
  function move(st, a) {
    const act = pick(st, a); if (!act) return null;
    const s = actor(st), T = st.tokens[s], pa = act.path, from = T[act.i], ids = act.j < 0 ? [act.i] : [act.i, act.j];
    let to = pa[pa.length - 1];
    const ev = [Object.assign({ k: 'move', s, i: act.i, from, path: pa }, act.j < 0 ? {} : { j: act.j }, act.m === 'b' ? { back: 1 } : {})];
    st.dice.splice(st.dice.indexOf(act.d), 1); st.moved = true;
    const v = victims(st, s, to, from === YARD);
    ids.forEach(i => { T[i] = to; st.shield[s][i] = 0; }); st.last = act.i; st.lastS = s;
    v.forEach(([o, j]) => {
      ev.push({ k: 'kill', s: o, i: j, from: st.tokens[o][j], by: s });
      st.tokens[o][j] = YARD; st.shield[o][j] = 0; st.kills[s]++;
      if (!st.ret) st.gain = Math.max(st.gain, st.rules.kill2 ? 2 : 1);
      if (st.stat) st.stat[o].l++;
      if (!st.hurt.includes(o)) st.hurt.push(o);
    });
    const mg = magic(st, abs(s, to));
    if (mg === 'jump') { to += 4; ids.forEach(i => { T[i] = to; ev.push({ k: 'jump', s, i, to }); }); }
    if (st.stat && from !== YARD && act.m !== 'b') { const q = st.stat[s]; q.c += pa.length + (mg === 'jump' ? 4 : 0); q.f = Math.max(q.f, q.c); }
    if (mg === 'shield') ids.forEach(i => { st.shield[s][i] = 1; ev.push({ k: 'shield', s, i }); });
    if (mg === 'lucky' && !st.ret) { st.gain = Math.max(st.gain, 1); ev.push({ k: 'lucky', s }); }
    if (to === HOME) { if (!st.ret) st.gain = Math.max(st.gain, 1); ids.forEach(i => ev.push({ k: 'home', s, i })); }
    if (st.rules.team) {
      if (done(st, s) && done(st, mate(st, s))) { rankTeam(st, s, ev); return ev; }
    } else if (done(st, s)) {
      st.ranks.push(s);
      ev.push({ k: 'rank', s, r: st.ranks.length });
      const left = st.seats.filter(x => !st.ranks.includes(x.seat));
      if (st.rules.quick || left.length <= 1) {
        const prog = x => st.tokens[x.seat].reduce((q, p) => q + (p === LAP ? 51 : p), 0);
        left.sort((x, y) => prog(y) - prog(x)).forEach(x => st.ranks.push(x.seat));
        return stop(st, ev);
      }
      st.gain = 0; st.bonus = 0; endRoll(st, ev); return ev;
    }
    settle(st, ev);
    return ev;
  }
  function stop(st, ev) { st.over = true; st.phase = 'over'; st.dice = []; ev.push({ k: 'over' }); return ev; }
  function rankTeam(st, s, ev) {
    const a = [s, mate(st, s)], b = st.seats.map(p => p.seat).filter(x => !a.includes(x));
    st.ranks = a.concat(b); ev.push({ k: 'rank', s, r: 1 }); return stop(st, ev);
  }
  /* points for a timed game: 1 a step, 10 a capture, 50 a token brought home */
  const score = (st, seat) => st.tokens[seat].reduce((a, p) => a + (p === HOME ? 106 : p === LAP ? 52 : p + 1), 0) + st.kills[seat] * 10;
  /* the clock ran out */
  function timeUp(st) {
    if (st.over) return null;
    const ev = [{ k: 'time' }], rest = st.seats.map(p => p.seat).filter(x => !st.ranks.includes(x));
    const pts = x => st.rules.team ? score(st, x) + score(st, mate(st, x)) : score(st, x);
    rest.sort((a, b) => pts(b) - pts(a) || (st.rules.team ? a % 2 - b % 2 : 0) || score(st, b) - score(st, a));
    st.ranks = st.ranks.concat(rest); ev.push({ k: 'rank', s: st.ranks[0], r: 1 }); return stop(st, ev);
  }
  /* the player took too long: the turn is lost */
  function pass(st) {
    if (st.over) return null;
    const ev = [{ k: 'skip', s: cur(st) }];
    st.gain = st.bonus = 0; st.hurt = []; st.tries = 9; st.moved = true; endRoll(st, ev); return ev;
  }

  /* computer player */
  function threat(st, seat, cell) {
    if (cell < 0 || safe(st, cell)) return 0;
    let n = 0;
    st.seats.forEach(o => {
      if (!rival(st, seat, o.seat) || st.ranks.includes(o.seat)) return;
      st.tokens[o.seat].forEach(p => {
        const a = abs(o.seat, p);
        if (a < 0) return;
        const d = (cell - a + 52) % 52;
        if (d >= 1 && d <= 6 || st.rules.back && d >= 46) n++;
      });
    });
    return n;
  }
  /* returns an action key */
  function choose(st, level, rnd) {
    rnd = rnd || Math.random;
    const m = actions(st), s = actor(st);
    if (m.length < 2) return m.length ? m[0].key : undefined;
    if (level === 'easy' && rnd() < 0.55) return m[Math.floor(rnd() * m.length)].key;
    let best = m[0], bs = -1e9;
    m.forEach(x => {
      const from = st.tokens[s][x.i], to = x.path[x.path.length - 1], n = x.j < 0 ? 1 : 2;
      const a = abs(s, from), b = abs(s, to), prog = Math.max(0, to === LAP ? 51 : to), mg = magic(st, b);
      let v = prog * 0.35 + rnd() * 2;
      if (to === HOME) v += 80 * n;
      else if (to > 50 && to < HOME && from <= 50) v += 45 * n;
      if (from > 50 && from < HOME && to !== HOME) v -= to < from ? 25 : 12;
      if (from === YARD) v += 62;
      victims(st, s, to, from === YARD).forEach(([o, j]) => { v += 85 + st.tokens[o][j] * 0.8 + (st.rules.killToEnter && !st.kills[s] ? 60 : 0); });
      if (b >= 0 && safe(st, b)) v += 26;
      if (mg) v += mg === 'jump' ? 34 : mg === 'lucky' ? 30 : 24;
      if (a >= 0 && safe(st, a) && from !== 0) v -= 16 * n;
      if (st.shield[s][x.i]) v -= 14;
      if (mg !== 'jump' && mg !== 'shield') v -= threat(st, s, b) * (14 + prog * 0.5);
      if (!st.shield[s][x.i]) v += threat(st, s, a) * (12 + Math.max(0, from) * 0.45);
      if (st.rules.block && b >= 0 && (n > 1 || st.tokens[s].some((p, j) => j !== x.i && p === to))) v += 20;
      if (x.m === 'b') v -= from - to;
      if (v > bs) { bs = v; best = x; }
    });
    return best.key;
  }
  const api = { YARD, HOME, LAP, SAFE, CLASH, safe, magic, captures, hits, victims, SEATS, ORIGINAL, tidy, create, fix, cur, actor, mate, rival, done, abs, path, actions, movable, roll, move, pass, timeUp, score, choose };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Ludo = api;
})(this);
