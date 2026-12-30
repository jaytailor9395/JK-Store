/* Player pictures, drawn here from simple shapes: 60 in five groups, 8 colours behind them, 4 frames, and robots for the computer.
   A choice is kept and sent as three small numbers, "picture.colour.frame". */
(function (root) {
  'use strict';
  const BG = ['#ffd27a', '#ff9e8a', '#9fd8f5', '#a9e3b0', '#d9b8f0', '#ffc2d8', '#f3e7c9', '#7fc9c4'];
  const c = (x, y, r, f, e) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${f}"${e || ''}/>`, el = (x, y, a, b, f, e) => `<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${f}"${e || ''}/>`;
  const p = (d, f, e) => `<path d="${d}" fill="${f || 'none'}"${e || ''}/>`, ln = (d, s, w) => `<path d="${d}" fill="none" stroke="${s}" stroke-width="${w || 2}" stroke-linecap="round" stroke-linejoin="round"/>`;
  const INK = '#2b1d1a';
  const eyes = (y, dx, r) => c(32 - (dx || 6), y || 32, r || 1.9, INK) + c(32 + (dx || 6), y || 32, r || 1.9, INK);
  const smile = (y, w) => ln(`M${32 - (w || 5)} ${y || 38}q${w || 5} ${(w || 5) * .9} ${(w || 5) * 2} 0`, INK, 2);
  /* people */
  const HAIR = {
    short: h => p('M17 31c-3-16 6-22 15-22s19 5 15 22c-2-6-4-9-8-11-6 3-13 3-18 1-2 3-3 6-4 10z', h),
    side: h => p('M17 31c-3-17 7-23 17-22 9 1 16 7 13 22-1-5-3-8-5-10-9 1-15-1-19-5 0 6-4 9-6 15z', h),
    curl: h => [[20, 21, 6], [26, 15, 6.500], [33, 13, 7], [40, 16, 6.500], [45, 22, 6], [18, 27, 4.500], [47, 28, 4.500]].map(q => c(q[0], q[1], q[2], h)).join(''),
    part: h => p('M17 33c-3-17 6-24 15-24s18 7 15 24c-2-8-7-13-15-17-8 4-13 9-15 17z', h),
    bald: () => ''
  };
  const LONG = { long: h => p('M13 56V29C13 15 21 8 32 8s19 7 19 21v27z', h), bun: h => c(32, 8.500, 6.500, h), pony: h => p('M43 16c12-2 13 14 9 26-1-9-4-14-9-17z', h), braid: h => [[48, 34, 4], [49, 41, 3.800], [49, 48, 3.500], [48, 54, 3]].map(q => c(q[0], q[1], q[2], h)).join('') + c(49, 45, 1.900, '#e2342d') };
  function man(skin, hair, shirt, top, back, more) {
    return (back ? LONG[back](hair) : '') + p('M9 66c0-13 9-18 23-18s23 5 23 18z', shirt) + p('M26 40h12v9c0 3-3 5-6 5s-6-2-6-5z', skin) + p('M26 45c3 3 9 3 12 0v3c-3 3-9 3-12 0z', '#0002')
      + c(17.500, 32, 3.300, skin) + c(46.500, 32, 3.300, skin) + el(32, 30.500, 14.500, 15.500, skin) + HAIR[top](hair) + eyes(32) + smile() + el(23, 37, 2.600, 1.700, '#ff6b5a55') + el(41, 37, 2.600, 1.700, '#ff6b5a55') + (more || '');
  }
  const glasses = f => `<g fill="#ffffff55" stroke="${f}" stroke-width="1.800"><circle cx="26" cy="32" r="4.800"/><circle cx="38" cy="32" r="4.800"/><path d="M30.800 32h2.400M21 31l-4-1M43 31l4-1"/></g>`;
  const mous = f => p('M32 37c-3-2.500-7-1-9 1.500 3 1.500 7 1 9-.5 2 1.500 6 2 9 .5-2-2.500-6-4-9-1.500z', f);
  const beard = f => p('M17.500 32c0 13 6 17 14.500 17s14.500-4 14.500-17c-2 5-5 6-8 5.500-4-1.500-9-1.500-13 0-3 .5-6-.5-8-5.500z', f) + smile(41, 3.500);
  const turban = (a, b) => p('M14 28c-3-15 7-22 18-22s21 7 18 22c-5-5-11-8-18-8s-13 3-18 8z', a) + ln('M16 23c8-9 22-12 31-3M19 15c8-4 18-4 25 0M32 6c-3 5-3 9 0 13', b, 1.700) + c(32, 17, 2.400, '#ffd34d');
  const cap = (a, b) => p('M16 26c-1-12 7-18 16-18s17 6 16 18z', a) + p('M15 25c10-3 24-3 34 0 4 1 7 3 7 5-14-4-28-4-41-1z', b);
  const crown = p('M18 17l2-12 7 7 5-9 5 9 7-7 2 12z', '#ffc93c', ' stroke="#b87608" stroke-width="1.200" stroke-linejoin="round"') + c(32, 13, 1.800, '#e2342d') + c(24, 14, 1.300, '#2572cf') + c(40, 14, 1.300, '#1c9b55');
  const phones = p('M15 33V29C15 16 22 8 32 8s17 8 17 21v4h-3v-4c0-11-6-18-14-18s-14 7-14 18v4z', '#26324a') + `<rect x="12" y="29" width="7" height="11" rx="3.500" fill="#dc2f38"/><rect x="45" y="29" width="7" height="11" rx="3.500" fill="#dc2f38"/>`;
  const S = ['#f3c9a0', '#dfa776', '#c68550', '#9a5d34'];
  const ears = (f, g, x, y, r) => c(32 - x, y, r, f) + c(32 + x, y, r, f) + c(32 - x, y, r * .55, g) + c(32 + x, y, r * .55, g);
  const nose = (y, f) => p(`M28.500 ${y}h7l-3.500 3.500z`, f || INK, ` stroke="${f || INK}" stroke-width="1.500" stroke-linejoin="round"`) + ln(`M32 ${y + 3.500}v2.500M27 ${y + 7}q3 1.500 5-1 2 2.500 5 1`, INK, 1.700);
  const ART = [
    () => man(S[1], '#241a17', '#2572cf', 'short'),
    () => man(S[0], '#2b1a14', '#d6336c', 'part', 'long', c(32, 24, 1.500, '#d6202a')),
    () => man(S[2], '#1d1614', '#1c9b55', 'curl', '', ''),
    () => man(S[1], '#1d1614', '#f08c1a', 'part', 'braid', c(32, 24, 1.400, '#d6202a') + c(17.500, 37, 1.500, '#ffc93c') + c(46.500, 37, 1.500, '#ffc93c')),
    () => man(S[1], '#e9e5df', '#7a5a3a', 'side', '', glasses('#5b4636') + mous('#e9e5df')),
    () => man(S[0], '#d8d2cb', '#8a4bc4', 'part', 'bun', glasses('#8a2350')),
    () => man(S[1], '#2a1d18', '#fff1d6', 'bald', '', beard('#2a1d18') + turban('#e8590c', '#a83c05')),
    () => man(S[2], '#1d1614', '#dc2f38', 'bald', '', cap('#2572cf', '#174f96')),
    () => man(S[0], '#8a4a20', '#0e8f9c', 'side', 'pony', ''),
    () => man(S[3], '#15100e', '#f3b417', 'short', '', phones),
    () => man(S[1], '#2b1a14', '#8f141c', 'short', '', mous('#2b1a14') + crown),
    () => man(S[2], '#1d1614', '#e85c9b', 'curl', 'bun', c(17.500, 38, 2, '#ffc93c') + c(46.500, 38, 2, '#ffc93c')),
    /* animals */
    () => ears('#f08c1a', '#ffe3b8', 14, 17, 6.500) + c(32, 34, 19, '#f79a24') + el(32, 42, 11, 8.500, '#fff1d6') + ln('M32 16v7M26 17l2 5M38 17l-2 5M14 31h6M15 38h6M50 31h-6M49 38h-6', INK, 2.600) + eyes(32, 7.500, 2.400) + nose(37),
    () => [...Array(14)].map((_, i) => c(32 + 18 * Math.cos(i * .4488), 34 + 18 * Math.sin(i * .4488), 7, i % 2 ? '#a8501a' : '#c0621f')).join('') + c(32, 34, 16.500, '#f9c05a') + el(32, 41, 8.500, 6.500, '#ffe9bd') + eyes(31, 6.500, 2.200) + nose(36),
    () => el(12, 30, 11, 14, '#7f93a8') + el(52, 30, 11, 14, '#7f93a8') + el(12, 31, 7, 9.500, '#f0b6bd') + el(52, 31, 7, 9.500, '#f0b6bd') + el(32, 30, 16, 17, '#94a8bd') + p('M26 36c0 10 1 16 1 20 0 5 10 5 11 0 .4-2-3-2.500-3.500-.5-.5 1.500-2 1-2-1 0-5 6.500-9 6.500-18.500z', '#94a8bd') + ln('M27.500 45h6M28 50h4.500', '#6f8399', 1.600) + eyes(29, 7.500, 2.200) + p('M32 14l3 5-3 5-3-5z', '#ffc93c'),
    () => [...Array(9)].map((_, i) => { const a = Math.PI * (1 + i / 8), x = 32 + 24 * Math.cos(a), y = 40 + 27 * Math.sin(a); return ln(`M32 42L${x.toFixed(1)} ${y.toFixed(1)}`, '#1c9b55', 3) + c(x.toFixed(1), y.toFixed(1), 5.500, '#1c9b55') + c(x.toFixed(1), y.toFixed(1), 3.400, '#f3b417') + c(x.toFixed(1), y.toFixed(1), 1.900, '#1a4f9c'); }).join('') + p('M22 64c0-14 4-17 6-24h8c2 7 6 10 6 24z', '#1a63b8') + c(32, 34, 9, '#2572cf') + ln('M32 25v-6M29 25.500l-2.500-5M35 25.500l2.500-5', '#174f96', 1.700) + c(32, 18, 1.700, '#f3b417') + c(26.300, 20, 1.600, '#f3b417') + c(37.700, 20, 1.600, '#f3b417') + eyes(33, 3.800, 1.700) + p('M29.500 36.500h5L32 41z', '#ffb52e'),
    () => ears('#23232b', '#23232b', 14.500, 18, 7.500) + c(32, 35, 19, '#fff') + `<g fill="#23232b"><ellipse cx="24" cy="33" rx="5" ry="6.500" transform="rotate(28 24 33)"/><ellipse cx="40" cy="33" rx="5" ry="6.500" transform="rotate(-28 40 33)"/></g>` + c(25, 33, 2, '#fff') + c(39, 33, 2, '#fff') + nose(39),
    () => p('M13 9l15 12-15 11zM51 9L36 21l15 11z', '#e8661a') + p('M16 15l8 7-8 5zM48 15l-8 7 8 5z', '#3a2018') + p('M12 29c4-11 12-13 20-13s16 2 20 13c-3 14-11 25-20 25S15 43 12 29z', '#f27b28') + p('M12 29c8 0 14 6 20 25C23 54 15 43 12 29zM52 29c-8 0-14 6-20 25 9 0 17-11 20-25z', '#fff4e6') + eyes(33, 8, 2.200) + c(32, 49, 3, INK),
    () => p('M14 8l14 11-14 14zM50 8L36 19l14 14z', '#8c8f9c') + p('M17 14l7 6-7 7zM47 14l-7 6 7 7z', '#f4b3bd') + c(32, 35, 18.500, '#a7abb8') + ln('M32 17v6M27 18l1 4M37 18l-1 4', '#6d7080', 2.200) + `<g fill="#b7e36a"><ellipse cx="24.500" cy="33" rx="4" ry="4.500"/><ellipse cx="39.500" cy="33" rx="4" ry="4.500"/></g>` + el(24.500, 33, 1.300, 4, INK) + el(39.500, 33, 1.300, 4, INK) + nose(39, '#e58591') + ln('M10 37l9 1.500M10 43l9-1M54 37l-9 1.500M54 43l-9-1', '#5f6271', 1.300),
    () => c(32, 33, 18, '#d99a55') + el(32, 42, 10, 9, '#fff1d6') + `<g fill="#7d4a21"><ellipse cx="13.500" cy="32" rx="6" ry="13" transform="rotate(12 13.500 32)"/><ellipse cx="50.500" cy="32" rx="6" ry="13" transform="rotate(-12 50.500 32)"/></g>` + eyes(31, 7, 2.300) + el(32, 38, 4, 2.900, INK) + ln('M32 41v3M27 45q5 4 10 0', INK, 1.800) + p('M29.500 47h5v4a2.500 2.500 0 01-5 0z', '#ff7d86'),
    () => ears('#8a5530', '#f0c79a', 18, 32, 7) + c(32, 32, 18, '#8a5530') + p('M32 23c4-4 13-3 13 6 0 4-2 5-2 9 0 6-5 11-11 11s-11-5-11-11c0-4-2-5-2-9 0-9 9-10 13-6z', '#f0c79a') + eyes(30, 6, 2.200) + ln('M30.500 36v.1M33.500 36v.1', INK, 1.800) + smile(41, 6),
    () => p('M15 12l9 7h16l9-7c2 10 2 14 2 22 0 14-8 21-19 21s-19-7-19-21c0-8 0-12 2-22z', '#7d5a3c') + c(24, 30, 8.500, '#fff1d6') + c(40, 30, 8.500, '#fff1d6') + c(24, 30, 4.300, INK) + c(40, 30, 4.300, INK) + c(25.500, 28.500, 1.400, '#fff') + c(41.500, 28.500, 1.400, '#fff') + p('M28.500 34h7L32 41z', '#ffb52e') + ln('M24 47q2 2 4 0 2 2 4 0 2 2 4 0 2 2 4 0', '#d9b48c', 1.800),
    () => el(23, 15, 5.500, 14, '#f7f3ef') + el(41, 15, 5.500, 14, '#f7f3ef') + el(23, 16, 2.700, 10, '#f7a9b8') + el(41, 16, 2.700, 10, '#f7a9b8') + c(32, 38, 17, '#fff') + eyes(36, 6.500, 2.300) + nose(41, '#f07f95') + el(21.500, 42, 3, 2, '#f7a9b888') + el(42.500, 42, 3, 2, '#f7a9b888') + `<rect x="29.500" y="48.500" width="5" height="4.500" rx="1" fill="#fff" stroke="#c9bdb5" stroke-width=".9"/>`,
    () => p('M14 66c-2-28 4-48 20-48 13 0 18 11 17 22-1 12-6 16-6 26z', '#23a455') + p('M39 66c0-9 3-16 7-21 5 6 5 14 3 21z', '#1a7f41') + c(33, 32, 7.500, '#fff') + c(34.500, 32, 3, INK) + c(35.700, 30.800, 1, '#fff') + p('M43 27c9 0 13 6 11 14-1 3-3 4-4 6-3-3-7-5-10-6 2-4 3-9 3-14z', '#e23a2e') + ln('M25 19c0-5 3-9 7-10M31 17.500c1-4 4-6 7-7', '#f3b417', 2.800) + p('M14 60c5-6 14-7 22-3l-1 9H14z', '#f3b417'),
    /* 24..33 family and work */
    () => man(S[2], '#cfcac4', '#26324a', 'side', '', glasses('#26324a') + mous('#cfcac4') + beard('#d8d3cc')),
    () => man(S[0], '#1d1614', '#0e7c86', 'part', 'long', glasses('#7a3fc4')),
    () => man(S[1], '#241a17', '#ffffff', 'short', '', p('M18 22c0-9 6-15 14-15s14 6 14 15z', '#fff') + p('M29 12h6M32 9v6', 'none', ' stroke="#dc2f38" stroke-width="2.600"')),
    () => man(S[3], '#15100e', '#7a5b2e', 'short', '', p('M15 24c1-11 8-17 17-17s16 6 17 17c-11-4-23-4-34 0z', '#6b7a2e') + p('M12 25c13-6 27-6 40 0l-3 3c-11-4-23-4-34 0z', '#4c5a1e')),
    () => man(S[1], '#241a17', '#f0f4f8', 'bald', '', p('M15 21c-4-9 4-16 10-13 3-5 12-5 14 0 7-3 13 5 9 13z', '#fff', ' stroke="#cfd6de" stroke-width="1.200"') + `<rect x="16" y="20" width="32" height="6" rx="2" fill="#eef2f6" stroke="#cfd6de"/>` + mous('#241a17')),
    () => man(S[2], '#241a17', '#c8321a', 'short', '', p('M15 25c0-12 7-18 17-18s17 6 17 18z', '#dc2f38') + p('M12 26h40v4H12z', '#a81c22') + `<path d="M32 9l2.500 5.500h-5z" fill="#ffd34d"/>`),
    () => man(S[0], '#241a17', '#26324a', 'side', '', p('M27 50h10l-5 16z', '#fff') + p('M30.500 52h3l1.500 9-3 4-3-4z', '#dc2f38')),
    () => man(S[1], '#5b2d16', '#ff9e5e', 'curl', 'long', p('M20 20c6-4 18-4 24 0l-1 4c-7-3-15-3-22 0z', '#ff5c8a') + c(43, 19, 3.500, '#ffd34d')),
    () => man(S[0], '#7a4a22', '#ffd34d', 'short', '', `<g fill="#0000" stroke="#c9774a" stroke-width="1.200"><path d="M22 36h.1M25 38h.1M39 38h.1M42 36h.1" stroke-linecap="round" stroke-width="1.800"/></g>`),
    () => man(S[2], '#1d1614', '#1c9b55', 'part', 'bun', c(32, 24, 1.500, '#d6202a') + p('M9 66c2-14 10-18 23-18-8 5-12 10-13 18z', '#f3b417')),
    /* 34..41 festivals */
    () => man(S[1], '#241a17', '#fff6df', 'bald', '', turban('#d6336c', '#8f1445') + p('M40 8c4-6 9-6 10-2-3 0-5 3-6 7z', '#ffd34d') + mous('#241a17')),
    () => man(S[0], '#241a17', '#c2185b', 'part', 'long', p('M13 30C12 14 20 6 32 6s20 8 19 24c-3-10-9-16-19-16s-16 6-19 16z', '#e91e63') + ln('M14 28c2-9 8-15 18-15s16 6 18 15', '#ffd34d', 2) + c(32, 24, 1.700, '#d6202a') + ln('M32 13v6', '#ffd34d', 1.800)),
    () => man(S[1], '#241a17', '#ffffff', 'short', '', `<g opacity=".85"><circle cx="22" cy="34" r="4" fill="#ff3d8b"/><circle cx="42" cy="28" r="4.500" fill="#35c3ff"/><circle cx="36" cy="42" r="3" fill="#ffd21f"/><circle cx="26" cy="22" r="3" fill="#5fd35f"/><circle cx="20" cy="56" r="5" fill="#ff3d8b"/><circle cx="42" cy="58" r="5" fill="#ffd21f"/><circle cx="31" cy="61" r="3.500" fill="#35c3ff"/></g>`),
    () => p('M9 66c0-13 9-18 23-18s23 5 23 18z', '#d8232e') + el(32, 32, 14, 15, '#f3c9a0') + p('M16 34c0 18 8 24 16 24s16-6 16-24c-4 5-9 5-16 5s-12 0-16-5z', '#fff') + p('M15 26C14 12 24 5 38 7c8 1 12 7 12 13-4-2-6-1-8 1l-1 5z', '#d8232e') + `<rect x="13" y="22" width="37" height="7" rx="3.500" fill="#fff"/>` + c(50, 21, 4.500, '#fff') + eyes(33) + c(32, 37, 2.600, '#ff8a70') + smile(42, 3),
    () => man(S[2], '#1d1614', '#1a7f41', 'bald', '', p('M18 24c0-11 6-17 14-17s14 6 14 17z', '#fff') + ln('M18 23c9-3 19-3 28 0M20 17c8-2 16-2 24 0', '#1a7f41', 1.400) + beard('#1d1614')),
    () => man(S[2], '#1d1614', '#8a4bc4', 'bald', '', turban('#f3b417', '#c8321a') + `<rect x="17" y="51" width="30" height="13" rx="6" fill="#c8321a" stroke="#ffd34d" stroke-width="1.600"/>` + ln('M25 51v13M32 51v13M39 51v13', '#ffd34d', 1.400)),
    () => p('M32 4L54 30 32 58 10 30z', '#ff5a4f') + p('M32 4L54 30H10z', '#ffd34d') + ln('M32 4v54M10 30h44', '#7a1f1f', 1.600) + eyes(24, 6, 2.600) + smile(36, 6) + ln('M32 58q-6 4-1 8', '#7a1f1f', 1.800),
    () => c(32, 34, 16, '#ff8a1f') + p('M32 6c6 8 7 13 0 19-7-6-6-11 0-19z', '#ffd34d') + p('M32 12c3 4 3 7 0 10-3-3-3-6 0-10z', '#fff') + p('M10 32c0 14 10 22 22 22s22-8 22-22c-7 5-37 5-44 0z', '#a8501a') + [16, 24, 32, 40, 48].map(x => c(x, 40, 1.800, '#ffd34d')).join('') + eyes(45, 6, 2) + smile(48, 4),
    /* 42..49 sport */
    () => man(S[1], '#241a17', '#1f6fd1', 'bald', '', p('M15 28c-1-14 7-21 17-21s18 7 17 21c-2 0-4-1-5-2H20c-1 1-3 2-5 2z', '#174f96') + p('M12 26h28c3 0 4 3 2 4H12z', '#123d75') + ln('M17 31v12M23 33v11M41 33v11M47 31v12M17 37h6M41 37h6', '#d5dde6', 1.500)),
    () => man(S[2], '#1d1614', '#ffffff', 'short', '', ln('M10 60h44', '#dc2f38', 3) + `<circle cx="50" cy="52" r="9" fill="#fff" stroke="#222" stroke-width="1.400"/><path d="M50 47l4 3-1.500 5h-5L46 50z" fill="#222"/>`),
    () => man(S[0], '#5b2d16', '#8a4bc4', 'part', 'pony', p('M17 21c9-4 21-4 30 0v4c-9-4-21-4-30 0z', '#ffd34d')),
    () => man(S[3], '#15100e', '#e8590c', 'short', '', p('M17 21c9-4 21-4 30 0v5c-9-4-21-4-30 0z', '#fff') + c(51, 53, 9, '#e8762c') + ln('M42 53h18M51 44v18M45 47q5 6 0 12M57 47q-5 6 0 12', '#5b2d16', 1.200)),
    () => man(S[1], '#241a17', '#c8321a', 'short', '', p('M14 27C13 12 21 5 32 5s19 7 18 22l-4 14h-5l3-12H20l3 12h-5z', '#c8321a') + ln('M32 6v14', '#ffd34d', 3)),
    () => man(S[2], '#1d1614', '#101820', 'short', '', p('M14 30C13 13 21 6 32 6s19 7 18 24v9c-4 7-9 10-18 10s-14-3-18-10z', '#e9b21a') + p('M18 27h28c1 9-4 13-14 13S17 36 18 27z', '#1b2a38') + ln('M22 30l5-1', '#fff', 2) + ln('M32 6v18', '#101820', 3)),
    () => man(S[0], '#8a4a20', '#0e8f9c', 'curl', '', p('M15 22c10-5 24-5 34 0v4c-10-4-24-4-34 0z', '#ff5c8a') + ln('M44 60l12-14', '#7a4a1d', 3)),
    () => man(S[1], '#2b1a14', '#7a4bd1', 'part', 'braid', `<path d="M32 50l3 6 6 .8-4.500 4.300 1.200 6.200-5.700-3-5.700 3 1.200-6.200L23 56.800l6-.8z" fill="#ffd34d"/>`),
    /* 50..59 fun */
    () => `<rect x="12" y="15" width="40" height="36" rx="10" fill="#cfd9e6"/><rect x="17" y="22" width="30" height="16" rx="8" fill="#13324a"/>` + c(26, 30, 3.500, '#5ff0ff') + c(38, 30, 3.500, '#5ff0ff') + ln('M26 45h12', '#13324a', 2.600) + ln('M32 15V7', '#8fa0b5', 3) + c(32, 6, 3.500, '#ff5c5c') + p('M16 66c0-9 6-12 16-12s16 3 16 12z', '#9fb0c4'),
    () => p('M32 6C16 6 10 18 12 32c2 13 10 24 20 24s18-11 20-24C54 18 48 6 32 6z', '#8fe06a') + p('M17 28c6-3 12 1 12 9-7 2-12-2-12-9zM47 28c-6-3-12 1-12 9 7 2 12-2 12-9z', INK) + c(21, 31, 1.600, '#fff') + c(43, 31, 1.600, '#fff') + smile(46, 4) + ln('M22 9l-5-6M42 9l5-6', '#5fae3d', 2.500),
    () => p('M13 56V30C13 15 21 7 32 7s19 8 19 23v26l-6.500-5-6 5-6.500-5-6.500 5-6-5z', '#f4f7ff') + el(25, 28, 3.500, 5, INK) + el(39, 28, 3.500, 5, INK) + el(32, 40, 4, 5, INK) + el(19, 36, 3, 2, '#ffb3c4') + el(45, 36, 3, 2, '#ffb3c4'),
    () => man(S[0], '#e9e5df', '#5a2ca0', 'bald', '', p('M14 24L33 0l16 24c-11-5-24-5-35 0z', '#5a2ca0') + p('M33 8l1.500 3 3.300.4-2.400 2.300.6 3.300-3-1.600-3 1.600.6-3.300-2.400-2.300 3.300-.4z', '#ffd34d') + beard('#e9e5df')),
    () => man(S[1], '#241a17', '#ffffff', 'short', '', p('M15 26c0-13 7-19 17-19s17 6 17 19c-11-6-23-6-34 0z', '#d8232e') + p('M13 27c12-6 26-6 38 0l-2 3c-11-5-23-5-34 0z', '#a81c22') + p('M20 27h11c0 7-3 9-6 9s-5-3-5-9z', INK) + ln('M31 27l16-4', INK, 1.800)),
    () => man(S[2], '#1d1614', '#26324a', 'bald', '', p('M15 30C13 13 21 6 32 6s19 7 17 24l-3 4c-9-3-19-3-28 0z', '#26324a') + p('M17 37c10 4 20 4 30 0 0 8-6 13-15 13s-15-5-15-13z', '#26324a') + ln('M48 20l9-4M48 23l8 3', '#dc2f38', 3)),
    () => `<circle cx="32" cy="33" r="20" fill="#ffd34d" stroke="#e0a21a" stroke-width="2"/>` + p('M17 28h13v5c0 4-3 6-6.500 6S17 37 17 33zM34 28h13v5c0 4-3 6-6.500 6S34 37 34 33z', INK) + ln('M14 28h36', INK, 3) + smile(43, 7),
    () => p('M11 52c-4-22 4-40 21-40s25 18 21 40c-5 6-9 6-12 3-3 4-7 4-9 0-3 4-7 4-9 0-3 3-7 3-12-3z', '#ff7fb0') + eyes(30, 7, 3) + c(26, 29, 1, '#fff') + c(40, 29, 1, '#fff') + smile(38, 5),
    () => [...Array(12)].map((_, i) => `<path d="M32 2l5 12H27z" fill="#ffb300" transform="rotate(${i * 30} 32 32)"/>`).join('') + c(32, 32, 18, '#ffd34d') + eyes(30, 6.500, 2.300) + smile(37, 6) + el(21, 36, 3, 2, '#ff8a5c99') + el(43, 36, 3, 2, '#ff8a5c99'),
    () => `<path d="M42 8A25 25 0 1 0 54 44 20 20 0 0 1 42 8z" fill="#fff1b8" stroke="#e6cf7a" stroke-width="1.500"/>` + c(24, 32, 2.200, INK) + ln('M22 41q5 4 9-1', INK, 2.200) + c(50, 18, 2, '#fff') + c(56, 28, 1.500, '#fff'),
  ];
  /* the computer: a small green one is easy, a square orange one hard, a violet one with a crown the master */
  const BOT = {
    easy: ln('M32 17v-7', '#4b6b55', 2.500) + c(32, 9, 3.500, '#7be0a5') + `<rect x="13" y="18" width="38" height="30" rx="15" fill="#e9f5ec"/><rect x="18" y="24" width="28" height="17" rx="8.500" fill="#1d4a33"/>` + c(26, 32, 3.200, '#7be0a5') + c(38, 32, 3.200, '#7be0a5') + ln('M29 37q3 2 6 0', '#7be0a5', 1.700) + p('M18 66c0-10 5-15 14-15s14 5 14 15z', '#cfe6d6') + c(32, 58, 3, '#1c9b55'),
    hard: ln('M22 16l-4-7M42 16l4-7', '#7a5a3a', 2.500) + c(17.500, 8.500, 3, '#ff9b3d') + c(46.500, 8.500, 3, '#ff9b3d') + `<rect x="13" y="15" width="38" height="33" rx="7" fill="#f2e6d5"/><rect x="18" y="22" width="28" height="11" rx="4" fill="#40270f"/><rect x="22" y="25.500" width="7" height="4" rx="1.500" fill="#ff9b3d"/><rect x="35" y="25.500" width="7" height="4" rx="1.500" fill="#ff9b3d"/>` + ln('M24 40.500h16M28 38v5M32 38v5M36 38v5', '#7a5a3a', 1.700) + `<rect x="8" y="26" width="5" height="11" rx="2.500" fill="#d9a064"/><rect x="51" y="26" width="5" height="11" rx="2.500" fill="#d9a064"/>` + p('M17 66V55c0-2 2-4 4-4h22c2 0 4 2 4 4v11z', '#e3cfb2'),
    master: p('M20 16l2-11 6 6 4-8 4 8 6-6 2 11z', '#ffc93c', ' stroke="#b87608" stroke-width="1.200" stroke-linejoin="round"') + p('M14 27c0-7 8-12 18-12s18 5 18 12v9c0 8-8 13-18 13s-18-5-18-13z', '#ece3fa') + p('M18 28c5-4 23-4 28 0 0 8-5 12-14 12s-14-4-14-12z', '#2d1552') + p('M22 29l7 3-6 2zM42 29l-7 3 6 2z', '#c79bff') + ln('M28 44h8', '#7a56ad', 2) + p('M15 66c1-9 7-14 17-14s16 5 17 14z', '#7a56ad') + p('M32 55l3 4-3 5-3-5z', '#ffc93c')
  };
  const FR = [
    '', '<circle cx="32" cy="32" r="29.500" fill="none" stroke="#b87608" stroke-width="5"/><circle cx="32" cy="32" r="29.500" fill="none" stroke="#ffd34d" stroke-width="3"/>',
    '<circle cx="32" cy="32" r="29" fill="none" stroke="#8f141c" stroke-width="6"/>' + [...Array(20)].map((_, i) => c((32 + 29 * Math.cos(i * Math.PI / 10)).toFixed(1), (32 + 29 * Math.sin(i * Math.PI / 10)).toFixed(1), 1.500, '#ffe48a')).join(''),
    '<circle cx="32" cy="32" r="30" fill="none" stroke="#0b5a2f" stroke-width="4"/>' + [...Array(12)].map((_, i) => `<path d="M32 .5c3.500 3 3.500 6.500 0 9.500-3.500-3-3.500-6.500 0-9.500z" fill="#5fd08a" transform="rotate(${i * 30} 32 32)"/>`).join('')
  ];
  const parse = v => { const m = /^(\d{1,2})\.(\d)\.(\d)$/.exec(String(v || '')); return m && +m[1] < ART.length && +m[2] < BG.length && +m[3] < FR.length ? [+m[1], +m[2], +m[3]] : null; };
  let n = 0;
  const wrap = (bg, art, fr) => { const id = 'avc' + n++; return `<svg class="face" viewBox="0 0 64 64" aria-hidden="true"><defs><clipPath id="${id}"><circle cx="32" cy="32" r="32"/></clipPath><radialGradient id="${id}b" cx=".36" cy=".28" r=".85"><stop offset="0" stop-color="#fff" stop-opacity=".75"/><stop offset=".45" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".38"/></radialGradient><radialGradient id="${id}s" cx=".34" cy=".22" r=".95"><stop offset="0" stop-color="#fff" stop-opacity=".42"/><stop offset=".38" stop-color="#fff" stop-opacity="0"/><stop offset=".68" stop-color="#1a0b20" stop-opacity=".04"/><stop offset="1" stop-color="#1a0b20" stop-opacity=".5"/></radialGradient></defs><g clip-path="url(#${id})"><rect width="64" height="64" fill="${bg}"/><rect width="64" height="64" fill="url(#${id}b)"/><g transform="translate(2.200 3)" opacity=".28" style="filter:brightness(0)">${art}</g>${art}<circle cx="32" cy="32" r="32" fill="url(#${id}s)"/><ellipse cx="23" cy="9.500" rx="14" ry="5" fill="#fff" opacity=".28" transform="rotate(-16 23 9.500)"/></g>${fr}</svg>`; };
  const pic = v => { const q = parse(v) || [0, 0, 0]; return wrap(BG[q[1]], ART[q[0]](), FR[q[2]]); };
  const bot = lv => wrap({ easy: '#8fd6ac', hard: '#ffbd7d', master: '#b795e6' }[lv] || '#ffbd7d', BOT[lv] || BOT.hard, '');
  const span = (a, b) => [...Array(b - a + 1)].map((_, i) => a + i);
  const GROUPS = [['people', span(0, 11).concat(span(24, 33))], ['animal', span(12, 23)], ['fest', span(34, 41)], ['sport', span(42, 49)], ['fun', span(50, 59)]];
  const api = { GROUPS, BG, N: ART.length, FN: FR.length, parse, ok: v => parse(v) ? String(v) : '', pic, bot };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Avatar = api;
})(this);
