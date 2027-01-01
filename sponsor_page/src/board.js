// One advertisement drawn from a few words, line for line like the game draws it (src/adart.gd): what you see here is what the board shows.
// kind 0 = 2:1 (buildings, screens, cards), 1 = 4:1 (round the court, banners), 2 = 3:2 (flags)
export const SIGNS = ["shop", "phone", "tower", "food", "tea", "shirt", "book", "plus", "cut", "wheel", "gem", "gym", "home", "party", "tool", "star"];
export const STYLES = ["band", "rays", "card", "bold"];
export const PAIRS = ["0e7c86 f5a524", "b3261e ffd34d", "1849a9 ffc12e", "0f6b3c f7e35a", "5b2a86 ffb13d", "101a24 35d0c0", "f2a100 7a1414", "f7f3ea c8321a"];
export const RATIO = [2, 4, 640 / 426];
const TAU = Math.PI * 2,
  rgb = (s) => [0, 2, 4].map((i) => parseInt(s.slice(i, i + 2), 16) / 255),
  css = (c, a = 1) => `rgba(${c.map((v) => Math.round(v * 255)).join()},${a})`,
  dark = (c, k) => c.map((v) => v * (1 - k)),
  light = (c, k) => c.map((v) => v + (1 - v) * k),
  mix = (a, b, k) => a.map((v, i) => v + (b[i] - v) * k),
  lum = (c) => 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2],
  CREAM = rgb("fffaf0"),
  PAPER = rgb("fffdf7"),
  INK = rgb("10202a"),
  GREY = rgb("29363d"),
  RED = rgb("c8321a"),
  on = (c) => (lum(c) > 0.5 ? INK : CREAM);
export function draw(cv, ad, kind, tag) {
  const g = cv.getContext("2d"),
    W = cv.width,
    H = cv.height,
    c1 = rgb(ad.c1),
    c2 = rgb(ad.c2),
    ink = on(c1),
    ink2 = on(c2),
    nm = ad.name,
    ln = ad.line || "",
    off = ad.off || "",
    ph = ad.ph || "",
    st = ad.st;
  const font = (z, wt) => (g.font = `${wt} ${z}px "Baloo Bhai 2",sans-serif`),
    width = (s, z, wt) => (font(100, wt), (g.measureText(s).width * z) / 100),
    // whole steps at the game's own picture size, so that long names break at the same word
    K = W / (kind === 2 ? 640 : 1024),
    fit = (s, z, w, wt = 800) => {
      const one = width(s, 100, wt) / 100,
        room = w / K;
      let q = Math.floor(z / K + 1e-6);
      while (q > 6 && q * one > room) q -= q < 40 ? 1 : 2;
      return q * K;
    },
    put = (s, x, y, z, c, wt, a = 1) => (font(z, wt), (g.fillStyle = css(c, a)), g.fillText(s, x, y)),
    poly = (P, c, a = 1) => (g.beginPath(), P.forEach((p, i) => g[i ? "lineTo" : "moveTo"](p[0], p[1])), g.closePath(), (g.fillStyle = css(c, a)), g.fill()),
    box = (x, y, w, h, c, r, a = 1) => (g.beginPath(), g.roundRect ? g.roundRect(x, y, w, h, Math.min(r, w / 2, h / 2)) : g.rect(x, y, w, h), (g.fillStyle = css(c, a)), g.fill()),
    disc = (x, y, r, c, a = 1) => (g.beginPath(), g.arc(x, y, r, 0, TAU), (g.fillStyle = css(c, a)), g.fill()),
    arc = (x, y, r, a, b, c, w, al = 1) => (g.beginPath(), g.arc(x, y, r, a, b), (g.strokeStyle = css(c, al)), (g.lineWidth = w), (g.lineCap = "butt"), g.stroke());
  const tx = (s, x, y, z, w, c, wt = 800, sh = 0, a = 1) => {
    if (!s) return;
    const q = fit(s, z, w, wt);
    g.textAlign = "center";
    if (sh) put(s, x + q * 0.035 * sh, y + q * 0.34 + q * 0.055 * sh, q, [0, 0, 0], wt, 0.34);
    put(s, x, y + q * 0.34, q, c, wt, a);
  };
  const name = (s, x, y, h, w, c, sh = 1) => {
    // a long name takes two lines when that makes it bigger
    const one = fit(s, h, w),
      P = s.split(/\s+/).filter(Boolean);
    if (P.length > 1 && one < h * 0.66) {
      let best = 0,
        at = 1;
      for (let i = 1; i < P.length; i++) {
        const q = Math.min(fit(P.slice(0, i).join(" "), h * 0.52, w), fit(P.slice(i).join(" "), h * 0.52, w));
        if (q > best) ((best = q), (at = i));
      }
      if (best > one * 1.15) {
        tx(P.slice(0, at).join(" "), x, y - best * 0.5, best, w, c, 800, sh);
        tx(P.slice(at).join(" "), x, y + best * 0.54, best, w, c, 800, sh);
        return;
      }
    }
    tx(s, x, y, h, w, c, 800, sh);
  };
  const burst = (x, y, r, s, c) => {
    // the offer on a star
    const P = Array.from({ length: 32 }, (_, i) => [x + Math.cos((TAU * i) / 32) * r * (i % 2 ? 0.86 : 1), y + Math.sin((TAU * i) / 32) * r * (i % 2 ? 0.86 : 1)]),
      T = s.split(/\s+/).filter(Boolean),
      k = on(c);
    poly(
      P.map((p) => [p[0] + r * 0.05, p[1] + r * 0.07]),
      [0, 0, 0],
      0.3,
    );
    poly(P, c);
    arc(x, y, r * 0.76, 0, TAU, k, r * 0.035, 0.55);
    if (T.length > 1) {
      tx(T[0], x, y - r * 0.22, r * 0.66, r * 1.3, k);
      tx(T.slice(1).join(" "), x, y + r * 0.32, r * 0.42, r * 1.26, k);
    } else tx(s, x, y, r * 0.66, r * 1.36, k);
  };
  const call = (x, y, h, s, bg) => {
    const z = h * 0.66,
      l = width(s, z, 800) + h * 1.5,
      x0 = x - l / 2,
      c = on(bg);
    box(x0, y - h / 2, l, h, bg, h / 2);
    mark("call", x0 + h * 0.62, y, h * 0.3, c, bg);
    g.textAlign = "left";
    put(s, x0 + h * 1.08, y + z * 0.35, z, c, 800);
  };
  const badge = (x, y, r, bg, c) => {
    disc(x + r * 0.05, y + r * 0.07, r, [0, 0, 0], 0.26);
    disc(x, y, r, bg);
    mark(ad.ic || "star", x, y, r * 0.62, c, bg);
  };
  function mark(k, px, py, r, c, b) {
    const L = (P, w = 0.16) => {
        g.beginPath();
        P.forEach((v, i) => g[i ? "lineTo" : "moveTo"](px + v[0] * r, py + v[1] * r));
        g.strokeStyle = css(c);
        g.lineWidth = r * w;
        g.lineCap = g.lineJoin = "round";
        g.stroke();
      },
      F = (P, q = c) =>
        poly(
          P.map((v) => [px + v[0] * r, py + v[1] * r]),
          q,
        ),
      R = (x, y, w, h, q = c, rad = 0.12) => box(px + x * r, py + y * r, w * r, h * r, q, rad * r),
      C = (x, y, q, col = c) => disc(px + x * r, py + y * r, q * r, col),
      A = (x, y, q, a, e, w) => arc(px + x * r, py + y * r, q * r, a, e, c, w * r),
      line = (x, y, x2, y2, w, col) => {
        g.beginPath();
        g.moveTo(px + x * r, py + y * r);
        g.lineTo(px + x2 * r, py + y2 * r);
        g.strokeStyle = css(col);
        g.lineWidth = w * r;
        g.lineCap = "butt";
        g.stroke();
      };
    if (k === "shop") {
      (R(-0.78, -0.05, 1.56, 0.9, c, 0.05), R(-0.5, 0.25, 0.42, 0.6, b, 0.03), R(0.08, 0.22, 0.46, 0.34, b, 0.03));
      for (let i = 0; i < 4; i++)
        F(
          [
            [-0.95 + i * 0.475, -0.1],
            [-0.475 + i * 0.475, -0.1],
            [-0.4 + i * 0.4, -0.8],
            [-0.8 + i * 0.4, -0.8],
          ],
          i % 2 ? mix(c, b, 0.45) : c,
        );
    } else if (k === "phone") (R(-0.48, -0.95, 0.96, 1.9, c, 0.18), R(-0.37, -0.72, 0.74, 1.3, b, 0.05), C(0, 0.76, 0.09, b));
    else if (k === "tower") {
      (L([[-0.42, 0.92], [0, -0.25], [0.42, 0.92]], 0.15), L([[-0.22, 0.38], [0.22, 0.38]], 0.13), C(0, -0.42, 0.15));
      for (const i of [0, 1]) for (const s of [0, Math.PI]) A(0, -0.42, 0.42 + i * 0.32, s - 0.75, s + 0.75, 0.14);
    } else if (k === "food") {
      (L([[-0.45, -0.9], [-0.45, 0.9]], 0.17), L([[-0.7, -0.28], [-0.2, -0.28]], 0.12), L([[0.45, 0.9], [0.45, -0.1]], 0.17), F([[0.45, -0.95], [0.72, -0.6], [0.68, 0.05], [0.36, 0.05], [0.36, -0.9]]));
      for (let i = 0; i < 3; i++) L([[-0.7 + i * 0.25, -0.9], [-0.7 + i * 0.25, -0.3]], 0.1);
    } else if (k === "tea") {
      (R(-0.72, -0.25, 1.1, 0.95, c, 0.25), A(0.44, 0.14, 0.26, -Math.PI / 2, Math.PI / 2, 0.14));
      for (let i = 0; i < 3; i++) L([[-0.45 + i * 0.28, -0.42], [-0.38 + i * 0.28, -0.62], [-0.48 + i * 0.28, -0.8], [-0.4 + i * 0.28, -0.98]], 0.09);
    } else if (k === "shirt") (F([[-0.3, -0.8], [0.3, -0.8], [0.98, -0.42], [0.72, 0.02], [0.52, -0.1], [0.52, 0.88], [-0.52, 0.88], [-0.52, -0.1], [-0.72, 0.02], [-0.98, -0.42]]), C(0, -0.84, 0.24, b));
    else if (k === "book") {
      (F([[-0.95, -0.62], [-0.06, -0.42], [-0.06, 0.72], [-0.95, 0.52]]), F([[0.95, -0.62], [0.06, -0.42], [0.06, 0.72], [0.95, 0.52]]));
      for (let i = 0; i < 2; i++) (line(0.24, -0.1 + i * 0.28, 0.78, -0.22 + i * 0.28, 0.08, b), line(-0.24, -0.1 + i * 0.28, -0.78, -0.22 + i * 0.28, 0.08, b));
    } else if (k === "plus") (R(-0.28, -0.88, 0.56, 1.76, c, 0.1), R(-0.88, -0.28, 1.76, 0.56, c, 0.1));
    else if (k === "cut") {
      (L([[-0.42, 0.42], [0.62, -0.86]], 0.15), L([[0.42, 0.42], [-0.62, -0.86]], 0.15));
      for (const s of [-1, 1]) A(s * 0.52, 0.62, 0.28, 0, TAU, 0.15);
    } else if (k === "wheel") {
      (A(0, 0, 0.76, 0, TAU, 0.28), C(0, 0, 0.2));
      for (let i = 0; i < 5; i++) {
        const u = (TAU * i) / 5 - Math.PI / 2,
          v = [Math.cos(u), Math.sin(u)];
        L([[v[0] * 0.18, v[1] * 0.18], [v[0] * 0.66, v[1] * 0.66]], 0.11);
      }
    } else if (k === "gem") {
      (F([[-0.55, -0.62], [0.55, -0.62], [0.95, -0.16], [0, 0.9], [-0.95, -0.16]]), line(-0.9, -0.16, 0.9, -0.16, 0.07, b));
      for (const s of [-1, 1]) line(s * 0.3, -0.16, 0, 0.84, 0.06, b);
    } else if (k === "gym") {
      R(-0.55, -0.1, 1.1, 0.2, c, 0.02);
      for (const s of [-1, 1]) (R(s * 0.52 - 0.13, -0.62, 0.26, 1.24, c, 0.08), R(s * 0.82 - 0.1, -0.38, 0.2, 0.76, c, 0.08));
    } else if (k === "home") (F([[0, -0.92], [1, -0.02], [-1, -0.02]]), R(-0.66, -0.06, 1.32, 0.92, c, 0.03), R(-0.2, 0.28, 0.4, 0.58, b, 0.03));
    else if (k === "party") for (const q of [[-0.45, -0.35, 0.36], [0.42, -0.45, 0.4], [0, 0.05, 0.34]]) (C(...q), line(q[0], q[1] + q[2], 0, 0.95, 0.06, c));
    else if (k === "tool") (L([[-0.62, 0.66], [0.28, -0.24]], 0.3), A(0.46, -0.44, 0.38, -0.15, Math.PI * 1.62, 0.22));
    else if (k === "call") (L([[-0.62, -0.72], [-0.5, -0.05], [-0.05, 0.5], [0.72, 0.62]], 0.34), C(-0.55, -0.62, 0.3), C(0.64, 0.55, 0.3));
    else F(Array.from({ length: 10 }, (_, i) => { const u = -Math.PI / 2 + (Math.PI * i) / 5, q = i % 2 ? 0.44 : 1; return [Math.cos(u) * q, Math.sin(u) * q]; }));
  }
  // ---------- the ground
  const G = g.createLinearGradient(0, 0, W, H);
  (G.addColorStop(0, css(light(c1, 0.05))), G.addColorStop(0.5, css(c1)), G.addColorStop(1, css(dark(c1, 0.3))));
  g.fillStyle = G;
  g.fillRect(0, 0, W, H);
  if (st === "band") {
    const k = [0.66, 0.79, 0.72][kind],
      s = H * 0.34;
    poly([[W * k + s / 2, 0], [W, 0], [W, H], [W * k - s / 2, H]], c2);
    poly([[W * k + s / 2 - W * 0.03, 0], [W * k + s / 2 - W * 0.014, 0], [W * k - s / 2 - W * 0.014, H], [W * k - s / 2 - W * 0.03, H]], ink, 0.92);
  } else if (st === "rays") {
    const x = W / 2,
      y = H * 0.46;
    for (let i = 0; i < 14; i++) {
      const u = (TAU * i) / 14,
        d = (a) => [x + Math.cos(a) * W, y + Math.sin(a) * W];
      poly([[x, y], d(u), d(u + 0.2)], i % 2 ? ink : c2, i % 2 ? 0.08 : 0.17);
    }
    (box(0, 0, W, H * 0.035, c2, 0), box(0, H * 0.965, W, H * 0.035, c2, 0));
  } else if (st === "card") {
    box(0, 0, W, H, c2, 0);
    for (let i = 0; i < 12; i++) {
      const u = W * (i / 6 - 0.2);
      poly([[u, H], [u + W * 0.08, H], [u + W * 0.08 + H, 0], [u + H, 0]], dark(c2, 0.12), 0.6);
    }
  } else {
    for (let j = 0; j < 7; j++) for (let i = 0; i < 16; i++) disc((W * (i + (j % 2) / 2)) / 15, H - j * H * 0.062, H * 0.04 * (1 - j / 7) * (kind ? 0.7 : 1), c2, 0.42);
    (poly([[0, 0], [W * 0.2, 0], [0, H * 0.42]], c2), poly([[W, H], [W * 0.82, H], [W, H * 0.62]], c2));
  }
  // ---------- the words
  const hot = lum(c2) > 0.3 ? RED : rgb("ffd34d"),
    onCard = lum(c1) < 0.62 ? c1 : dark(c1, 0.55);
  if (kind === 0) {
    const low = !!ph,
      y = H * (ln || low ? 0.4 : 0.5);
    if (st === "band") {
      (name(nm, W * 0.335, y, H * 0.36, W * 0.56, ink), tx(ln, W * 0.335, H * (low ? 0.645 : 0.685), H * 0.135, W * 0.49, ink, 700, 0, 0.95));
      if (low) call(W * 0.335, H * 0.855, H * 0.145, ph, c2);
      badge(W * 0.845, H * (off ? 0.66 : 0.5), H * (off ? 0.2 : 0.25), c1, ink);
      if (off) burst(W * 0.845, H * 0.27, H * 0.235, off, hot);
    } else if (st === "rays") {
      name(nm, W * (off ? 0.49 : 0.59), y + H * 0.02, H * 0.36, W * (off ? 0.58 : 0.74), ink, 1.4);
      if (ln) {
        const z = fit(ln, H * 0.125, W * 0.74, 700),
          l = width(ln, z, 700) + H * 0.16,
          yy = H * (low ? 0.675 : 0.72);
        poly([[W / 2 - l / 2 + H * 0.03, yy - H * 0.085], [W / 2 + l / 2 + H * 0.03, yy - H * 0.085], [W / 2 + l / 2 - H * 0.03, yy + H * 0.085], [W / 2 - l / 2 - H * 0.03, yy + H * 0.085]], c2);
        tx(ln, W / 2, yy, z, W * 0.74, ink2, 700);
      }
      if (low) call(W / 2, H * 0.865, H * 0.13, ph, ink === CREAM ? CREAM : INK);
      badge(W * 0.105, H * 0.3, H * 0.15, c2, ink2);
      if (off) burst(W * 0.885, H * 0.27, H * 0.225, off, c2);
    } else if (st === "card") {
      const x = W * 0.045,
        yy = H * 0.085;
      (box(x + H * 0.015, yy + H * 0.02, W * 0.91, H * 0.83, [0, 0, 0], H * 0.07, 0.25), box(x, yy, W * 0.91, H * 0.83, PAPER, H * 0.07));
      badge(W * 0.185, H * (low ? 0.44 : 0.5), H * 0.205, c1, ink);
      (name(nm, W * 0.6, y, H * 0.32, W * 0.6, onCard, 0), tx(ln, W * 0.6, H * (low ? 0.625 : 0.66), H * 0.125, W * 0.6, GREY, 700));
      if (low) call(W * 0.6, H * 0.8, H * 0.135, ph, c1);
      if (off) burst(W * 0.915, H * 0.16, H * 0.165, off, c1[0] < 0.6 ? RED : rgb("0f6b3c"));
    } else {
      (name(nm, W / 2, y + H * 0.01, H * 0.5, W * (off ? 0.7 : 0.9), ink, 1.6), tx(ln, W / 2, H * (low ? 0.69 : 0.735), H * 0.14, W * 0.8, Math.abs(lum(c2) - lum(c1)) > 0.22 ? c2 : ink, 700));
      if (low) call(W / 2, H * 0.865, H * 0.13, ph, c2);
      badge(W * 0.075, H * 0.155, H * 0.115, c1, ink);
      if (off) burst(W * 0.9, H * 0.25, H * 0.22, off, c2);
    }
    if (tag) (box(W * 0.853, H * 0.905, W * 0.135, H * 0.072, [0, 0, 0], H * 0.02, 0.5), tx(tag, W * 0.9205, H * 0.941, H * 0.05, W * 0.12, [1, 1, 1], 700));
  } else if (kind === 1) {
    // read while running past: the name first
    const two = ln || ph,
      card = st === "card",
      band = st === "band",
      r = H * 0.36,
      d = card ? onCard : ink;
    if (card) box(W * 0.016, H * 0.07, W * 0.968, H * 0.86, PAPER, H * 0.12);
    const x0 = band ? W * 0.03 : H * 0.95,
      x1 = band ? W * 0.74 : off ? W - H * 1.08 : W * 0.97,
      x = (x0 + x1) / 2;
    if (two) (tx(nm, x, H * 0.35, H * 0.53, x1 - x0, d, 800, card ? 0 : 1), tx(two, x, H * 0.8, H * 0.27, (x1 - x0) * (band ? 0.93 : 1), card ? GREY : ink, 700, 0, card ? 1 : 0.96));
    else name(nm, x, H * 0.5, H * 0.74, x1 - x0, d, card ? 0 : 1);
    if (band) off ? burst(W * 0.89, H / 2, H * 0.47, off, hot) : badge(W * 0.895, H / 2, r, c1, ink);
    else {
      badge(H * 0.52, H / 2, r, card ? c1 : c2, card ? ink : ink2);
      if (off) burst(W - H * 0.55, H / 2, H * 0.46, off, card ? RED : c2);
    }
  } else {
    const card = st === "card",
      band = st === "band",
      x = W * (band ? 0.36 : 0.5);
    if (card) box(W * 0.05, H * 0.07, W * 0.9, H * 0.86, PAPER, H * 0.08);
    badge(x, H * 0.29, H * 0.19, card ? c1 : c2, card ? ink : ink2);
    name(nm, x, H * 0.71, H * 0.4, W * (band ? 0.52 : 0.84), card ? onCard : ink, card ? 0 : 1);
    if (off && band) burst(W * 0.86, H / 2, H * 0.2, off, RED);
  }
}
