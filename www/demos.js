/* A short scene for every rule. It is played by the real rules engine with the dice given here,
   so a demo can never show something the game does not do. test_demos.js checks what happens in each.
   o the same place without the rule, r rules, p seats, t tokens, s steps (number or pair: a roll, text: a move, or pass / time), n closing line, x must happen */
(function (root) {
  'use strict';
  const Y = -1, H = 56;
  const D = {
    b0: { t: { 0: [Y, Y, Y, Y], 1: [5, Y, Y, Y] }, s: [4, 2, '0f2', 6, '0f6', 3, '0f3'], x: 'nomove' },
    b1: { t: { 0: [10, Y, Y, Y], 1: [20, Y, Y, Y] }, s: [6, '0f6', 6, '0f6', 6], x: 'void' },
    b2: { t: { 0: [10, Y, Y, Y], 1: [1, Y, Y, Y] }, s: [4, '0f4', 2, '0f2'], x: 'kill' },
    b3: { t: { 0: [18, Y, Y, Y], 1: [8, Y, Y, Y] }, s: [3, '0f3'], n: 'nSafe', no: 'kill' },
    b4: { t: { 0: [52, H, Y, Y], 1: [20, Y, Y, Y] }, s: [5, 2, '0f2', 4, '0f4'], n: 'nExact', x: 'home' },
    b5: { t: { 0: [H, H, H, 53], 1: [30, H, Y, Y] }, s: [3, '3f3'], x: 'rank' },
    exitOn1: { o: { s: [1], x: 'nomove' }, r: { exitOn1: true }, t: { 0: [Y, Y, Y, Y], 1: [20, Y, Y, Y] }, s: [1, '0f1'], n: 'nOpen', x: 'move' },
    oneOut: { o: { s: [4], x: 'nomove' }, r: { oneOut: true }, t: {}, s: [4, '0f4', 5, '0f5'], n: 'nStart', x: 'move' },
    try3: { o: { s: [2], x: 'nomove' }, r: { try3: true }, t: { 0: [Y, Y, Y, Y], 1: [20, Y, Y, Y] }, s: [2, 4, 6, '0f6'], x: 'again' },
    no6: { o: { s: [6, '0f6'], x: 'again' }, r: { no6: true }, t: { 0: [10, Y, Y, Y], 1: [20, Y, Y, Y] }, s: [6, '0f6'], n: 'nNo6', no: 'again' },
    bank6: { o: { s: [6, '0f6', 4, '1f4'], x: 'again' }, r: { bank6: true }, t: { 0: [10, 28, Y, Y], 1: [30, Y, Y, Y] }, s: [6, 4, '2f6', '1f4'], x: 'bank' },
    two: { o: { s: [3, '0f3'], x: 'move' }, r: { two: true }, t: { 0: [10, 28, Y, Y], 1: [30, Y, Y, Y] }, s: [[3, 5], '0f3', '1f5'], x: 'move' },
    six3Back: { o: { s: [6, '0f6', 6, '0f6', 6], x: 'void', no: 'back' }, r: { six3Back: true }, t: { 0: [10, Y, Y, Y], 1: [30, Y, Y, Y] }, s: [6, '0f6', 6, '0f6', 6], x: 'back' },
    killToEnter: { o: { s: [5, '0f5'], x: 'move' }, r: { killToEnter: true }, t: { 0: [48, Y, Y, Y], 1: [10, Y, Y, Y] }, s: [5, '0f5'], n: 'nLap', x: 'move' },
    mustKill: { o: { s: [4, '1f4'], no: 'kill' }, r: { mustKill: true }, t: { 0: [10, 30, Y, Y], 1: [1, Y, Y, Y] }, s: [4, '0f4'], n: 'nMust', x: 'kill' },
    back: { o: { s: [3, '0f3'], no: 'kill' }, r: { back: true }, t: { 0: [18, Y, Y, Y], 1: [2, Y, Y, Y] }, s: [3, '0b3'], x: 'kill' },
    kill2: { o: { s: [4, '0f4', 3, '0f3'], x: 'kill' }, r: { kill2: true }, t: { 0: [10, Y, Y, Y], 1: [1, Y, Y, Y] }, s: [4, '0f4', 3, '0f3', 5, '0f5'], n: 'nTwice', x: 'kill' },
    revenge: { o: { s: [4, '0f4', 3, '0f3'], x: 'kill', no: 'revenge' }, r: { revenge: true }, t: { 0: [10, Y, Y, Y], 1: [1, 20, Y, Y] }, s: [4, '0f4', 3, '1f3'], x: 'revenge' },
    startKill: { o: { s: [6, '0f6'], no: 'kill' }, r: { startKill: true }, t: { 0: [Y, Y, Y, Y], 1: [39, Y, Y, Y] }, s: [6, '0f6'], x: 'kill' },
    noStar: { o: { s: [3, '0f3'], no: 'kill' }, r: { noStar: true }, t: { 0: [18, Y, Y, Y], 1: [8, Y, Y, Y] }, s: [3, '0f3'], n: 'nStar', x: 'kill' },
    block: { o: { s: [5, '0f5'], x: 'move' }, r: { block: true }, t: { 0: [10, Y, Y, Y], 1: [1, 1, Y, Y] }, s: [5], n: 'nBlock', x: 'nomove' },
    pair: { o: { s: [4, '0f4'], x: 'move' }, r: { pair: true }, t: { 0: [10, 10, Y, Y], 1: [30, Y, Y, Y] }, s: [4, '0p4'], x: 'move' },
    pairKill: { o: { r: { block: true }, s: [4], x: 'nomove' }, r: { pairKill: true }, t: { 0: [12, 12, Y, Y], 1: [1, 1, Y, Y] }, s: [4, '0p4'], x: 'kill' },
    magic: { o: { s: [3, '0f3'], no: 'jump' }, r: { magic: true }, t: { 0: [1, Y, Y, Y], 1: [3, Y, Y, Y] }, s: [3, '0f3', 3, '0f3', 3, '0f3'], x: 'jump' },
    over: { o: { s: [5], x: 'nomove' }, r: { over: true }, t: { 0: [54, Y, Y, Y], 1: [30, Y, Y, Y] }, s: [5, '0f5'], n: 'nOver', x: 'home' },
    bounce: { o: { s: [5], x: 'nomove' }, r: { bounce: true }, t: { 0: [54, Y, Y, Y], 1: [30, Y, Y, Y] }, s: [5, '0f5'], n: 'nBounce', no: 'home' },
    quick: { o: { s: [2, '0f2'], x: 'home', no: 'rank' }, r: { quick: true }, t: { 0: [54, 20, Y, Y], 1: [30, Y, Y, Y] }, s: [2, '0f2'], x: 'rank' },
    team: { o: { s: [4, '0f4'], x: 'kill' }, r: { team: true }, p: [0, 1, 2, 3], t: { 0: [10, Y, Y, Y], 1: [20, Y, Y, Y], 2: [40, Y, Y, Y], 3: [12, Y, Y, Y] }, s: [4, '0f4'], n: 'nShare', no: 'kill' },
    turn15: { o: { s: [] }, r: { turn15: true }, t: { 0: [10, Y, Y, Y], 1: [20, Y, Y, Y] }, s: ['pass'], x: 'skip' },
    mins: { o: { s: [] }, r: { mins: 5 }, t: { 0: [30, H, Y, Y], 1: [20, Y, Y, Y] }, s: ['time'], x: 'time' }
  };
  const BASE = ['b0', 'b1', 'b2', 'b3', 'b4', 'b5'];
  function setup(L, k, plain) {
    const d = D[k], st = L.create((d.p || [0, 1]).map(s => ({ seat: s, name: '', type: 'human' })), (plain ? d.o.r : d.r) || {});
    for (const s in d.t) st.tokens[s] = d.t[s].slice();
    return st;
  }
  const step = (L, st, x) => x === 'pass' ? L.pass(st) : x === 'time' ? L.timeUp(st) : typeof x === 'string' ? L.move(st, x) : L.roll(st, x);
  const api = { D, BASE, setup, step };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Demos = api;
})(this);
