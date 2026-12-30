/* Festival themes: which one is on today, its colours, drawings, hanging toran and drifting pieces. */
(function (root) {
  'use strict';
  const DAY = 864e5, PAD = 5;
  const g = (s, vb) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${vb || '0 0 40 40'}">${s}</svg>`;
  const petals = (n, rx, ry, d, c) => Array.from({ length: n }, (_, i) => `<ellipse cx="20" cy="${20 - d}" rx="${rx}" ry="${ry}" fill="${c}" transform="rotate(${i * 360 / n} 20 20)"/>`).join('');
  const M = {
    marigold: g(petals(10, 5, 7, 11, '#f28a12') + petals(8, 4, 5.5, 6.5, '#ffb52e') + '<circle cx="20" cy="20" r="4" fill="#e36c00"/>'),
    petal: g('<path d="M8 30C6 16 16 6 32 8c2 14-8 26-24 22z" fill="#ff9d2e"/><path d="M10 29C16 20 22 14 30 10" stroke="#d96f00" stroke-width="1.5" fill="none"/>'),
    rose: g('<path d="M8 30C6 16 16 6 32 8c2 14-8 26-24 22z" fill="#ff7fa0"/><path d="M10 29C16 20 22 14 30 10" stroke="#d64b74" stroke-width="1.5" fill="none"/>'),
    leaf: g('<path d="M20 38C8 26 10 10 20 2c10 8 12 24 0 36z" fill="#3aa652"/><path d="M20 36V8" stroke="#1d6d33" stroke-width="1.6"/>'),
    snow: g('<g stroke="#fff" stroke-width="2.6" stroke-linecap="round" fill="none">' + [0, 60, 120].map(a => `<path transform="rotate(${a} 20 20)" d="M20 4v32M15 8l5 5 5-5M15 32l5-5 5 5"/>`).join('') + '</g>'),
    dot: g('<circle cx="20" cy="20" r="9" fill="#fff"/>'),
    bauble: g('<rect x="16.500" y="5" width="7" height="6" rx="1.500" fill="#e8c65a"/><circle cx="20" cy="23" r="13" fill="#d8343a"/><path d="M8 20c8 5 16 5 24 0v6c-8 5-16 5-24 0z" fill="#fff" opacity=".85"/><circle cx="15" cy="16" r="2.500" fill="#fff" opacity=".8"/>'),
    bulb: g('<rect x="16" y="6" width="8" height="8" rx="2" fill="#234"/><path d="M20 36c-8-6-9-16-4-22h8c5 6 4 16-4 22z" fill="#ffd34d"/><path d="M16 18c-1 4 0 8 2 11" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round"/>'),
    tree: g('<path d="M20 2l9 11h-5l8 10h-6l9 11H5l9-11H8l8-10h-5z" fill="#2fa058"/><rect x="17" y="34" width="6" height="5" fill="#8b5426"/><g fill="#ffd34d"><circle cx="20" cy="12" r="1.800"/><circle cx="15" cy="21" r="1.800"/><circle cx="25" cy="27" r="1.800"/></g><g fill="#ff5d5d"><circle cx="23" cy="19" r="1.800"/><circle cx="14" cy="30" r="1.800"/></g><path d="M20 -1l1.200 2.500 2.800.3-2 1.900.5 2.700L20 5l-2.500 1.400.5-2.700-2-1.900 2.800-.3z" fill="#ffd34d"/>', '0 -2 40 42'),
    gift: g('<rect x="6" y="17" width="28" height="19" rx="2" fill="#d8343a"/><rect x="4" y="11" width="32" height="8" rx="2" fill="#f0555a"/><path d="M17 11h6v25h-6z" fill="#ffd34d"/><path d="M20 11C10 10 9 2 14 3c4 1 6 8 6 8s2-7 6-8c5-1 4 7-6 8z" fill="none" stroke="#ffd34d" stroke-width="2.500"/>'),
    star: g('<path d="M20 3l5 11.500 12.500 1.200-9.400 8.300 2.800 12.300L20 29.800 9.100 36.300 11.900 24 2.500 15.700 15 14.500z" fill="#ffd34d"/>'),
    ribbon: g('<path d="M12 4c12 5-8 10 4 16s-6 10 6 16" stroke="#ff7fb0" stroke-width="4" fill="none" stroke-linecap="round"/>'),
    clock: g('<circle cx="20" cy="20" r="17" fill="#fff4dc" stroke="#f7ae22" stroke-width="3.500"/><path d="M20 20V8M20 20l-3-9" stroke="#1b2454" stroke-width="3" stroke-linecap="round"/><g fill="#1b2454"><circle cx="33" cy="20" r="1.500"/><circle cx="7" cy="20" r="1.500"/><circle cx="20" cy="33" r="1.500"/></g>'),
    kite: g('<path d="M20 2l14 15-14 15L6 17z" fill="#ffd34d"/><path d="M20 2l14 15H6z" fill="#ff5a4f"/><path d="M20 2v30M6 17c9-7 19-7 28 0" stroke="#7a1f1f" stroke-width="1.200" fill="none"/><path d="M20 32l-5 7h10z" fill="#ff5a4f"/>'),
    kite2: g('<path d="M20 2l14 15-14 15L6 17z" fill="#fff"/><path d="M20 2l14 15-14 15z" fill="#35b56a"/><path d="M20 2v30M6 17c9-7 19-7 28 0" stroke="#17502f" stroke-width="1.200" fill="none"/><path d="M20 32l-5 7h10z" fill="#35b56a"/>'),
    firki: g('<rect x="1" y="17" width="38" height="5" rx="2.500" fill="#a5672b"/><rect x="9" y="8" width="4" height="23" rx="2" fill="#7a4517"/><rect x="27" y="8" width="4" height="23" rx="2" fill="#7a4517"/><rect x="13" y="11" width="14" height="17" fill="#ff6f9a"/><path d="M13 14h14M13 18h14M13 22h14M13 26h14" stroke="#c93b68" stroke-width="1.200"/>'),
    flag: g('<path d="M6 4h28v11H6z" fill="#ff9933"/><path d="M6 15h28v11H6z" fill="#fff"/><path d="M6 26h28L20 38z" fill="#138808"/><circle cx="20" cy="20.500" r="4" fill="none" stroke="#1a3f9c" stroke-width="1.300"/><path d="M20 16.500v8M16 20.500h8M17.200 17.700l5.600 5.600M22.800 17.700l-5.600 5.600" stroke="#1a3f9c" stroke-width=".7"/>'),
    pole: g('<rect x="8" y="2" width="2.600" height="37" rx="1.300" fill="#e8d5a8"/><path d="M10.500 4c8-3 14 3 26 0v6.500c-12 3-18-3-26 0z" fill="#ff9933"/><path d="M10.500 10.500c8-3 14 3 26 0V17c-12 3-18-3-26 0z" fill="#fff"/><path d="M10.500 17c8-3 14 3 26 0v6.500c-12 3-18-3-26 0z" fill="#138808"/><circle cx="23.500" cy="13.800" r="2.500" fill="none" stroke="#1a3f9c" stroke-width="1"/>'),
    saffron: g('<path d="M8 30C6 16 16 6 32 8c2 14-8 26-24 22z" fill="#ff9933"/>'), white: g('<path d="M8 30C6 16 16 6 32 8c2 14-8 26-24 22z" fill="#fff"/>'), green: g('<path d="M8 30C6 16 16 6 32 8c2 14-8 26-24 22z" fill="#2aa83a"/>'),
    bel: g('<g fill="#46b35c" stroke="#1f7436" stroke-width="1"><path d="M20 24C11 17 14 6 20 2c6 4 9 15 0 22z"/><path d="M19 25C9 27 3 19 3 12c7 0 15 4 16 13z"/><path d="M21 25c10 2 16-6 16-13-7 0-15 4-16 13z"/></g><path d="M20 24v14" stroke="#1f7436" stroke-width="2"/>'),
    trishul: g('<path d="M20 39V5M20 2v6M9 6c-2 11 3 15 11 15s13-4 11-15" stroke="#ffd98a" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="M20 0l3 7h-6zM9 2l2.500 6h-5zM31 2l2.500 6h-5z" fill="#ffd98a"/><path d="M14 26l12 7v-7l-12 7z" fill="#d8743a" stroke="#ffd98a"/>'),
    splat1: g('<path d="M20 5c5-3 6 4 10 5s6 3 3 8 4 8-2 11-6-1-10 5-8-1-11-3-7 0-6-7-3-7 2-10S14 8 20 5z" fill="#ff3d8b"/><circle cx="35" cy="8" r="2.500" fill="#ff3d8b"/>'),
    splat2: g('<path d="M20 5c5-3 6 4 10 5s6 3 3 8 4 8-2 11-6-1-10 5-8-1-11-3-7 0-6-7-3-7 2-10S14 8 20 5z" fill="#ffd21f"/><circle cx="5" cy="33" r="2.500" fill="#ffd21f"/>'),
    splat3: g('<path d="M20 5c5-3 6 4 10 5s6 3 3 8 4 8-2 11-6-1-10 5-8-1-11-3-7 0-6-7-3-7 2-10S14 8 20 5z" fill="#2fd3a6"/><circle cx="34" cy="34" r="2.500" fill="#2fd3a6"/>'),
    gulal: g('<path d="M4 25C9 12 15 6 20 6s11 6 16 19z" fill="#ff3d8b"/><path d="M12 14c3-5 6-8 8-8 3 0 6 3 9 9-6 4-11 4-17-1z" fill="#ff86b6"/><path d="M2 24h36c0 8-8 12-18 12S2 32 2 24z" fill="#d99a3b"/><path d="M4 28h32" stroke="#8c5a16" stroke-width="1.500"/>'),
    crescent: g('<path d="M27 5a16 16 0 100 30A17 17 0 0127 5z" fill="#ffe08a"/><path d="M30 13l1.800 4 4.300.4-3.300 2.900 1 4.200-3.800-2.200-3.800 2.200 1-4.200-3.300-2.900 4.300-.4z" fill="#ffe08a"/>'),
    lantern: g('<path d="M20 1v5M14 9l6-4 6 4z" stroke="#e0b04a" stroke-width="2" fill="#e0b04a"/><path d="M12 10h16l3 10-5 13H14L9 20z" fill="#ffb52e" stroke="#e0b04a" stroke-width="2"/><path d="M20 11c5 6 5 15 0 21-5-6-5-15 0-21z" fill="#fff0b8"/><rect x="13" y="33" width="14" height="4" rx="1" fill="#e0b04a"/>'),
    bow: g('<path d="M12 3c20 6 20 28 0 34" stroke="#ffce6b" stroke-width="3.500" fill="none" stroke-linecap="round"/><path d="M12 3v34" stroke="#fff" stroke-width="1"/><path d="M3 20h31" stroke="#fff4dc" stroke-width="2"/><path d="M39 20l-7-4v8z" fill="#ff8a3d"/><path d="M3 20l-2-3h5l2 3-2 3H1z" fill="#ff8a3d"/>'),
    lotus: g('<g stroke="#b83a72" stroke-width="1"><path d="M20 34C6 34 2 24 2 18c8 0 14 6 18 16z" fill="#ff9dc4"/><path d="M20 34c14 0 18-10 18-16-8 0-14 6-18 16z" fill="#ff9dc4"/><path d="M20 34C9 28 8 16 11 10c6 4 9 13 9 24z" fill="#ffb9d5"/><path d="M20 34c11-6 12-18 9-24-6 4-9 13-9 24z" fill="#ffb9d5"/><path d="M20 34c-7-8-7-20 0-28 7 8 7 20 0 28z" fill="#ffd9e8"/></g>'),
    gada: g('<rect x="18" y="17" width="4" height="21" rx="2" fill="#d99a2b"/><circle cx="20" cy="12" r="10" fill="#ffc648" stroke="#b87608" stroke-width="1.500"/><path d="M10.500 12h19M20 2c-6 6-6 14 0 20 6-6 6-14 0-20" stroke="#b87608" stroke-width="1.500" fill="none"/><path d="M17 3l3-3 3 3z" fill="#ffc648"/>'),
    chariot: g('<path d="M20 1l12 14H8z" fill="#e23b3b"/><path d="M20 1l4 14h-8z" fill="#ffd34d"/><path d="M8 15h24l-2 4H10z" fill="#ffd34d"/><path d="M12 19h3v8h-3zM18.500 19h3v8h-3zM25 19h3v8h-3z" fill="#ffd34d"/><rect x="6" y="26" width="28" height="4" fill="#a5672b"/><g fill="#fff4dc" stroke="#7a4517" stroke-width="2"><circle cx="11" cy="33" r="5"/><circle cx="29" cy="33" r="5"/></g><path d="M11 28v10M6 33h10M29 28v10M24 33h10" stroke="#7a4517"/>'),
    book: g('<path d="M3 11c7-3 13-2 17 2v22c-4-4-10-5-17-2zM37 11c-7-3-13-2-17 2v22c4-4 10-5 17-2z" fill="#fff4dc" stroke="#a5672b" stroke-width="2"/><path d="M7 16c4-1 7 0 9 1M7 21c4-1 7 0 9 1M33 16c-4-1-7 0-9 1M33 21c-4-1-7 0-9 1" stroke="#a5672b" stroke-width="1.500" fill="none"/>'),
    moon: g('<circle cx="20" cy="20" r="16" fill="#fff3c9"/><g fill="#ead9a0"><circle cx="14" cy="15" r="3.500"/><circle cx="26" cy="22" r="4.500"/><circle cx="16" cy="28" r="2.500"/></g>'),
    rakhi: g('<path d="M0 20c8-4 10 4 20 0s12 4 20 0" stroke="#ffd34d" stroke-width="3" fill="none"/>' + petals(10, 3.6, 6, 9.5, '#e23b6d') + '<circle cx="20" cy="20" r="6.500" fill="#ffd34d"/><circle cx="20" cy="20" r="3" fill="#2fa07a"/>'),
    matki: g('<path d="M10 13c-9 6-8 24 10 24s19-18 10-24z" fill="#c8642d"/><path d="M8 21c8 3 16 3 24 0" stroke="#ffd98a" stroke-width="2.500" fill="none"/><path d="M9 13c-2-6 24-6 22 0z" fill="#fff"/><rect x="8" y="11" width="24" height="4" rx="2" fill="#a34a1b"/><path d="M13 14c0 6 3 6 3 0z" fill="#fff"/>'),
    feather: g('<path d="M20 39c0-9-1-13-1-18" stroke="#8cc26a" stroke-width="2" fill="none"/><path d="M20 1c11 6 12 18 0 27C8 19 9 7 20 1z" fill="#2f9e5b"/><ellipse cx="20" cy="15" rx="6.500" ry="8.500" fill="#e0b53a"/><ellipse cx="20" cy="16" rx="4.600" ry="6" fill="#1fa6c9"/><ellipse cx="20" cy="17.500" rx="2.800" ry="3.700" fill="#1d2f8a"/>'),
    modak: g('<path d="M20 2c2 9 16 13 16 25 0 7-7 10-16 10S4 34 4 27C4 15 18 11 20 2z" fill="#fff0cf" stroke="#d6a552" stroke-width="1.500"/><path d="M20 5c-5 9-8 16-7 30M20 5c5 9 8 16 7 30M20 5v31" stroke="#d6a552" stroke-width="1.500" fill="none"/>'),
    dandiya: g('<g stroke-linecap="round" stroke-width="5"><path d="M6 35L34 5" stroke="#e23b6d"/><path d="M34 35L6 5" stroke="#ffb52e"/></g><g stroke="#fff" stroke-width="2"><path d="M10 28l4 4M17 20l4 4M25 11l4 4M30 28l-4 4M15 11l-4 4M22 20"/></g><g fill="#2fd3a6"><circle cx="5" cy="36" r="3"/><circle cx="35" cy="36" r="3"/></g>'),
    garbo: g('<path d="M9 14c-8 7-5 23 11 23s19-16 11-23z" fill="#b8431f"/><g fill="#ffd34d"><circle cx="12" cy="22" r="2"/><circle cx="20" cy="22" r="2"/><circle cx="28" cy="22" r="2"/><circle cx="16" cy="29" r="2"/><circle cx="24" cy="29" r="2"/></g><rect x="8" y="12" width="24" height="4" rx="2" fill="#e8762f"/><path d="M20 12c-5-4-1-7 0-11 1 4 5 7 0 11z" fill="#ffd34d"/>'),
    diya: g('<path d="M20 22c-7-6-1-11 0-18 1 7 7 12 0 18z" fill="#ffc22e"/><path d="M20 21c-3-3-.5-6 0-10 .5 4 3 7 0 10z" fill="#fff2b0"/><path d="M3 21c6 3 28 3 34 0-1 10-8 15-17 15S4 31 3 21z" fill="#c8642d"/><path d="M7 26c8 3 18 3 26 0" stroke="#ffd98a" stroke-width="2" fill="none"/>'),
    spark: g('<g stroke-width="2.600" stroke-linecap="round">' + Array.from({ length: 12 }, (_, i) => `<path transform="rotate(${i * 30} 20 20)" d="M20 13V${i % 2 ? 6 : 2}" stroke="${i % 2 ? '#ff7a3d' : '#ffd34d'}"/>`).join('') + '</g><circle cx="20" cy="20" r="3" fill="#fff"/>'),
    khanda: g('<circle cx="20" cy="20" r="17" fill="#ffb52e"/><path d="M9 32c4-6 18-6 22 0z" fill="#fff"/><path d="M11 30V18c0-6 18-6 18 0v12z" fill="#fff"/><path d="M20 6c6 3 7 6 7 8H13c0-2 1-5 7-8z" fill="#ffe08a"/><path d="M17 31v-7c0-4 6-4 6 0v7z" fill="#c47a10"/>')
  };
  // c: background, d: background edge, p/q: plain button + its edge, f: board frame
  const T = {
    newyear: { c: '#232c66', d: '#0c1136', p: '#36418a', q: '#0b0f30', hang: ['star', 'ribbon'], fall: ['ribbon', 'star', 'dot'], prop: ['clock', 'spark'], en: 'Happy New Year', gu: 'નવું વર્ષ મુબારક', n: ['New Year', 'નવું વર્ષ', 'नया साल'], hi: 'नया साल मुबारक' },
    uttarayan: { c: '#1a6f9f', d: '#0a3555', p: '#2d86b8', q: '#08304c', hang: ['kite', 'kite2'], fall: ['kite', 'kite2'], up: 1, prop: ['kite', 'firki'], en: 'Happy Uttarayan', gu: 'ઉત્તરાયણની શુભેચ્છા', n: ['Uttarayan', 'ઉત્તરાયણ', 'उत्तरायण'], hi: 'उत्तरायण की शुभकामनाएं' },
    republic: { c: '#1d3a75', d: '#0b1a3c', p: '#2f5299', q: '#091533', hang: ['flag'], fall: ['saffron', 'white', 'green'], prop: ['pole', 'pole'], en: 'Happy Republic Day', gu: 'પ્રજાસત્તાક દિનની શુભેચ્છા', n: ['Republic Day', 'પ્રજાસત્તાક દિન', 'गणतंत्र दिवस'], hi: 'गणतंत्र दिवस की शुभकामनाएं' },
    shivratri: { c: '#2c456b', d: '#101c33', p: '#3f5d8a', q: '#0d1729', hang: ['bel', 'marigold'], fall: ['bel'], prop: ['trishul', 'bel'], en: 'Happy Maha Shivratri', gu: 'મહાશિવરાત્રીની શુભેચ્છા', n: ['Maha Shivratri', 'મહાશિવરાત્રી', 'महाशिवरात्रि'], hi: 'महाशिवरात्रि की शुभकामनाएं' },
    holi: { c: '#7d2468', d: '#3b0f33', p: '#9c3a85', q: '#330b2b', hang: ['splat1', 'splat2', 'splat3'], fall: ['splat1', 'splat2', 'splat3'], prop: ['gulal', 'splat3'], en: 'Happy Holi', gu: 'હેપ્પી હોળી', n: ['Holi and Dhuleti', 'હોળી અને ધુળેટી', 'होली और धुलेंडी'], hi: 'हैप्पी होली' },
    eidfitr: { c: '#14604f', d: '#06302a', p: '#237a67', q: '#052822', hang: ['lantern', 'crescent'], fall: ['star', 'dot'], prop: ['crescent', 'lantern'], en: 'Eid Mubarak', gu: 'ઈદ મુબારક', n: ['Eid al-Fitr', 'ઈદ ઉલ-ફિત્ર', 'ईद उल-फ़ित्र'], hi: 'ईद मुबारक' },
    ramnavami: { c: '#8f4314', d: '#451d07', p: '#ad5a24', q: '#3a1805', hang: ['marigold', 'leaf'], fall: ['petal'], prop: ['bow', 'marigold'], en: 'Happy Ram Navami', gu: 'રામ નવમીની શુભેચ્છા', n: ['Ram Navami', 'રામ નવમી', 'राम नवमी'], hi: 'राम नवमी की शुभकामनाएं' },
    mahavir: { c: '#6d4a7d', d: '#2f1c39', p: '#85609a', q: '#28172f', hang: ['lotus'], fall: ['rose'], prop: ['lotus', 'diya'], en: 'Happy Mahavir Jayanti', gu: 'મહાવીર જયંતીની શુભેચ્છા', n: ['Mahavir Jayanti', 'મહાવીર જયંતી', 'महावीर जयंती'], hi: 'महावीर जयंती की शुभकामनाएं' },
    hanuman: { c: '#9a3a12', d: '#4a1806', p: '#b85225', q: '#3e1304', hang: ['marigold', 'leaf'], fall: ['petal'], prop: ['gada', 'marigold'], en: 'Happy Hanuman Jayanti', gu: 'હનુમાન જયંતીની શુભેચ્છા', n: ['Hanuman Jayanti', 'હનુમાન જયંતી', 'हनुमान जयंती'], hi: 'हनुमान जयंती की शुभकामनाएं' },
    gujarat: { c: '#8a5a12', d: '#402806', p: '#a67226', q: '#362104', hang: ['leaf', 'marigold'], fall: ['petal', 'dot'], prop: ['garbo', 'dandiya'], en: 'Happy Gujarat Day', gu: 'ગુજરાત સ્થાપના દિનની શુભેચ્છા', n: ['Gujarat Day', 'ગુજરાત દિન', 'गुजरात दिवस'], hi: 'गुजरात स्थापना दिवस की शुभकामनाएं' },
    eidadha: { c: '#1b5568', d: '#082833', p: '#2b7087', q: '#06212a', hang: ['crescent', 'lantern'], fall: ['star', 'dot'], prop: ['lantern', 'crescent'], en: 'Eid Mubarak', gu: 'ઈદ મુબારક', n: ['Eid al-Adha', 'ઈદ ઉલ-અઝહા', 'ईद उल-अज़हा'], hi: 'ईद मुबारक' },
    rathyatra: { c: '#8c2f25', d: '#42110c', p: '#a9473b', q: '#380d09', hang: ['marigold', 'leaf'], fall: ['petal', 'rose'], prop: ['chariot', 'marigold'], en: 'Happy Rath Yatra', gu: 'રથયાત્રાની શુભેચ્છા', n: ['Rath Yatra', 'રથયાત્રા', 'रथ यात्रा'], hi: 'रथ यात्रा की शुभकामनाएं' },
    gurupurnima: { c: '#3e3f80', d: '#191a3d', p: '#5556a0', q: '#141533', hang: ['marigold', 'lotus'], fall: ['petal'], prop: ['moon', 'book'], en: 'Happy Guru Purnima', gu: 'ગુરુ પૂર્ણિમાની શુભેચ્છા', n: ['Guru Purnima', 'ગુરુ પૂર્ણિમા', 'गुरु पूर्णिमा'], hi: 'गुरु पूर्णिमा की शुभकामनाएं' },
    rakhi: { c: '#8a2350', d: '#410d25', p: '#a63b69', q: '#37091e', hang: ['rakhi'], fall: ['rose'], prop: ['rakhi', 'gift'], en: 'Happy Raksha Bandhan', gu: 'રક્ષાબંધનની શુભેચ્છા', n: ['Raksha Bandhan', 'રક્ષાબંધન', 'रक्षाबंधन'], hi: 'रक्षाबंधन की शुभकामनाएं' },
    independence: { c: '#17506b', d: '#082735', p: '#276a88', q: '#06202c', hang: ['flag'], fall: ['saffron', 'white', 'green'], prop: ['pole', 'pole'], en: 'Happy Independence Day', gu: 'સ્વતંત્રતા દિનની શુભેચ્છા', n: ['Independence Day', 'સ્વતંત્રતા દિન', 'स्वतंत्रता दिवस'], hi: 'स्वतंत्रता दिवस की शुभकामनाएं' },
    janmashtami: { c: '#1f4f8f', d: '#0b2247', p: '#3168ae', q: '#091c3b', hang: ['feather', 'marigold'], fall: ['feather'], prop: ['matki', 'feather'], en: 'Happy Janmashtami', gu: 'જન્માષ્ટમીની શુભેચ્છા', n: ['Janmashtami', 'જન્માષ્ટમી', 'जन्माष्टमी'], hi: 'जन्माष्टमी की शुभकामनाएं' },
    ganesh: { c: '#932c2c', d: '#460f10', p: '#b04444', q: '#3b0b0c', hang: ['marigold', 'leaf'], fall: ['petal', 'rose'], prop: ['modak', 'lotus'], en: 'Ganpati Bappa Morya', gu: 'ગણપતિ બાપ્પા મોરયા', n: ['Ganesh Chaturthi', 'ગણેશ ચતુર્થી', 'गणेश चतुर्थी'], hi: 'गणपति बप्पा मोरया' },
    navratri: { c: '#7a1c4b', d: '#380a22', p: '#973265', q: '#2f071c', hang: ['garbo', 'marigold'], fall: ['splat2', 'dot'], small: 1, prop: ['garbo', 'dandiya'], en: 'Happy Navratri', gu: 'નવરાત્રીની શુભેચ્છા', n: ['Navratri', 'નવરાત્રી', 'नवरात्रि'], hi: 'नवरात्रि की शुभकामनाएं' },
    dussehra: { c: '#86340d', d: '#3f1604', p: '#a44c20', q: '#351103', hang: ['marigold', 'leaf'], fall: ['petal', 'spark'], prop: ['bow', 'spark'], en: 'Happy Dussehra', gu: 'દશેરાની શુભેચ્છા', n: ['Dussehra', 'દશેરા', 'दशहरा'], hi: 'दशहरा की शुभकामनाएं' },
    diwali: { c: '#4b1f63', d: '#1c0a29', p: '#653780', q: '#170722', hang: ['diya', 'marigold'], fall: ['spark', 'dot'], up: 1, prop: ['diya', 'spark'], en: 'Happy Diwali', gu: 'દિવાળીની શુભેચ્છા', n: ['Diwali', 'દિવાળી', 'दिवाली'], hi: 'दिवाली की शुभकामनाएं' },
    devdiwali: { c: '#1c4668', d: '#0a1d2f', p: '#2f6189', q: '#081726', hang: ['diya'], fall: ['diya', 'dot'], up: 1, prop: ['khanda', 'diya'], en: 'Happy Gurpurab and Dev Diwali', gu: 'ગુરુ નાનક જયંતી અને દેવ દિવાળી', n: ['Guru Nanak Jayanti, Dev Diwali', 'ગુરુ નાનક જયંતી, દેવ દિવાળી', 'गुरु नानक जयंती, देव दिवाली'], hi: 'गुरु नानक जयंती और देव दिवाली' },
    christmas: { c: '#175238', d: '#08281b', p: '#28704f', q: '#062016', hang: ['bauble', 'bulb'], fall: ['snow', 'dot', 'dot'], prop: ['tree', 'gift'], en: 'Merry Christmas', gu: 'મેરી ક્રિસમસ', n: ['Christmas', 'ક્રિસમસ', 'क्रिसमस'], hi: 'मेरी क्रिसमस' }
  };
  const day = s => Date.UTC(+s.slice(0, 4), s.slice(5, 7) - 1, +s.slice(8, 10)) / DAY;
  /* ms: real time. The calendar day is always India's. The festival running today wins, then the nearest one. */
  function pick(ms) {
    const d = Math.floor((ms + 19800000) / DAY); let best = null, bd = 99;
    for (const k in T) for (const [a, b] of FESTDATES[k] || []) {
      const A = day(a), B = day(b);
      if (d < A - PAD || d > B + PAD) continue;
      const dist = d < A ? A - d : d > B ? d - B + .1 : -1 / (B - A + 1);   // inside: the shorter festival wins; tie: the coming one
      if (dist < bd) { bd = dist; best = k; }
    }
    return best;
  }
  function greet(k, ms, lang) {
    if (k === 'diwali') {
      const d = Math.floor((ms + 19800000) / DAY), r = FESTDATES.diwali.find(x => d > day(x[1]) - 2 && d <= day(x[1]) + PAD);
      if (r) return lang === 'gu' ? 'સાલ મુબારક' : lang === 'hi' ? 'साल मुबारक' : 'Saal Mubarak';
    }
    return T[k][lang] || T[k].en;
  }
  function toran(k) {
    const h = T[k].hang, n = 9; let s = '';
    for (let i = 0; i < n; i++) s += `<i style="--i:${i};--y:${Math.round(9 * Math.sin((i % 4.5) / 4.5 * Math.PI))}px">${M[h[i % h.length]]}</i>`;
    return `<div class="toran" aria-hidden="true"><svg viewBox="0 0 360 20" preserveAspectRatio="none"><path d="M0 2Q90 24 180 2T360 2" transform="translate(0 0)" fill="none"/><path d="M0 2Q90 20 180 2Q270 20 360 2" class="s"/></svg>${s}</div>`;
  }
  function drift(k) {
    const t = T[k], n = 14; let s = '', seed = 7; const r = () => (seed = seed * 16807 % 2147483647) / 2147483647;
    r(); r();
    for (let i = 0; i < n; i++) {
      const m = t.fall[i % t.fall.length], z = (m === 'dot' ? 6 + r() * 7 : t.small ? 10 + r() * 8 : 15 + r() * 15), T0 = 11 + r() * 10;
      s += `<i style="left:${(i + r()) / n * 100}%;width:${z.toFixed(0)}px;height:${z.toFixed(0)}px;--d:${(r() * 70 - 35).toFixed(0)}px;--r:${t.up ? (r() * 50 - 25).toFixed(0) : (r() * 420 - 210).toFixed(0)}deg;opacity:${(.35 + r() * .4).toFixed(2)};animation-duration:${T0.toFixed(1)}s;animation-delay:-${(r() * T0).toFixed(1)}s">${M[m]}</i>`;
    }
    return `<div class="drift ${t.up ? 'up' : ''}">${s}</div>`;
  }
  root.Fest = { T, M, pick, greet, toran, drift };
})(window);
