/* JK Ludo opening scene. It starts on the very picture that Android's own splash leaves behind
   (white tile, 120 px, middle of a #0B5A62 screen) and ends by turning that tile into the home screen.
   Everything moves with transform and opacity on one shared clock, so it can pause, skip and be filmed. */
'use strict';
const Splash = (() => {
  const TERMS = 3;                        // raise this when the terms change: people are asked again
  const D = document, still = () => matchMedia('(prefers-reduced-motion:reduce)').matches;
  const ART = {                           // the icon, in its own 512 square; never redrawn, only split in two layers
    dice: '<rect x="262" y="256" width="148" height="148" rx="34" fill="#F5A524"/><circle cx="372" cy="294" r="15" fill="#fff"/><circle cx="372" cy="366" r="15" fill="#fff"/><circle cx="336" cy="330" r="15" fill="#fff"/>',
    pawn: '<path d="M178 210h52l42 150H136z" fill="#0E7C86" stroke="#0E7C86" stroke-width="16" stroke-linejoin="round"/><circle cx="204" cy="168" r="66" fill="#C8321A"/><rect x="102" y="348" width="204" height="56" rx="28" fill="#26324A"/>'
  };
  const bag = '<svg class="bag" viewBox="0 0 108 108" aria-hidden="true"><rect width="108" height="108" rx="26" fill="#fff"/><g fill="none" stroke-linecap="round" stroke-linejoin="round" transform="translate(54 54) scale(1.42) translate(-54 -52.500)"><path d="M44 43V38a10 10 0 0120 0v5" stroke="#F5A524" stroke-width="4.500"/><path d="M34 42h40l3 31a4 4 0 01-4 4H35a4 4 0 01-4-4z" fill="#C8321A"/><path d="M49 50v13a5 5 0 01-10 0M57 50v18M68 50L57 60M61 57l8 11" stroke="#fff" stroke-width="4.500"/></g></svg>';
  let P = 'M'; for (let i = 0; i < 96; i++) { const q = i * Math.PI / 48, r = 10 + .9 * Math.cos(8 * q); P += (i ? 'L' : '') + (r * Math.cos(q)).toFixed(2) + ' ' + (r * Math.sin(q)).toFixed(2); }
  const tick = `<svg class="tick" viewBox="-11.5 -11.5 23 23" aria-label="Verified"><path d="${P}Z" fill="#2E8BFF"/><path d="M-4.200 .3L-1.200 3.300L4.400-3" fill="none" stroke="#fff" stroke-width="2.300" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
  const die = n => `<svg viewBox="0 0 40 40"><rect width="40" height="40" rx="9" fill="#fff"/><g fill="#0B5A62">${{ 1: [[20, 20]], 2: [[12, 12], [28, 28]], 3: [[11, 11], [20, 20], [29, 29]], 4: [[12, 12], [28, 12], [12, 28], [28, 28]], 5: [[11, 11], [29, 11], [20, 20], [11, 29], [29, 29]], 6: [[12, 10], [28, 10], [12, 20], [28, 20], [12, 30], [28, 30]] }[n].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="3.600"/>`).join('')}</g></svg>`;
  const DICE = [[8, 9, 46, 3, 16], [80, 5, 34, 5, -22], [88, 27, 52, 2, 28], [3, 34, 38, 6, -14], [84, 60, 36, 1, 12], [6, 66, 50, 4, 24], [30, 80, 30, 5, -30], [70, 84, 44, 3, 18]];
  let root, anims = [], held = [], state = '', opt;
  const html = D.documentElement;

  const el = s => root.querySelector(s);
  const mv = (e, frames, o) => { const a = e.animate(frames, Object.assign({ fill: 'both', easing: 'linear' }, o)); anims.push(a); return a; };

  /** Where things go on this screen. The tile always starts dead centre, like Android's splash. */
  function measure() {
    const W = innerWidth, H = innerHeight, side = W > H * 1.15 && H < 560;
    root.classList.toggle('side', side);     // low and wide: board on the left, words on the right
    if (side) { const size = Math.min(H - 44, W * .42); return { W, H, size, q: Math.max(.8, Math.min(1.8, size / 330)), dx: -Math.round(W * .25), dy: 0 }; }
    const foot = el('.foot').offsetHeight, top = el('.name').offsetTop + el('.name').offsetHeight;
    const wide = W > H * 1.15, room = H - foot - top - 28;
    const size = Math.max(150, Math.min(W * (wide ? .5 : .8), room, 640));
    const mid = top + 14 + room / 2, cy = Math.max(top + 14 + size / 2, Math.min(H - foot - 14 - size / 2, foot > H * .3 ? mid : H / 2));
    return { W, H, size, q: Math.max(1, Math.min(1.8, size / 330)), dx: 0, dy: Math.round(cy - H / 2) };
  }

  function build(first) {
    root = D.createElement('div'); root.id = 'sp'; root.className = first ? 'first' : '';
    root.innerHTML = `<div class="back"><div class="fl">${DICE.map(([x, y, s, n, r]) => `<i style="left:${x}%;top:${y}%;width:${s}px;height:${s}px;--r:${r}deg">${die(n)}</i>`).join('')}</div><div class="shade"></div></div>
<h1 class="name">JK Ludo</h1>
<div class="stage"><div class="tile"><div class="bd">${boardArt()}</div></div><div class="pc"><svg class="d" viewBox="0 0 512 512">${rim(ART.dice)}${ART.dice}</svg><svg class="p" viewBox="0 0 512 512">${rim(ART.pawn)}${ART.pawn}</svg></div></div>
<div class="foot">${first ? `<div class="ask"><p>${opt.words.agree}</p><button class="btn" id="spgo">${opt.words.go}</button></div>` : ''}
<small>from</small><div class="brand">${bag}<b>JK Store</b>${tick}</div><div class="links"><button data-l="terms">${opt.words.terms}</button><span>&bull;</span><button data-l="privacy">${opt.words.privacy}</button></div></div>`;
    D.body.append(root);
  }
  let boardArt = () => '';
  /** A white edge behind the pieces: unseen on the white tile, and keeps them clear of the board's colours. */
  const rim = a => `<g stroke="#fff" stroke-width="26" stroke-linejoin="round">${a.replace(/ stroke="[^"]*"| stroke-width="[^"]*"| stroke-linejoin="[^"]*"/g, '').replace(/fill="[^"]*"/g, 'fill="#fff"').replace('<path ', '<path stroke-width="42" ')}</g>`;

  function play() {
    const m = measure(), k = m.size / 120, up = `translate(${m.dx}px,${m.dy}px)`, soft = 'cubic-bezier(.2,.8,.2,1)', pop = 'cubic-bezier(.3,1.500,.5,1)';
    root.style.setProperty('--size', m.size + 'px');
    // the tile turns once and grows into the board's frame; the board opens inside it
    mv(el('.stage'), [{ transform: 'none' }, { transform: up }], { delay: 160, duration: 560, easing: soft });
    mv(el('.tile'), [{ transform: `scale(${1 / k})` }, { transform: 'scale(1.040)', offset: .82 }, { transform: 'scale(1)' }], { delay: 160, duration: 640, easing: 'cubic-bezier(.3,.7,.3,1)' });
    mv(el('.tile'), [{ borderRadius: 27 * k + 'px' }, { borderRadius: '20px' }], { delay: 160, duration: 480 });
    mv(el('.bd'), [{ transform: 'rotate(-270deg) scale(0)' }, { transform: 'rotate(-34deg) scale(.72)', offset: .55 }, { transform: 'rotate(-8deg) scale(.88)', offset: .76 }, { transform: 'rotate(0) scale(1)' }], { delay: 200, duration: 700 });
    // token and dice jump up while the board opens and land on its centre
    const hop = (e, d, h, r, s) => { mv(e, [{ transform: 'none', easing: 'cubic-bezier(.2,.6,.4,1)' }, { transform: `translateY(${-h}px) rotate(${r * .55}deg) scale(1.120)`, offset: .48, easing: 'cubic-bezier(.6,0,.8,.5)' }, { transform: `translateY(0) rotate(${r}deg) scale(1)`, offset: .82, easing: 'ease-out' }, { transform: `translateY(0) rotate(${r}deg) scale(${s},${2 - s})`, offset: .9, easing: 'ease-in-out' }, { transform: `rotate(${r}deg)` }], { delay: d, duration: 760 }); };
    hop(el('.pc .p'), 200, 96, 0, 1.1); hop(el('.pc .d'), 290, 74, 360, 1.08);
    mv(el('.pc'), [{ transform: 'none' }, { transform: `scale(${m.q})` }], { delay: 200, duration: 620, easing: soft });
    mv(el('.pc'), [{ filter: 'drop-shadow(0 0 0 #0000)' }, { filter: 'drop-shadow(0 5px 5px #0006)' }], { delay: 160, duration: 300 });
    mv(el('.name'), [{ transform: 'translateY(26px) scale(.9)', opacity: 0 }, { transform: 'none', opacity: 1 }], { delay: 330, duration: 420, easing: pop });
    mv(el('.foot'), [{ transform: 'translateY(22px)', opacity: 0 }, { transform: 'none', opacity: 1 }], { delay: 420, duration: 380, easing: soft });
    mv(el('.tick'), [{ transform: 'scale(0) rotate(-90deg)' }, { transform: 'none' }], { delay: 760, duration: 380, easing: pop });
    mv(el('.fl'), [{ opacity: 0 }, { opacity: 1 }], { delay: 60, duration: 500 });
    mv(el('.shade'), [{ opacity: 0 }, { opacity: 1 }], { delay: 60, duration: 500 });
    root.querySelectorAll('.fl i').forEach((e, i) => mv(e, [{ transform: `translateY(${i % 2 ? 14 : -14}px) rotate(var(--r))` }, { transform: `translateY(${i % 2 ? -14 : 14}px) rotate(calc(var(--r) * -1))` }], { duration: 6500, iterations: Infinity, direction: 'alternate', easing: 'ease-in-out' }));
  }

  /** The pieces go back, the tile closes and then opens as a window on the home screen. */
  function leave() {
    if (state === 'out' || state === 'gone') return; state = 'out';
    if (still()) return finish();
    const m = measure(), k = m.size / 120, win = [D.getElementById('bg'), D.getElementById('app')], soft = 'cubic-bezier(.4,0,.2,1)';
    // from wherever everything is now, so that a tap half way through does not make it jump
    anims.forEach(a => { if (a.playState === 'running') a.pause(); });
    ['.name', '.foot'].forEach(s => mv(el(s), [{ opacity: 0 }], { duration: 200 }));
    mv(el('.bd'), [{ transform: 'rotate(170deg) scale(0)' }], { duration: 330, easing: soft });
    mv(el('.tile'), [{ transform: `scale(${1 / k})` }], { duration: 340, easing: soft });
    mv(el('.tile'), [{ borderRadius: 27 * k + 'px' }], { duration: 340 });
    mv(el('.pc'), [{ transform: 'none', filter: 'drop-shadow(0 0 0 #0000)' }], { duration: 330, easing: soft });
    mv(el('.stage'), [{ transform: 'none' }], { duration: 340, easing: soft });
    mv(el('.pc .p'), [{ transform: 'translateY(-34px)', offset: .5 }, { transform: 'none' }], { duration: 340 });
    mv(el('.pc .d'), [{ transform: 'translateY(-22px) rotate(-90deg)', offset: .5 }, { transform: 'none' }], { duration: 340 });
    // now the tile is the icon again: it grows into the home screen
    const cx = m.W / 2, cy = m.H / 2, sh = (h, r) => `inset(${cy - h}px ${cx - h}px round ${r}px)`;
    win.forEach(e => { e.style.zIndex = 5; }); later(330, () => html.classList.remove('sp-on'));
    win.forEach(e => mv(e, [{ clipPath: sh(60, 27), opacity: 0 }, { clipPath: sh(60, 27), opacity: 1, offset: .16 }, { clipPath: `inset(0px 0px round 0px)`, opacity: 1 }], { delay: 340, duration: 430, easing: 'cubic-bezier(.45,0,.2,1)' }));
    later(790, finish);
  }
  function later(ms, f) { const a = root.animate([{}, {}], { duration: ms }); a.onfinish = f; anims.push(a); }
  function finish() { if (state === 'gone') return; state = 'gone'; anims.forEach(a => { a.onfinish = null; a.cancel(); }); anims = []; html.classList.remove('sp-on'); removeEventListener('resize', fit); ['bg', 'app'].forEach(i => { D.getElementById(i).style.zIndex = ''; }); root.remove(); opt.done && opt.done(); }

  function pause() { if (state !== 'in') return; state = 'held'; held = anims.filter(a => a.playState === 'running'); held.forEach(a => a.pause()); }
  function resume() { if (state !== 'held') return; state = 'in'; held.forEach(a => a.play()); held = []; }

  /** The screen changed size: lay the same moment out again. */
  function fit() {
    if (state !== 'in' && state !== 'held') return;
    const was = state, now = clock ? clock.currentTime || 0 : 0; state = 'in';
    anims.forEach(a => { a.onfinish = null; a.cancel(); }); anims = []; scene(now); if (was === 'held') pause();
  }
  let clock = null;
  function scene(at) {
    if (still()) { root.classList.add('still'); const m = measure(); root.style.setProperty('--size', m.size + 'px'); el('.stage').style.transform = `translate(${m.dx}px,${m.dy}px)`; el('.pc').style.transform = `scale(${m.q})`; }
    else play();
    clock = root.animate([{}, {}], { duration: 36e5 }); anims.push(clock);
    if (!opt.first) later(2000, leave);
    if (at) anims.forEach(a => { a.currentTime = at; });
  }

  function start(o) {
    opt = o; boardArt = o.board; build(o.first); state = 'in';
    root.addEventListener('click', e => {
      if (state !== 'in') return;
      const l = e.target.closest('[data-l]'); if (l) { pause(); o.link(l.dataset.l, resume); return; }
      if (e.target.closest('#spgo')) { o.accept(TERMS); leave(); } else if (!o.first) leave();
    });
    addEventListener('resize', fit);
    html.classList.add('sp-on'); html.classList.remove('boot');
    // laid out and frozen on its first picture, the tile alone, until that has been painted and the letters are ready
    scene(0); anims.forEach(a => a.pause());
    let went = false; const go = () => requestAnimationFrame(() => requestAnimationFrame(() => {
      if (went || state === 'gone') return; went = true; o.begin && o.begin();
      if (state === 'held') held = anims.slice(); else anims.forEach(a => a.play());
    }));
    const f = D.fonts; f && f.load ? Promise.all(['800', '700', '500'].map(w => f.load(w + ' 20px Baloo'))).then(go, go) : go(); setTimeout(go, 700);
  }
  return { TERMS, start, pause, resume, leave, get anims() { return anims; }, get state() { return state; }, get on() { return state === 'in' || state === 'held' || state === 'out'; } };
})();
