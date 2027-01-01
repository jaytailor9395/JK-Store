#!/usr/bin/env python3
"""GitHub na md page ni design: banner, vibhag na icon, button, kolam, ane chalu sponsor nu board (game na src/ads.gd, adart.gd jevu j).
   md_art.py            : docs/md/*.svg fari banavo
   board(e)             : ek sponsor nu 2:1 board (SVG). tools/vb_button.py vapre che
   Joie: pip install fonttools uharfbuzz. Font Baloo 2 / Baloo Bhai 2 (Ek Type, OFL): tools/fonts"""
import functools, html, math, pathlib, re, sys
import uharfbuzz as hb
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
R = pathlib.Path(__file__).resolve().parent.parent; O = R / "docs/md"; FD = R / "tools/fonts"
RED, AMB, TEAL, NAVY, CREAM, GREEN, BLUE, PURPLE, BROWN, INK = "#c8321a", "#f5a524", "#0e7c86", "#26324a", "#fffaf0", "#1b7447", "#1f5fbf", "#7a3b9e", "#a85400", "#10202a"
n1 = lambda v: f"{v:.2f}".rstrip("0").rstrip(".") if v else "0"
# ---------- letters become shapes, so the page looks the same on every phone
@functools.lru_cache(None)
def font(k): p = FD / (k + ".ttf"); return TTFont(p), hb.Font(hb.Face(hb.Blob.from_file_path(str(p))))
def runs(s):
    o = []
    for c in s:
        k = "g" if 0xA80 <= ord(c) <= 0xAFF else "d" if 0x900 <= ord(c) <= 0x97F else "l"
        if o and (o[-1][0] == k or c in "\u200c\u200d"): o[-1][1] += c
        else: o.append([k, c])
    return o
@functools.lru_cache(4096)
def shape(s, wt=800):
    """(list of (font, glyph, x, y), width) for size 1000"""
    G, x = [], 0
    for k, t in runs(s):
        key = f"{k}{wt}"; f, h = font(key); b = hb.Buffer(); b.add_str(t); b.guess_segment_properties(); hb.shape(h, b); order = f.getGlyphOrder()
        for i, p in zip(b.glyph_infos, b.glyph_positions): G.append((key, order[i.codepoint], x + p.x_offset, p.y_offset)); x += p.x_advance
    return G, x
def width(s, z, wt=800): return shape(s, wt)[1] * z / 1000
def text(s, x, y, z, c, al=0, wt=800, extra=""):
    G, w = shape(s, wt); k = z / 1000; x0 = x - [0, w * k / 2, w * k][al]; d = []
    for key, g, gx, gy in G:
        S = font(key)[0].getGlyphSet(); P = SVGPathPen(S, ntos=n1); S[g].draw(TransformPen(P, (k, 0, 0, -k, x0 + gx * k, y - gy * k))); d.append(P.getCommands())
    return f'<path d="{"".join(d)}" fill="{c}" {extra}/>'
def svg(w, h, body, alt="", defs=""): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{n1(w)}" height="{n1(h)}" viewBox="0 0 {n1(w)} {n1(h)}" role="img" aria-label="{html.escape(alt, True)}"><title>{html.escape(alt)}</title>{"<defs>" + defs + "</defs>" if defs else ""}{body}</svg>\n'
def rect(x, y, w, h, c, r=0, e=""): return f'<rect x="{n1(x)}" y="{n1(y)}" width="{n1(w)}" height="{n1(h)}" rx="{n1(r)}" fill="{c}" {e}/>'
def circ(x, y, r, c, e=""): return f'<circle cx="{n1(x)}" cy="{n1(y)}" r="{n1(r)}" fill="{c}" {e}/>'
def line(d, c, w, e=""): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{n1(w)}" stroke-linecap="round" stroke-linejoin="round" {e}/>'
def g(t, b): return f'<g transform="{t}">{b}</g>'
# ---------- small things
def bag(x, y, s, body=CREAM, ink=RED, hand=None): return g(f"translate({n1(x)} {n1(y)}) scale({n1(s / 50)}) translate(-54 -52.5)", line("M44 43V38A10 10 0 0 1 64 38V43", hand or body, 4) + f'<path d="M34 42H74L77 73A4 4 0 0 1 73 77H35A4 4 0 0 1 31 73Z" fill="{body}"/>' + line("M49 50V63A5 5 0 0 1 39 63M57 50V68M68 50L57 60M61 57L69 68", ink, 4.5))
def ball(x, y, r, a=0):
    q = circ(0, 0, r, CREAM)
    for i, c in enumerate((AMB, TEAL, RED)):
        q += g(f"rotate({i * 120})", f'<path d="M0 0C{n1(r*.05)} {n1(-r*.45)} {n1(r*.42)} {n1(-r*.80)} {n1(r*.80)} {n1(-r*.60)}A{n1(r)} {n1(r)} 0 0 1 {n1(r)} 0C{n1(r*.65)} {n1(-r*.25)} {n1(r*.25)} {n1(-r*.20)} 0 0Z" fill="{c}"/>' + line(f"M0 0C{n1(r*.05)} {n1(-r*.45)} {n1(r*.42)} {n1(-r*.80)} {n1(r*.80)} {n1(-r*.60)}M{n1(r*.28)} {n1(-r*.17)}C{n1(r*.50)} {n1(-r*.45)} {n1(r*.72)} {n1(-r*.42)} {n1(r*.96)} {n1(-r*.28)}", INK, r * .05))
    return g(f"translate({n1(x)} {n1(y)}) rotate({a})", q + circ(0, 0, r, "none", f'stroke="{INK}" stroke-width="{n1(r*.06)}"'))
def kolam(x, y, w, n, a, c=CREAM, dots=(AMB, CREAM, "#8fd3b0"), sw=4): # two threads that cross, as on the banner of the store
    s = w / n; A = B = f"M{n1(x)} {n1(y)}"
    for i in range(n): k = a if i % 2 == 0 else -a; X = x + s * (i + 1); C = lambda v: f"C{n1(X - s*.64)} {n1(y - v)} {n1(X - s*.36)} {n1(y - v)} {n1(X)} {n1(y)}"; A += C(k); B += C(-k)
    return line(A, c, sw) + line(B, c, sw) + "".join(circ(x + s * (i + .5), y, a * .22, dots[i % len(dots)]) for i in range(n))
def bunting(x0, x1, y, sag, n, z=22, P=(AMB, CREAM, TEAL, RED)):
    f = lambda t: (x0 + (x1 - x0) * t, y + sag * 4 * t * (1 - t)); q = line(f"M{x0} {y}Q{n1((x0 + x1)/2)} {n1(y + sag*2)} {x1} {y}", INK, 3)
    for i in range(n): (a, b), (c, d) = f((i + .12) / n), f((i + .88) / n); q += f'<path d="M{n1(a)} {n1(b)}L{n1(c)} {n1(d)}L{n1((a + c)/2)} {n1((b + d)/2 + z*1.3)}Z" fill="{P[i % len(P)]}"/>'
    return q
def phone(x, y, w, h, body): return rect(x - 7, y - 7, w + 14, h + 14, INK, 24) + rect(x, y, w, h, CREAM, 18) + body
def row(x, y, w, c): return rect(x, y, 30, 30, c, 8) + rect(x + 40, y + 4, w - 46, 8, "#d8cfc0", 4) + rect(x + 40, y + 18, (w - 46) * .6, 7, "#e8e0d2", 3)
# ---------- the picture on the right of each banner, in a box of 420 x 300
def s_sponsor():
    return f'<path d="M-70 300C-40 274 0 258 60 258H460V300Z" fill="#d9a35b"/>' + line("M30 278H460", CREAM, 5) + rect(96, 170, 14, 94, INK, 4) + rect(290, 170, 14, 94, INK, 4) + rect(28, 52, 344, 142, INK, 12) + rect(38, 62, 324, 122, AMB, 6) + f'<path d="M250 62H356a6 6 0 0 1 6 6V178a6 6 0 0 1-6 6H206Z" fill="{RED}"/>' + text("JAHERAT", 50, 120, 41, INK) + text("ahi dekhase", 51, 156, 28, INK, 0, 700) + g("translate(301 123) scale(1.9) translate(-12 -12)", line(GL["hoard"], CREAM, 2.1)) + "".join(rect(70 + i * 88, 34, 8, 20, INK, 2) + rect(58 + i * 88, 28, 32, 10, CREAM, 4) for i in range(4)) + ball(392, 236, 34, 20)
def s_rule(): return s_sponsor()
def s_guide(): return phone(150, 34, 150, 290, rect(162, 48, 126, 62, RED, 12) + bag(225, 78, 40) + row(164, 126, 124, BLUE) + row(164, 168, 124, GREEN) + row(164, 210, 124, BROWN) + row(164, 252, 124, TEAL)) + circ(322, 112, 46, AMB) + line("M322 134V92M304 109L322 91L340 109", INK, 9) + rect(40, 128, 92, 118, CREAM, 12, f'stroke="{INK}" stroke-width="5"') + "".join(line(f"M{54} {152 + i*30}l6 6 11-12", GREEN, 5) + rect(80, 148 + i * 30, 40, 8, "#d8cfc0", 4) for i in range(3))
def s_patch():
    b = rect(-128, -36, 256, 72, "#f0c090", 36, f'stroke="{INK}" stroke-width="5"') + rect(-44, -36, 88, 72, CREAM, 6, f'stroke="{INK}" stroke-width="5"') + "".join(circ(x, y, 4.5, "#b98553") for x in (-22, 0, 22) for y in (-14, 0, 14)) + "".join(circ(s * x, y, 4, "#c9905c") for s in (-1, 1) for x in (70, 92) for y in (-10, 10))
    return phone(140, 34, 160, 290, rect(154, 50, 132, 66, RED, 12) + bag(220, 82, 42) + row(156, 132, 130, BLUE) + row(156, 176, 130, GREEN) + row(156, 220, 130, BROWN) + row(156, 262, 130, TEAL)) + g("translate(226 168) rotate(-24)", b)
def s_kit(): return rect(44, 92, 150, 150, CREAM, 34, f'stroke="{INK}" stroke-width="6"') + bag(119, 168, 92, RED, CREAM, AMB) + f'<path d="M290 44L386 78V152C386 214 344 250 290 270C236 250 194 214 194 152V78Z" fill="{GREEN}" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/>' + f'<path d="M290 44L386 78V152C386 214 344 250 290 270Z" fill="#000" opacity=".12"/>' + line("M246 156L278 190L338 122", CREAM, 20)
def s_splash(): return circ(230, 156, 186, "#f6c5b6") + circ(230, 156, 140, "#f9d5ca") + circ(230, 156, 98, "#fff6f2") + bag(230, 160, 118, RED, CREAM, AMB) + circ(92, 78, 16, TEAL) + circ(366, 66, 11, AMB) + circ(384, 226, 18, BLUE) + circ(84, 236, 12, GREEN)
def s_card():
    st = "".join(f"{'M' if i == 0 else 'L'}{n1(math.sin(i*math.pi/5)*(30 if i%2==0 else 13))} {n1(-math.cos(i*math.pi/5)*(30 if i%2==0 else 13))}" for i in range(10)) + "Z"
    c = rect(-170, -104, 340, 208, NAVY, 24, f'stroke="{CREAM}" stroke-width="6"') + ball(-106, -34, 44, 12) + rect(-44, -66, 150, 16, CREAM, 8) + rect(-44, -38, 96, 12, "#8fa0bd", 6) + rect(-144, 34, 288, 18, "#3a4a6b", 9) + rect(-144, 34, 196, 18, AMB, 9) + "".join(rect(-144 + i * 100, 66, 84, 16, "#3a4a6b", 8) for i in range(3))
    return g("translate(212 152) rotate(-7)", c) + circ(366, 82, 48, AMB, f'stroke="{INK}" stroke-width="6"') + g("translate(366 84)", f'<path d="{st}" fill="{CREAM}"/>')
def s_log():
    q = line("M84 20V290", CREAM, 8)
    for i, (c, w) in enumerate(((AMB, 262), (TEAL, 226), (GREEN, 246))): y = 62 + i * 88; q += circ(84, y, 19, c, f'stroke="{CREAM}" stroke-width="8"') + rect(126, y - 33, w, 66, CREAM, 14) + f'<path d="M130 {y - 12}L112 {y}L130 {y + 12}Z" fill="{CREAM}"/>' + rect(144, y - 17, 92, 13, INK, 6) + rect(144, y + 5, w - 40, 9, "#cfc5b4", 4)
    return q
def s_road():
    f = lambda x, y, c: line(f"M{x} {y}V{y - 66}", INK, 6) + f'<path d="M{x} {y - 66}L{x + 44} {y - 52}L{x} {y - 38}Z" fill="{c}"/>'
    return circ(330, 74, 38, AMB) + '<path d="M-130 300C-40 250 60 150 190 156C300 160 380 176 460 140V300Z" fill="#0a5745"/>' + line("M60 320C40 250 250 262 236 214C226 180 130 190 168 148C196 122 268 138 300 112", INK, 40) + line("M60 320C40 250 250 262 236 214C226 180 130 190 168 148C196 122 268 138 300 112", CREAM, 4, 'stroke-dasharray="16 16"') + f(292, 118, RED) + f(112, 176, AMB) + f(272, 244, CREAM) + ball(64, 232, 30, 30)
def s_court():
    p = lambda x, y, c: circ(x, y, 13, c, f'stroke="{INK}" stroke-width="4"')
    return rect(40, 30, 360, 240, "#d9a35b", 20) + rect(70, 58, 300, 184, "#c98d45", 0, f'stroke="{CREAM}" stroke-width="6"') + line("M220 42V258", INK, 9) + line("M170 58V242M270 58V242", CREAM, 5) + "".join(p(x, y, RED) for x, y in ((100, 90), (100, 150), (100, 210), (190, 90), (190, 150), (190, 210))) + "".join(p(x, y, TEAL) for x, y in ((340, 90), (340, 150), (340, 210), (250, 90), (250, 150), (250, 210))) + ball(220, 180, 26, 15)
def s_web():
    T = [(RED, "home"), (AMB, "star"), (TEAL, "ball"), (GREEN, "down"), (BLUE, "cam"), (PURPLE, "trophy")]
    return rect(26, 40, 388, 290, INK, 22) + rect(34, 48, 372, 290, CREAM, 16) + rect(34, 48, 372, 42, "#e8e0d2", 14) + "".join(circ(58 + i * 24, 69, 7, c) for i, c in enumerate((RED, AMB, GREEN))) + rect(140, 59, 244, 20, CREAM, 10) + "".join(rect(56 + (i % 3) * 114, 108 + (i // 3) * 96, 100, 82, c, 16) + g(f"translate({106 + (i % 3)*114} {149 + (i // 3)*96}) scale(1.8) translate(-12 -12)", line(GL[k], CREAM, 2)) for i, (c, k) in enumerate(T))
HEADS = {
    "sponsor": ("Sponsor", "JK Volleyball ma jaherat muko, badlo, kadho", TEAL, s_sponsor), "sponsor-rit": ("Sponsor ni rit", "Code, jagya, photo ane package", "#5b2a86", s_sponsor),
    "guide": ("Guide", "JK Store chalane ka poora tareeka", RED, s_guide), "patch": ("Patch", "Chhota sudhar, bina naye APK ke", BLUE, s_patch),
    "kit": ("JK Store check", "Apni app me lagane ka taiyar code", NAVY, s_kit), "splash": ("Splash kit", "Darek app nu potanu drishya, niche no bhag ek", "#fbe6e0", s_splash),
    "card": ("Game ka card", "Level, rank aur match, JK Store ki Profile me", GREEN, s_card), "changelog": ("Kya naya hai", "JK Store ka har version", BROWN, s_log),
    "roadmap": ("Roadmap", "JK Volleyball, feature by feature", "#0e6b57", s_road), "project": ("JK Volleyball", "The whole game: code, models, sounds", NAVY, s_court),
    "notes": ("Patch notes", "What each small update changed", BLUE, s_patch), "website": ("JK Store website", "Ek file badlo, akhi website badlay", "#0e5f8a", s_web)}
def head(k):
    t, sub, c, f = HEADS[k]; dark = k == "splash"; ink = "#5a1a0c" if dark else CREAM; z = 116
    while width(t, z) > 720: z -= 2
    y = 42
    while width(sub, y, 700) > 740: y -= 1
    b = rect(0, 0, 1280, 300, c) + g("translate(836 0)", f()) + text(t, 64, 138, z, ink) + text(sub, 68, 196, y, ink, 0, 700, 'opacity=".92"') + kolam(70, 246, 330, 9, 15, ink, (AMB, ink, "#8fd3b0") if not dark else (AMB, RED, TEAL), 4)
    return svg(1280, 300, f'<g clip-path="url(#r)">{b}</g>', f"{t}: {sub}", '<clipPath id="r"><rect width="1280" height="300" rx="28"/></clipPath>')
# ---------- icons, on a grid of 24
GL = dict(setup="M12 7a5 5 0 1 0 0 10a5 5 0 0 0 0-10M12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2.1 2.1M16.3 16.3l2.1 2.1M5.6 18.4l2.1-2.1M16.3 7.7l2.1-2.1", up="M12 16V4M7 9l5-5 5 5M4 16v4h16v-4", down="M12 3v12M7 10l5 5 5-5M4 20h16", info="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M12 11.500v5M12 7.800v.01",
    beta="M9 3h6M10 3v6L4.800 18a2 2 0 0 0 1.800 3h10.800a2 2 0 0 0 1.800-3L14 9V3M7.500 14.500h9", patch="M4.900 12.700l7.800-7.800a4.500 4.500 0 0 1 6.400 6.400l-7.800 7.800a4.500 4.500 0 0 1-6.400-6.400zM9 8.800l6.200 6.200M10.500 12.500v.01M12 14v.01M12 11v.01M13.500 12.500v.01", small="M3 12h11M10 8l4 4-4 4M19 5v14", two="M9.500 6H21M9.500 12H21M9.500 18H21M4 6l1 1 2-2M4 12l1 1 2-2M4 18l1 1 2-2",
    ball="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M12 12c-3-2-3-6-.500-9M12 12c3.200-1.600 6.800.300 8.600 3M12 12c-.200 3.600-3.400 6-6.800 5.800", user="M12 4a4 4 0 1 0 0 8a4 4 0 0 0 0-8M4 21c.300-4 3.600-6 8-6s7.700 2 8 6", warn="M12 4L2.800 20h18.400zM12 10v4M12 17v.01", bell="M6 17v-6a6 6 0 0 1 12 0v6l2 1.500H4zM10 21.500h4",
    photo="M5 5h14a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2M8.500 9.500v.01M3.500 17l5-4.500 4 3.500 3.500-4.500 4.800 5", count="M5 20v-7M11 20V5M17 20v-10M3 20h18", star="M12 3l2.700 5.800 6.300.800-4.600 4.300 1.200 6.300L12 17.100l-5.600 3.100 1.200-6.300L3 9.600l6.300-.800z", call="M6 3h3l2 5-2.500 1.700a11 11 0 0 0 5.800 5.800L16 13l5 2v3a3 3 0 0 1-3 3C10 21 3 14 3 6a3 3 0 0 1 3-3z",
    lang="M3.500 6h9M8 4v2M11 6c-.500 4.500-3.500 7.500-7 9M5.500 9c1 2.800 3.300 4.800 5.500 5.800M12.500 20.500L17 10l4.500 10.500M14 17h6", link="M10 14a4.200 4.200 0 0 0 6 .400l3-3a4.200 4.200 0 0 0-6-6l-1 1M14 10a4.200 4.200 0 0 0-6-.400l-3 3a4.200 4.200 0 0 0 6 6l1-1", shield="M12 3l8 3v6c0 5-3.500 7.800-8 9.300C7.500 19.800 4 17 4 12V6zM8.500 12l2.500 2.500 4.500-5", offline="M4 11.500a12 12 0 0 1 3.500-2.300M20 11.500a12 12 0 0 0-8-3.500M8 15.500a6 6 0 0 1 4-1.500M12 19v.01M4 4l16 16",
    radio="M4 10v4h3.500L13 18.500v-13L7.500 10zM16.500 9a4.200 4.200 0 0 1 0 6M19 6.500a8 8 0 0 1 0 11", diya="M3 13h18c-.500 4.200-4.200 7-9 7s-8.500-2.800-9-7zM12 10.500c-2.400-2-.800-4.500 0-7 1.800 2.400 2.600 5 0 7z", health="M3 12h4l2.300-6 4.400 12 2.300-6h5", story="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M10 8.500v7l6-3.500z", tag="M4 4h8l8.700 8.700-8 8L4 12zM8 8v.01", key="M8 11a4.500 4.500 0 1 0 0 9a4.500 4.500 0 0 0 0-9M11.200 12.300L20 3.500M16 7.500l3 3",
    play="M7 4.500v15l12.500-7.500z", check="M4 12.500l5.500 5.500L20 6.500", cal="M6 5h12a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2M4 10h16M8 3v4M16 3v4", pin="M12 21.500c-4.200-4.800-7-8.300-7-12a7 7 0 0 1 14 0c0 3.700-2.800 7.200-7 12zM12 7a2.500 2.500 0 1 0 0 5a2.500 2.500 0 0 0 0-5", box="M12 3l9 4.500v9L12 21l-9-4.500v-9zM3 7.500l9 4.500 9-4.500M12 12v9", plus="M12 4v16M4 12h16", minus="M4 12h16", cross="M5 5l14 14M19 5L5 19",
    code="M8 7l-5 5 5 5M16 7l5 5-5 5M13.500 4.500l-3 15", globe="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M3 12h18M12 3c3.600 3.400 3.600 14.600 0 18M12 3c-3.600 3.400-3.600 14.600 0 18", lock="M7 11h10a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2M8 11V8a4 4 0 0 1 8 0v3", color="M12 3a9 9 0 1 0 0 18c2.200 0 2.200-1.600 1.500-2.600-1-1.500 0-3 1.800-3h2.200A3.500 3.500 0 0 0 21 12c0-5-4-9-9-9zM7.500 12v.01M9.500 7.800v.01M14.500 7.800v.01", cam="M5 8h2.500L9 5h6l1.500 3H19a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2M12 10a3.300 3.300 0 1 0 0 6.600a3.300 3.300 0 0 0 0-6.600",
    find="M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14M16 16l5 5", home="M3 11.500L12 4l9 7.500M6 9.500V20h12V9.500M10 20v-6h4v6", trophy="M7 4h10v6a5 5 0 0 1-10 0zM7 6H3.500c0 3 1.300 5 4 5M17 6h3.500c0 3-1.300 5-4 5M12 15v4M8 20h8", road="M8 21L10.500 3M16 21L13.500 3M12 6v1.500M12 11v2M12 16.500v3", clock="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M12 7v5l3.500 2.200", ask="M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M9.500 9.500a2.600 2.600 0 1 1 3.700 2.400c-.900.400-1.200 1-1.200 1.900M12 17v.01",
    pen="M4 20l1-5L16 4l4 4L9 19zM13.500 6.500l4 4", hoard="M4 4h16v10H4zM7.500 14v7M16.500 14v7M8 9h8", eye="M2.500 12C5 7.500 8.300 5.500 12 5.500s7 2 9.500 6.500c-2.500 4.500-5.800 6.500-9.500 6.500S5 16.500 2.500 12zM12 9a3 3 0 1 0 0 6a3 3 0 0 0 0-6", many="M9 5a3.500 3.500 0 1 0 0 7a3.500 3.500 0 0 0 0-7M2.500 20c.300-3.500 3-5 6.500-5s6.200 1.500 6.500 5M15.500 5.300a3.500 3.500 0 0 1 0 6.400M18 15.300c2 .700 3.200 2.200 3.500 4.700", card="M5 5h14a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2M3 10h18M7 15h4", mic="M12 3a3 3 0 0 0-3 3v5a3 3 0 0 0 6 0V6a3 3 0 0 0-3-3M5 11a7 7 0 0 0 14 0M12 18v3",
    court="M3 5h18v14H3zM12 3v18M8.500 5v14M15.500 5v14", new="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.500 2.500M15.500 15.500L18 18M6 18l2.500-2.500M15.500 8.500L18 6", gift="M4 9h16v4H4zM5.500 13v8h13v-8M12 9v12M12 9C9 9 7 7.500 7.500 5.500S11.500 4 12 9c.500-5 4-5.500 4.500-3.500S15 9 12 9", save="M5 4h11l4 4v12H5zM8 4v5h7V4M8 20v-6h8v6", robot="M6 8h12a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2M12 8V4M9 13v.01M15 13v.01M9 16.500h6", heart="M12 20C6 15.500 3 12.500 3 9a4.500 4.500 0 0 1 9-1 4.500 4.500 0 0 1 9 1c0 3.500-3 6.500-9 11z", cloud="M7 18a4 4 0 0 1-.500-8A6 6 0 0 1 18 9.500a4.300 4.300 0 0 1-.500 8.500z")
COL = {RED: "up radio story new heart play photo cross home", AMB: "warn star diya trophy key gift", TEAL: "two ball patch pin eye court pen small save", GREEN: "check shield down health plus call cam", BLUE: "info user lang link globe find card cloud offline", PURPLE: "beta bell color hoard mic robot tag", BROWN: "box clock cal code road count many minus", NAVY: "setup lock ask"}
def icon(k): c = next(c for c, v in COL.items() if k in v.split()); ink = INK if c == AMB else CREAM; return svg(64, 64, rect(0, 0, 64, 64, c, 17) + g("translate(32 32) scale(1.62) translate(-12 -12)", line(GL[k], ink, 2.3)), k)
def button(t, ic, c, big=True):
    h, z = (56, 25) if big else (44, 20); ink = INK if c in (AMB, CREAM) else CREAM; w = h * .98 + width(t, z, 700) + h * .36
    return svg(w, h, rect(0, 0, w, h, c, h * .30) + g(f"translate({n1(h * .52)} {h / 2}) scale({n1(h / 44)}) translate(-12 -12)", line(GL[ic], ink, 2.6)) + text(t, h * .92, h / 2 + z * .33, z, ink, 0, 700), t)
BTN = {"photo": ("Photo ma joi ne muko", "photo", RED), "navo": ("Sidhu form", "plus", GREEN), "badlo": ("Badlo", "pen", TEAL), "tarikh": ("Tarikh", "cal", BROWN), "umero": ("Jagya umero", "pin", PURPLE), "hatavo": ("Jagya kadho", "minus", NAVY), "kadho": ("Sponsor kadho", "cross", RED),
    "download": ("Download karo", "down", RED), "website": ("Website", "globe", TEAL), "kholo": ("Website kholo", "globe", TEAL), "form": ("Form kholo", "pen", GREEN)}
NAV = {"n-store": ("JK Store", "home", NAVY), "n-guide": ("Guide", "two", NAVY), "n-sponsor": ("Sponsor", "hoard", NAVY), "n-patch": ("Patch", "patch", NAVY), "n-kit": ("Kit", "code", NAVY), "n-new": ("Kya naya hai", "new", NAVY), "n-road": ("Roadmap", "road", NAVY), "n-web": ("Website", "globe", NAVY)}
# ---------- a sponsor's board, the same as in the game (src/adart.gd, kind 0)
def rgb(s): return tuple(int(s.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
def hx(c): return "#" + "".join(f"{round(max(0, min(1, v)) * 255):02x}" for v in c)
def lum(c): return .2126 * c[0] + .7152 * c[1] + .0722 * c[2]
def dk(c, k): return tuple(v * (1 - k) for v in c)
def lt(c, k): return tuple(v + (1 - v) * k for v in c)
def on(c): return INK if lum(c) > .50 else CREAM
def mark(k, x, y, r, c, b):
    L = lambda P, w=.16: f'<path d="M{"L".join(f"{n1(a)} {n1(e)}" for a, e in P)}" fill="none" stroke="{c}" stroke-width="{n1(w)}" stroke-linecap="round" stroke-linejoin="round"/>'
    F = lambda P, q=c: f'<path d="M{"L".join(f"{n1(a)} {n1(e)}" for a, e in P)}Z" fill="{q}"/>'
    Q = lambda X, Y, w, h, q=c, a=.12: f'<rect x="{X}" y="{Y}" width="{w}" height="{h}" rx="{min(a, w / 2, h / 2)}" fill="{q}"/>'
    C = lambda X, Y, q, col=c: f'<circle cx="{X}" cy="{Y}" r="{q}" fill="{col}"/>'
    def A(X, Y, q, a0, a1, w=.14): p = lambda a: f"{n1(X + math.cos(a) * q)} {n1(Y + math.sin(a) * q)}"; return f'<path d="M{p(a0)}A{q} {q} 0 {1 if a1 - a0 > math.pi else 0} 1 {p(a1)}" fill="none" stroke="{c}" stroke-width="{w}"/>'
    O_ = lambda X, Y, q, w: f'<circle cx="{X}" cy="{Y}" r="{q}" fill="none" stroke="{c}" stroke-width="{w}"/>'
    P = math.pi; mix = hx(tuple(u + (v - u) * .45 for u, v in zip(rgb(c), rgb(b))))
    q = {"shop": lambda: Q(-.78, -.05, 1.56, .90, c, .05) + Q(-.50, .25, .42, .60, b, .03) + Q(.08, .22, .46, .34, b, .03) + "".join(F([(-.95 + i * .475, -.10), (-.475 + i * .475, -.10), (-.40 + i * .40, -.80), (-.80 + i * .40, -.80)], c if i % 2 == 0 else mix) for i in range(4)),
        "phone": lambda: Q(-.48, -.95, .96, 1.90, c, .18) + Q(-.37, -.72, .74, 1.30, b, .05) + C(0, .76, .09, b),
        "tower": lambda: L([(-.42, .92), (0, -.25), (.42, .92)], .15) + L([(-.22, .38), (.22, .38)], .13) + C(0, -.42, .15) + "".join(A(0, -.42, .42 + i * .32, s - .75, s + .75) for i in range(2) for s in (0, P)),
        "food": lambda: L([(-.45, -.90), (-.45, .90)], .17) + L([(-.70, -.28), (-.20, -.28)], .12) + L([(.45, .90), (.45, -.10)], .17) + F([(.45, -.95), (.72, -.60), (.68, .05), (.36, .05), (.36, -.9)]) + "".join(L([(-.70 + i * .25, -.90), (-.70 + i * .25, -.3)], .10) for i in range(3)),
        "tea": lambda: Q(-.72, -.25, 1.10, .95, c, .25) + A(.44, .14, .26, -P / 2, P / 2) + "".join(L([(-.45 + i * .28, -.42), (-.38 + i * .28, -.62), (-.48 + i * .28, -.80), (-.40 + i * .28, -.98)], .09) for i in range(3)),
        "shirt": lambda: F([(-.30, -.80), (.30, -.80), (.98, -.42), (.72, .02), (.52, -.10), (.52, .88), (-.52, .88), (-.52, -.10), (-.72, .02), (-.98, -.42)]) + C(0, -.84, .24, b),
        "book": lambda: F([(-.95, -.62), (-.06, -.42), (-.06, .72), (-.95, .52)]) + F([(.95, -.62), (.06, -.42), (.06, .72), (.95, .52)]) + "".join(f'<path d="M{s * .24} {-.10 + i * .28}L{s * .78} {-.22 + i * .28}" stroke="{b}" stroke-width=".08"/>' for i in range(2) for s in (1, -1)),
        "plus": lambda: Q(-.28, -.88, .56, 1.76, c, .10) + Q(-.88, -.28, 1.76, .56, c, .10),
        "cut": lambda: L([(-.42, .42), (.62, -.86)], .15) + L([(.42, .42), (-.62, -.86)], .15) + O_(-.52, .62, .28, .15) + O_(.52, .62, .28, .15),
        "wheel": lambda: O_(0, 0, .76, .28) + C(0, 0, .20) + "".join(L([(math.cos(2 * P * i / 5 - P / 2) * s, math.sin(2 * P * i / 5 - P / 2) * s) for s in (.18, .66)], .11) for i in range(5)),
        "gem": lambda: F([(-.55, -.62), (.55, -.62), (.95, -.16), (0, .90), (-.95, -.16)]) + f'<path d="M-.9 -.16H.9" stroke="{b}" stroke-width=".07"/><path d="M-.3 -.16L0 .84L.3 -.16" fill="none" stroke="{b}" stroke-width=".06"/>',
        "gym": lambda: Q(-.55, -.10, 1.10, .20, c, .02) + "".join(Q(s * .52 - .13, -.62, .26, 1.24, c, .08) + Q(s * .82 - .10, -.38, .20, .76, c, .08) for s in (-1, 1)),
        "home": lambda: F([(0, -.92), (1, -.02), (-1, -.02)]) + Q(-.66, -.06, 1.32, .92, c, .03) + Q(-.20, .28, .40, .58, b, .03),
        "party": lambda: "".join(C(X, Y, z) + f'<path d="M{X} {n1(Y + z)}L0 .95" stroke="{c}" stroke-width=".06"/>' for X, Y, z in ((-.45, -.35, .36), (.42, -.45, .40), (0, .05, .34))),
        "tool": lambda: L([(-.62, .66), (.28, -.24)], .30) + A(.46, -.44, .38, -.15, P * 1.62, .22),
        "call": lambda: L([(-.62, -.72), (-.50, -.05), (-.05, .50), (.72, .62)], .34) + C(-.55, -.62, .30) + C(.64, .55, .30)}.get(k, lambda: F([(math.cos(-P / 2 + P * i / 5) * (1 if i % 2 == 0 else .44), math.sin(-P / 2 + P * i / 5) * (1 if i % 2 == 0 else .44)) for i in range(10)]))()
    return g(f"translate({n1(x)} {n1(y)}) scale({n1(r)})", q)
def ghash(s): h = 5381; [h := (h * 33 + ord(c)) & 0xffffffff for c in s]; return h
def board(e, W=1024, H=512):
    c1, c2 = rgb(e.get("c1") or "0e7c86"), rgb(e.get("c2") or "f5a524"); ink, ink2 = on(c1), on(c2); C1, C2 = hx(c1), hx(c2); nm, ln, off, ph = (str(e.get(k) or "") for k in ("name", "line", "off", "ph")); ST = ("band", "rays", "card", "bold"); st = e.get("st") if e.get("st") in ST else ST[ghash(nm) % 4]; o = []; a = o.append
    def fit(s, z, w, wt=800):
        q = int(z)
        while q > 6 and width(s, q, wt) > w: q -= 1 if q < 40 else 2
        return q
    def tx(s, x, y, z, w, c, al=1, wt=800, sh=0.0, op=1):
        if not s: return
        q = fit(s, z, w, wt)
        if sh: a(text(s, x + q * .035 * sh, y + q * .34 + q * .055 * sh, q, "#000", al, wt, 'opacity=".34"'))
        a(text(s, x, y + q * .34, q, c, al, wt, f'opacity="{op}"' if op < 1 else ""))
    def name(s, x, y, h, w, c, sh=1.0):
        one = fit(s, h, w); P = s.split()
        if len(P) > 1 and one < h * .66:
            best, i = max((min(fit(" ".join(P[:i]), h * .52, w), fit(" ".join(P[i:]), h * .52, w)), -i) for i in range(1, len(P))); i = -i
            if best > one * 1.15: tx(" ".join(P[:i]), x, y - best * .50, best, w, c, 1, 800, sh); tx(" ".join(P[i:]), x, y + best * .54, best, w, c, 1, 800, sh); return
        tx(s, x, y, h, w, c, 1, 800, sh)
    poly = lambda P, c, op=1: a(f'<path d="M{"L".join(f"{n1(x)} {n1(y)}" for x, y in P)}Z" fill="{c}"' + (f' opacity="{op}"' if op < 1 else "") + "/>")
    def burst(x, y, r, s, c):
        P = [(x + math.cos(2 * math.pi * i / 32) * r * (1 if i % 2 == 0 else .86), y + math.sin(2 * math.pi * i / 32) * r * (1 if i % 2 == 0 else .86)) for i in range(32)]; poly([(u + r * .05, v + r * .07) for u, v in P], "#000", .30); poly(P, c); k = on(rgb(c)); a(circ(x, y, r * .76, "none", f'stroke="{k}" stroke-opacity=".55" stroke-width="{n1(r * .035)}"')); T = s.split()
        if len(T) > 1: tx(T[0], x, y - r * .22, r * .66, r * 1.30, k); tx(" ".join(T[1:]), x, y + r * .32, r * .42, r * 1.26, k)
        else: tx(s, x, y, r * .66, r * 1.36, k)
    def call(x, y, h, s, bg): z = int(h * .66); l = width(s, z) + h * 1.5; x0 = x - l / 2; k = on(rgb(bg)); a(rect(x0, y - h / 2, l, h, bg, h / 2)); a(mark("call", x0 + h * .62, y, h * .30, k, bg)); a(text(s, x0 + h * 1.08, y + z * .35, z, k))
    def badge(x, y, r, bg, k): a(circ(x + r * .05, y + r * .07, r, "#000", 'opacity=".26"')); a(circ(x, y, r, bg)); a(mark(str(e.get("ic") or "star"), x, y, r * .62, k, bg))
    a(rect(0, 0, W, H, "url(#g)"))
    if st == "band":
        k, s = .66, H * .34; poly([(W*k + s/2, 0), (W, 0), (W, H), (W*k - s/2, H)], C2); poly([(W*k + s/2 - W*.030, 0), (W*k + s/2 - W*.014, 0), (W*k - s/2 - W*.014, H), (W*k - s/2 - W*.030, H)], ink, .92)
    elif st == "rays":
        x, y = W * .5, H * .46; d = lambda u: (x + math.cos(u) * W, y + math.sin(u) * W)
        for i in range(14): u = 2 * math.pi * i / 14; poly([(x, y), d(u), d(u + .20)], C2 if i % 2 == 0 else ink, .17 if i % 2 == 0 else .08)
        a(rect(0, 0, W, H * .035, C2)); a(rect(0, H * .965, W, H * .035, C2))
    elif st == "card":
        a(rect(0, 0, W, H, C2))
        for i in range(12): u = W * (i / 6 - .2); poly([(u, H), (u + W * .08, H), (u + W * .08 + H, 0), (u + H, 0)], hx(dk(c2, .12)), .6)
    else:
        for j in range(7):
            for i in range(16): r = H * .040 * (1 - j / 7); a(circ(W * (i + (j % 2) * .5) / 15, H - j * H * .062, r, C2, 'opacity=".42"'))
        poly([(0, 0), (W * .20, 0), (0, H * .42)], C2); poly([(W, H), (W * .82, H), (W, H * .62)], C2)
    low = bool(ph); y = H * (.40 if ln or low else .50); hot = RED if lum(c2) > .3 else "#ffd34d"
    if st == "band":
        name(nm, W * .335, y, H * .36, W * .56, ink); tx(ln, W * .335, H * (.645 if low else .685), H * .135, W * .49, ink, 1, 700, 0, .95)
        if low: call(W * .335, H * .855, H * .145, ph, C2)
        badge(W * .845, H * (.66 if off else .50), H * (.20 if off else .25), C1, ink)
        if off: burst(W * .845, H * .27, H * .235, off, hot)
    elif st == "rays":
        name(nm, W * (.49 if off else .59), y + H * .02, H * .36, W * (.58 if off else .74), ink, 1.4)
        if ln: z = fit(ln, H * .125, W * .74, 700); l = width(ln, z, 700) + H * .16; yy = H * (.675 if low else .72); poly([(W/2 - l/2 + H*.03, yy - H*.085), (W/2 + l/2 + H*.03, yy - H*.085), (W/2 + l/2 - H*.03, yy + H*.085), (W/2 - l/2 - H*.03, yy + H*.085)], C2); tx(ln, W/2, yy, z, W * .74, ink2, 1, 700)
        if low: call(W * .5, H * .865, H * .13, ph, CREAM if ink == CREAM else INK)
        badge(W * .105, H * .30, H * .15, C2, ink2)
        if off: burst(W * .885, H * .27, H * .225, off, C2)
    elif st == "card":
        x, yy, w, h = W * .045, H * .085, W * .91, H * .83; a(rect(x + H * .015, yy + H * .02, w, h, "#000", H * .07, 'opacity=".25"')); a(rect(x, yy, w, h, "#fffdf7", H * .07)); d = C1 if lum(c1) < .62 else hx(dk(c1, .55)); badge(W * .185, H * (.44 if low else .50), H * .205, C1, ink)
        name(nm, W * .60, y, H * .32, W * .60, d, 0.0); tx(ln, W * .60, H * (.625 if low else .66), H * .125, W * .60, "#29363d", 1, 700)
        if low: call(W * .60, H * .80, H * .135, ph, C1)
        if off: burst(W * .915, H * .16, H * .165, off, RED if c1[0] < .6 else "#0f6b3c")
    else:
        name(nm, W * .5, y + H * .01, H * .50, W * (.70 if off else .90), ink, 1.6); tx(ln, W * .5, H * (.69 if low else .735), H * .14, W * .80, C2 if abs(lum(c2) - lum(c1)) > .22 else ink, 1, 700)
        if low: call(W * .5, H * .865, H * .13, ph, C2)
        badge(W * .075, H * .155, H * .115, C1, ink)
        if off: burst(W * .90, H * .25, H * .22, off, C2)
    return svg(W, H, f'<g clip-path="url(#r)">{"".join(o)}</g>', f"{nm} nu board", f'<linearGradient id="g" x2="1" y2="1"><stop stop-color="{hx(lt(c1, .05))}"/><stop offset=".5" stop-color="{C1}"/><stop offset="1" stop-color="{hx(dk(c1, .30))}"/></linearGradient><clipPath id="r"><rect width="{W}" height="{H}" rx="24"/></clipPath>')
def all_():
    O.mkdir(parents=True, exist_ok=True); w = lambda n, s: (O / (n + ".svg")).write_text(s, "utf-8")
    for k in HEADS: w("head-" + k, head(k))
    for k in GL: w("i-" + k, icon(k))
    for k, v in BTN.items(): w("b-" + k, button(*v))
    for k, v in NAV.items(): w(k, button(*v, False))
    w("kolam", svg(720, 40, kolam(4, 20, 712, 19, 14, RED, (AMB, TEAL, RED), 3.5), "Kolam"))
    w("tick", svg(40, 40, circ(20, 20, 18, GREEN) + line("M12 20.500l5.500 5.500L28.500 14.500", CREAM, 4.2), "ha")); w("chip-khali", svg(78, 34, rect(0, 0, 78, 34, GREEN, 11) + text("Khali", 39, 24, 21, CREAM, 1, 700), "Khali"))
    w("khali", board({"name": "Tamari jaherat", "line": "Aa jagya khali che", "c1": "0e7c86", "c2": "f5a524", "ic": "shop", "st": "band"}))
if __name__ == "__main__": all_()
