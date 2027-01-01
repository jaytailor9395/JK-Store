#!/usr/bin/env python3
"""JK Volleyball sponsor na button. docs/SPONSOR.md par button > GitHub nu form > Create. Form malta workflow "Sponsor button" aa file chalave che.
   vb_button.py forms   : .github/ISSUE_TEMPLATE na form fari banavo (niche ni yaadi badlo pachhi)
   vb_button.py page    : docs/SPONSOR.md fari banavo (chalu sponsor ane emna button)
   vb_button.py issue   : BODY ane TITLE (env) vala form nu kaam karo, javab reply.md ma"""
import datetime, hashlib, html, io, json, os, pathlib, re, subprocess, sys, urllib.parse, urllib.request
R = pathlib.Path(__file__).resolve().parent.parent; D = R / "store/com.jk.volleyball"; F = D / "sponsors.json"; REPO = "https://github.com/jaytailor9395/JK-Store"
sys.path.insert(0, str(R / "tools")); from vb_sponsor import PLACES
try: import md_art # sponsor nu board dorva (fonttools, uharfbuzz). Na hoy to page board vagar bane che
except Exception as e: md_art = None; print("board vagar:", e)
WEB = "https://jaytailor9395.github.io/sponsor/"
RAW = "https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/"
IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30)); SAME = "Jate pasand karo (chalu sponsor ma: pehla jevu)"
SIGN = {"Dukan": "shop", "Mobile": "phone", "Network, internet": "tower", "Khavanu, hotel": "food", "Cha, coffee": "tea", "Kapda": "shirt", "Class, school": "book", "Medical, doctor": "plus", "Salon, parlour": "cut", "Gadi, garage": "wheel", "Zaverat": "gem", "Gym": "gym", "Makan, property": "home", "Event, party": "party", "Repair, service": "tool", "Star (koi pan)": "star"}
STYLE = {"Patto": "band", "Kiran": "rays", "Card (safed)": "card", "Motu naam": "bold"}
COLOR = {"Lilo-vadli ane narangi": "0e7c86 f5a524", "Lal ane pilo": "b3261e ffd34d", "Blue ane pilo": "1849a9 ffc12e", "Lilo ane pilo": "0f6b3c f7e35a", "Jambli ane narangi": "5b2a86 ffb13d", "Kalo ane firozi": "101a24 35d0c0", "Narangi ane maroon": "f2a100 7a1414", "Safed ane lal": "f7f3ea c8321a"}
WAY = {"Sarke": "slide", "Upar jay": "roll", "Patti fare": "flip", "Dhime badlay": "fade", "Trasu kapay": "wipe", "Vachche thi khule": "open", "Khana": "tiles"}
DAYS = {"1 divas": 1, "7 divas": 7, "15 divas": 15, "30 divas": 30, "3 mahina": 90, "1 varas": 365}; EVER = "Hamesha"; DATE = "Niche chhelli tarikh lakhi che"; KEEP = "Tarikh na badlo (khali chalu sponsor mate)"
NAME = {"wall": "Building par mota board", "ring": "Medan ni chare baju", "floor": "Jamin par", "led": "Moti screen", "hand": "Public na hath ma banner", "flag": "Public na zanda", "ump": "Umpire pase", "gate": "Gate pase", "start": "Match sharu thay tyare", "break": "Time-out ma", "replay": "Replay ma", "result": "Match puri thay tyare"}
WHEN = {"wall": "6 board, akhi match", "ring": "11 thi 15 board, akhi match", "floor": "4 jagya, akhi match", "led": "3 screen, be rally vachche", "hand": "4 banner, akhi match", "flag": "Ghana zanda, akhi match", "ump": "1 board, akhi match", "gate": "2 board, andar aavta", "start": "Akhu card, darek match", "break": "Card ane 3 screen, darek break", "replay": "Upar no patto, darek replay", "result": "Result na pana par, darek match"}
SHORT = {"wall": "Building", "ring": "Chare baju", "floor": "Jamin", "led": "Screen", "hand": "Banner", "flag": "Zanda", "ump": "Umpire", "gate": "Gate", "start": "Match sharu", "break": "Time-out", "replay": "Replay", "result": "Match puri"}
TICK = {NAME[k] + (f" ({n} board)" if n > 1 else ""): k for k, n in PLACES.items()}
SOME = {f"{NAME[k]}: khali {n}": f"{k}:{n}" for k, N in (("wall", (1, 2, 3)), ("ring", (3, 5, 8)), ("floor", (1, 2)), ("hand", (1, 2)), ("led", (1, 2)), ("gate", (1,))) for n in N}
SMALL = "gate ump floor"; MID = SMALL + " ring hand flag"; BIG = MID + " wall led replay"
ASIS = "Badhi jagya (chalu sponsor ma: pehla jevi)"; OWN = "Custom: niche tick karu chu"
PACK = {"Nanu: gate + umpire + jamin": SMALL, "Madhyam: Nanu + medan ni chare baju + banner + zanda": MID, "Motu: Madhyam + building + moti screen + replay": BIG, "Badhi 12 jagya": "all"}
LAB = {"paket": "Kai jagya (package)", "jagya": "Jagya", "thodi": "Akhi nahi, thodi j", "naam": "Naam", "line": "Nani line", "offer": "Offer no gol sikko", "phone": "Phone number", "nishan": "Dukan nu nishan", "design": "Design", "rang": "Rang", "badlav": "Board kai rite badlay", "ketla": "Ketla time sudhi", "sudhi": "Chhelli tarikh", "link": "Link", "photo": "Potanu banner ke logo", "code": "Game no code", "kya": "Jagya (code)"}
class Stop(Exception): pass
def load(): return json.loads(F.read_text("utf-8"))
def now(): return datetime.datetime.now(IST).replace(tzinfo=None)
# ---------- forms
def q(s): return json.dumps(s, ensure_ascii=False)
def inp(i, desc="", ph="", must=False, kind="input"): return f"  - type: {kind}\n    id: {i}\n    attributes:\n      label: {q(LAB[i])}\n" + (f"      description: {q(desc)}\n" if desc else "") + (f"      placeholder: {q(ph)}\n" if ph else "") + (f"    validations:\n      required: true\n" if must else "")
def drop(i, opts, desc="", must=False, first=True): return f"  - type: dropdown\n    id: {i}\n    attributes:\n      label: {q(LAB[i])}\n" + (f"      description: {q(desc)}\n" if desc else "") + "      options:\n" + "".join(f"        - {q(o)}\n" for o in opts) + ("      default: 0\n" if first else "") + ("    validations:\n      required: true\n" if must else "")
def ticks(desc, must=False): return f"  - type: checkboxes\n    id: jagya\n    attributes:\n      label: {q(LAB['jagya'])}\n      description: {q(desc)}\n      options:\n" + "".join(f"        - label: {q(t)}\n" for t in TICK)
def some(desc): return f"  - type: dropdown\n    id: thodi\n    attributes:\n      label: {q(LAB['thodi'])}\n      description: {q(desc)}\n      multiple: true\n      options:\n" + "".join(f"        - {q(t)}\n" for t in SOME)
def md(t): t = f"![Sponsor]({RAW}md/head-sponsor.svg)\n\n" + t; return f"  - type: markdown\n    attributes:\n      value: {q(t)}\n"
def head(n, d, t): return f"# tools/vb_button.py forms thi bane che, hathe na badlo\nname: {q(n)}\ndescription: {q(d)}\ntitle: {q(t)}\nbody:\n"
def forms():
    T = R / ".github/ISSUE_TEMPLATE"; T.mkdir(parents=True, exist_ok=True); when = list(DAYS) + [EVER, DATE, KEEP]; w = "Fakt Jay na account thi moklelu form chale che. Bharo ane niche **Create** dabavo. 1 minute ma ahi j javab aavse."
    (T / "sponsor.yml").write_text(head("Sponsor muko ke badlo", "JK Volleyball ma navi jaherat, ke chalu jaherat ma fer", "Sponsor muko") + md(w) + inp("naam", "Board par je dekhase. Chalu sponsor badalvo hoy to e j naam rakho", "Shree Mobile", True) + drop("ketla", when, "Aaje hamna thi sharu", True, False) + drop("paket", [ASIS] + list(PACK) + [OWN], "Ketla paisa aapya e pramane pasand karo") + ticks("Custom mate tick karo. Package pasand karyu hoy to tick kareli jagya upar thi vadhara ni ganase") + some("Jem ke 6 mathi 2 j building board. Khali rakho to akhi jagya") + inp("line", "", "Repair ane recharge, Utran") + inp("offer", "Khali = nahi", "20% off") + inp("phone", "Khali = nahi. Badha ne dekhase", "98250 00000") + drop("nishan", [SAME] + list(SIGN)) + drop("rang", [SAME] + list(COLOR)) + drop("design", [SAME] + list(STYLE)) + drop("badlav", [SAME] + list(WAY)) + inp("sudhi", "Khali 'Niche chhelli tarikh lakhi che' pasand karyu hoy to", "31-1-2027 10:00") + inp("link", "Website ke WhatsApp: https://wa.me/91...", "https://") + inp("photo", "Hoy to j: ahi photo umero (aado, 2:1). Photo muko to lakheli design ni jagya e e j dekhase", kind="textarea") + inp("code", "Game > Screen > Sponsor > Jaherat banavo > Code copy. Code hoy to rang, design ane nishan pasand karvani jarur nathi", "JKAD|..."), "utf-8")
    (T / "sponsor-photo.yml").write_text(head("Sponsor photo par thi", "Website na Sponsor page mathi: badhu pehle thi bharelu ave che", "Sponsor muko") + md(f"Aa form [Sponsor page]({WEB}) mathi bharelu ave che. Naam ane divas joi lo, pachi **Create** dabavo. " + w) + inp("naam", "", "Shree Mobile", True) + inp("ketla", "1 divas, 7 divas, 15 divas, 30 divas, 3 mahina, 1 varas ke Hamesha", "30 divas", True) + inp("kya", "Photo ma pasand kareli jagya. wall:2 etle building na 2 j board. Badhi 12 mate: badhi", "gate ump floor", True) + inp("line", "", "Repair ane recharge, Utran") + inp("offer", "Khali = nahi", "20% off") + inp("phone", "Khali = nahi. Badha ne dekhase", "98250 00000") + inp("code", "Rang, nishan ane design. Aa em j rehva do", "JKAD|..."), "utf-8")
    (T / "sponsor-tarikh.yml").write_text(head("Sponsor ni tarikh badlo", "Chalu sponsor ne vadhare ke ochha divas rakho", "Sponsor tarikh") + md(w) + inp("naam", "", "Shree Mobile", True) + drop("ketla", list(DAYS) + [EVER, DATE], "Hamna thi ganay che", True, False) + inp("sudhi", "Khali 'Niche chhelli tarikh lakhi che' pasand karyu hoy to", "31-1-2027 10:00"), "utf-8")
    (T / "sponsor-jagya-umero.yml").write_text(head("Sponsor ne jagya umero", "Chalu sponsor ne vadhare jagya aapo", "Sponsor jagya umero") + md("Je umervi hoy e j tick karo. Je pehla thi che e em ne em rahese. " + w) + inp("naam", "", "Shree Mobile", True) + ticks("Khali navi jagya tick karo") + some("Jem ke 6 mathi 2 j building board. Akhi jagya ne ochhi karvi hoy to pan ahi thi"), "utf-8")
    (T / "sponsor-jagya-kadho.yml").write_text(head("Sponsor ni jagya kadho", "Chalu sponsor ni amuk jagya kadhi nakho", "Sponsor jagya kadho") + md("Je kadhvi hoy e j tick karo. Baki ni em ne em rahese. " + w) + inp("naam", "", "Shree Mobile", True) + ticks("Khali kadhvani jagya tick karo"), "utf-8")
    (T / "sponsor-kadho.yml").write_text(head("Sponsor kadho", "JK Volleyball mathi jaherat kadhi nakho", "Sponsor kadho") + md("Naam barabar hoy to niche **Create** dabavo. " + w) + inp("naam", "", "Shree Mobile", True), "utf-8")
    (T / "config.yml").write_text("blank_issues_enabled: true\n")
# ---------- page
def url(t, **k): return f"{REPO}/issues/new?" + urllib.parse.urlencode({"template": t, **{a: b for a, b in k.items() if b}}, quote_via=urllib.parse.quote)
def nice(s):
    if not s: return "hamesha"
    d = datetime.datetime.fromisoformat(s); return f"{d.day}-{d.month}-{d.year}" + (d.strftime(" %H:%M") if "T" in s else "")
def over(e): t = e.get("to", ""); return bool(t) and now() >= (datetime.datetime.fromisoformat(t) if "T" in t else datetime.datetime.fromisoformat(t) + datetime.timedelta(days=1))
def at(e): return {k: PLACES[k] for k in PLACES} if "at" not in e else {k: min(int(n or 99), PLACES[k]) for k, _, n in (x.partition(":") for x in e["at"]) if k in PLACES}
def said(P): return "badhi 12" if P == PLACES else ", ".join(NAME[k] + (f" ({P[k]} board)" if P[k] < PLACES[k] else "") for k in PLACES if k in P)
def flat(P): return " ".join(f"{k}:{n}" for k, n in P.items())
def cell(s): return re.sub(r"([\\|`*_<>\[\]])", r"\\\1", str(s))
def pic(f, w="", alt="", h=""): return f'<picture><img src="{f}"' + (f' width="{w}"' if w else "") + (f' height="{h}"' if h else "") + f' alt="{html.escape(alt, True)}"></picture>' # picture ma hoy to dabava thi photo khulto nathi
def head2(ic, t): return f'## <picture><img src="md/i-{ic}.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;{t}'
NAV = '<p align="center">' + " ".join(f'<a href="{u}">{pic(f"md/{f}.svg", alt=t, h="34")}</a>' for f, t, u in (("n-store", "JK Store", "../README.md"), ("n-guide", "Guide", "GUIDE.md"), ("n-road", "Roadmap", "../store/com.jk.volleyball/ROADMAP.md"), ("n-web", "Website", "https://jaytailor9395.github.io/"))) + "</p>"
def boards(): # darek sponsor nu board docs/ads ma; naam ma lakhan no hash, etle junu chitra kyarey na dekhay
    A = R / "docs/ads"; A.mkdir(exist_ok=True); M = {}
    for e in load()["list"]:
        if e.get("img") or not md_art: continue
        try: t = md_art.board(e)
        except Exception as x: print("board na banyu:", repr(x)); continue
        M[e["name"]] = f = "a-" + hashlib.sha256(t.encode()).hexdigest()[:12] + ".svg"; (A / f).write_text(t, "utf-8")
    for f in A.glob("a-*.svg"):
        if f.name not in M.values(): f.unlink()
    return M
def page():
    B = lambda f, alt, u: f'<a href="{u}">{pic(f"md/b-{f}.svg", alt=alt, h="44")}</a>'; L = load()["list"]; M = boards(); V = [e for e in L if not over(e)]
    o = [f'<p align="center">{pic("md/head-sponsor.svg", "100%", "Sponsor: JK Volleyball ma jaherat muko, badlo, kadho")}</p>', "", NAV, "", '<p align="center">Photo dabavo, dukan nu naam lakho, photo ma j dekhase. Pachi bharelu form khulse, niche <b>Create</b> dabavo.<br>1 minute ma thai jase, 5-10 minute ma game ma dekhase.</p>', "", f'<p align="center">{B("photo", "Photo ma joi ne muko", WEB + "#malik")} {B("navo", "Sidhu form", url("sponsor.yml", title="Sponsor muko"))}</p>', "", f'<p align="center"><sub>Customer ne aa link moklo. E pote naam lakhi ne photo ma juve, pachi bharelu form WhatsApp par moklse:<br><a href="{WEB}">{WEB}</a></sub></p>', "", head2("hoard", "Chalu sponsor"), ""]
    for e in V + [e for e in L if over(e)]:
        end = over(e); n = e["name"]; src = f"../store/com.jk.volleyball/sponsors/{e['img']}" if e.get("img") else f"ads/{M[n]}" if n in M else ""
        o += [f"### {cell(n)}" + (" (puro thai gayo)" if end else ""), ""] + ([f'<p align="center">{pic(src, "480", n + " nu board")}</p>', ""] if src else [])
        X = lambda k: html.escape(str(e.get(k, "")))
        o += ["<table>"] + [f"<tr><td><b>{a}</b></td><td>{b}</td></tr>" for a, b in (("Line", X("line")), ("Offer", X("off")), ("Phone", X("ph")), ("Sharu", nice(e["from"]) if e.get("from", "")[:10] > now().date().isoformat() else ""), ("Puro thayo" if end else "Kya sudhi", nice(e.get("to", "")).capitalize()), ("Jagya", said(at(e)).capitalize())) if b] + ["</table>", ""]
        o += ['<p align="center">' + " ".join((B("badlo", "Badlo", url("sponsor.yml", title=f"Sponsor badlo: {n}", naam=n, line=e.get("line"), offer=e.get("off"), phone=e.get("ph"), link=e.get("link"))), B("tarikh", "Tarikh", url("sponsor-tarikh.yml", title=f"Sponsor tarikh: {n}", naam=n)), B("umero", "Jagya umero", url("sponsor-jagya-umero.yml", title=f"Sponsor jagya umero: {n}", naam=n)), B("hatavo", "Jagya kadho", url("sponsor-jagya-kadho.yml", title=f"Sponsor jagya kadho: {n}", naam=n)), B("kadho", "Sponsor kadho", url("sponsor-kadho.yml", title=f"Sponsor kadho: {n}", naam=n)))) + "</p>", ""]
    if not L: o += [f'<p align="center">{pic("md/khali.svg", "420", "Tamari jaherat: aa jagya khali che")}<br>Hamna koi sponsor nathi. Badhi 12 jagya ma JK Store ni potani jaherat dekhay che.</p>', ""]
    o += [head2("pin", "12 jagya"), "", "Game na asli photo. Photo dabavo etle e jagya nu form khulse. Ek jagya ma be sponsor hoy to vara farti dekhay, khali hoy tya JK Store ni jaherat.", "", "<table>"]; K = list(PLACES)
    for a in range(0, 12, 2):
        o.append("<tr>")
        for i in (a, a + 1):
            k = K[i]; W = [html.escape(e["name"]) + (f" ({at(e)[k]}/{PLACES[k]})" if at(e)[k] < PLACES[k] else "") for e in V if k in at(e)]
            o.append(f'<td width="50%" valign="top"><a href="{WEB}#malik&amp;j={k}"><img src="md/p{i + 1:02d}.jpg" width="100%" alt="{NAME[k]}"></a><br><b>{i + 1}. {NAME[k]}</b><br><sub>{WHEN[k]}</sub><br>{", ".join(W) if W else pic("md/chip-khali.svg", alt="Khali", h="24")}</td>')
        o.append("</tr>")
    T = '<picture><img src="md/tick.svg" width="20" height="20" align="absmiddle" alt="ha"></picture>'; N = ["12" if v == "all" else x.split(":")[0] for x, v in PACK.items()]; S = [set(PLACES) if v == "all" else set(v.split()) for v in PACK.values()]
    o += ["</table>", "", head2("gift", "Package"), "", "Ketla paisa aapya e pramane package pasand karo, ke **Custom** ma jate tick karo (jem ke 6 mathi 2 j building board). Chhello khano **12** etle badhi jagya.", "", "| Jagya | " + " | ".join(f"<sub>{x}</sub>" for x in N) + " |", "|---" + "|:---:" * len(N) + "|"] + [f"| {SHORT[k]} | " + " | ".join(T if k in q else "" for q in S) + " |" for k in PLACES] + [""]
    o += [head2("ask", "Kai rite chale"), "", "1. **Photo ma joi ne muko** dabavo. Naam lakho, photo pasand karo, divas pasand karo, pachi **Game ma lagavo** dabavo.", "2. GitHub nu form badhu bharelu khulse. Niche **Create** dabavo. Aashre 1 minute ma tya j javab aavse.", "3. Internet chalu rakhi ne game fari kholo. 5-10 minute ma board badlai jase.", "", "> [!TIP]", "> Sponsor ne batavva: game ma **Screen > Sponsor > Jaherat kya kya dekhay**. Medan ma fari ne 12 jagya dekhase, photo pan mokli shakay.", "", "> [!IMPORTANT]", "> Form badha joi shake che, etle khangi vaat ke kone ketla paisa aapya e na lakho. Bija koi form mokle to kai badlatu nathi.", "", f'<p align="center">{pic("md/kolam.svg", "360")}<br><sub>Ek sathe 6 mathi {len(V)} sponsor. Chhelle badlayu: {nice(now().strftime("%Y-%m-%dT%H:%M"))} (India time).<br>Code, photo ane biji rit: <a href="../store/com.jk.volleyball/sponsors/README.md">Sponsor ni rit</a></sub></p>', ""]
    (R / "docs/SPONSOR.md").write_text("\n".join(o), "utf-8")
# ---------- one form
def read(body):
    P = {}; back = {v: k for k, v in LAB.items()}
    for h, v in re.findall(r"^### +(.+?)[ \t]*\r?\n(.*?)(?=^### |\Z)", body.replace("\r", "") + "\n", re.S | re.M):
        k = back.get(h.strip(), ""); v = v.strip() if k in ("photo", "jagya") else (v.strip().splitlines() or [""])[0].strip() # ek line na khana ma pehli line j
        P[k] = "" if v in ("_No response_", "None") else v
    return P
def when(s): # 31-1-2027, 31/1/2027 10:00, 2027-01-31 10 am
    m = re.fullmatch(r"\s*(\d{1,4})[-/. ](\d{1,2})[-/. ](\d{2,4})(?:[ ,T]+(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)?)?\s*", s, re.I)
    if not m: raise Stop("Chhelli tarikh 31-1-2027 ke 31-1-2027 10:00 jevi lakho")
    a, b, c = int(m[1]), int(m[2]), int(m[3]); y, mo, d = (a, b, c) if a > 31 else (c, b, a); y += 2000 if y < 100 else 0
    try:
        if m[4] is None: return datetime.date(y, mo, d).isoformat()
        h = int(m[4]) % 12 + (12 if m[6].lower() == "pm" else 0) if m[6] else int(m[4]); return datetime.datetime(y, mo, d, h, int(m[5] or 0)).strftime("%Y-%m-%dT%H:%M")
    except ValueError: raise Stop("Aa tarikh barabar nathi: " + s[:30])
def chosen(P): # tick karela ane "thodi j"
    A = {TICK[t.strip()]: PLACES[TICK[t.strip()]] for t in re.findall(r"^[-*] \[[xX]\] (.+)$", P.get("jagya", ""), re.M) if t.strip() in TICK}; S = {}
    for t in P.get("thodi", "").split(","):
        if t.strip() in SOME: k, n = SOME[t.strip()].split(":"); S[k] = max(S.get(k, 0), int(n))
    return A, S
def until(P, old):
    k = P.get("ketla", "")
    if k in DAYS: return (now() + datetime.timedelta(days=DAYS[k])).strftime("%Y-%m-%dT%H:%M")
    if k == EVER: return ""
    if k == KEEP:
        if old is None: raise Stop("Aa naam no chalu sponsor nathi, etle ketla time sudhi e pasand karo")
        return old.get("to", "")
    if not P.get("sudhi"): raise Stop("Chhelli tarikh lakho, jem ke 31-1-2027")
    t = when(P["sudhi"])
    if over({"to": t}): raise Stop("Chhelli tarikh jati rahi che: " + nice(t))
    return t
def photo(t, name):
    m = re.search(r"https://github\.com/user-attachments/assets/[0-9a-f-]{36}", t)
    if not m: raise Stop("Photo ma link nathi. Photo ne e khana ma umero") if t.strip() else None
    from PIL import Image
    with urllib.request.urlopen(urllib.request.Request(m[0], headers={"User-Agent": "JK-Store"}), timeout=60) as r: b = r.read(20_000_001)
    if len(b) > 20_000_000: raise Stop("Photo 20 MB thi nano rakho")
    try: im = Image.open(io.BytesIO(b)); im.load()
    except Exception: raise Stop("Aa photo khulto nathi. PNG ke JPG muko")
    im = im.convert("RGBA"); im.thumbnail((1024, 1024)); bg = Image.new("RGB", im.size, "white"); bg.paste(im, mask=im.split()[3]); o = io.BytesIO(); bg.save(o, "JPEG", quality=88)
    f = "s-" + hashlib.sha256(name.encode() + o.getvalue()).hexdigest()[:10] + ".jpg"; (D / "sponsors" / f).write_bytes(o.getvalue()); return f
def run(*a):
    p = subprocess.run([sys.executable, str(R / "tools/vb_sponsor.py"), *a], capture_output=True, text=True)
    if p.returncode: raise Stop((p.stderr or p.stdout).strip().splitlines()[-1].replace("::error::", "")[:300])
def work(title, body):
    P = read(body); n = " ".join(P.get("naam", "").split())[:28]; J = load()["list"]; old = next((e for e in J if e["name"].lower() == n.lower()), None)
    if not n: raise Stop("Naam lakho")
    names = ", ".join(e["name"] for e in J) or "koi nathi"
    if title.startswith("Sponsor kadho"):
        if old is None: raise Stop(f"'{n}' naam no sponsor nathi. Chalu: {names}")
        run("remove", "--name=" + old["name"]); return f"**{old['name']}** kadhi nakhyo. Game internet sathe khule tyare jatu rehse."
    if title.startswith("Sponsor jagya"):
        if old is None: raise Stop(f"'{n}' naam no sponsor nathi. Chalu: {names}")
        A, S = chosen(P); N = at(old); J2 = load(); e = next(x for x in J2["list"] if x["name"] == old["name"])
        if not A and not S: raise Stop("Ochha ma ochhi ek jagya tick karo")
        if title.startswith("Sponsor jagya kadho"): N = {k: v for k, v in N.items() if k not in A}
        else: N = {**N, **A, **S}
        if not N: raise Stop("Aa to badhi jagya nikli jase. Akho sponsor kadhvo hoy to 'Sponsor kadho' button dabavo")
        e.pop("at", None); w = [k if N[k] >= PLACES[k] else f"{k}:{N[k]}" for k in PLACES if k in N]; e.update({} if w == list(PLACES) else {"at": w}); F.write_text(json.dumps(J2, ensure_ascii=False, indent=1) + "\n", "utf-8"); return f"**{old['name']}** have ahi dekhase: {said(N)}. 5-10 minute pachhi internet sathe game kholo."
    if title.startswith("Sponsor tarikh"):
        if old is None: raise Stop(f"'{n}' naam no sponsor nathi. Chalu: {names}")
        A = load(); e = next(x for x in A["list"] if x["name"] == old["name"]); t = until(P, old); e.pop("to", None); e.update({"to": t} if t else {}); F.write_text(json.dumps(A, ensure_ascii=False, indent=1) + "\n", "utf-8"); return f"**{n}** have {nice(t)}{' sudhi' if t else ''} rehse."
    A, S = chosen(P); k = P.get("paket", "") or ASIS; kya = " ".join(re.split(r"[\s,.]+", P.get("kya", "").strip().lower())) # package, ane tick; photo vala page mathi jagya no code
    if "kya" in P and not kya: raise Stop("Jagya khali che. Jem ke: gate ump floor, ke badhi")
    if k == OWN and not A and not S: raise Stop("Custom ma ochha ma ochhi ek jagya tick karo")
    where = "" if k == ASIS and not A and not S else flat({**({} if k not in PACK else PLACES if PACK[k] == "all" else {x: PLACES[x] for x in PACK[k].split()}), **A, **S})
    if kya: where = flat(PLACES) if kya in ("badhi", "all") else kya
    t = until(P, old); o = old or {}; ph = P.get("photo", ""); img = photo(ph, n) if ph.strip() else o.get("img", "") if old else ""
    pick = lambda k, M, was: M.get(P.get(k, ""), "") or ("" if P.get("code") else was)
    c = (pick("rang", COLOR, f"{o.get('c1', '')} {o.get('c2', '')}").split() + ["", ""])[:2]; look = " ".join(x for x in (pick("nishan", SIGN, o.get("ic", "")), pick("design", STYLE, o.get("st", "")), pick("badlav", WAY, o.get("tr", ""))) if x)
    L = P.get("line", ""); hi, en = (o.get("hi", ""), o.get("en", "")) if old and L == o.get("line", "") else ("", "")
    run("add", "--name=" + n, "--gu=" + L, "--hi=" + hi, "--en=" + en, "--off=" + P.get("offer", ""), "--ph=" + P.get("phone", ""), "--look=" + look, "--c1=" + c[0], "--c2=" + c[1], "--code=" + P.get("code", ""), "--from=" + o.get("from", ""), "--to=" + t, "--link=" + P.get("link", "").strip(), "--img=" + img, "--at=" + where)
    done = next((e for e in load()["list"] if e["name"].lower() == n.lower()), {})
    return f"**{n}** {'badlai gayo' if old else 'mukai gayo'}. {'Hamesha rehse' if not t else nice(t) + ' sudhi rehse'} (India time).\n\nJagya: {said(at(done))}.\n\n5-10 minute pachhi internet sathe game kholo."
def tidy(): # koi na vapartu hoy eva photo
    used = {e.get("img") for e in load()["list"]}
    for f in (D / "sponsors").glob("s-*.jpg"):
        if f.name not in used: f.unlink()
def issue():
    U = f"{REPO}/blob/main/docs/SPONSOR.md"; I = lambda k: f'<picture><img src="{RAW}md/i-{k}.svg" width="28" height="28" align="absmiddle" alt=""></picture>&nbsp;'; back = f'\n\n<a href="{U}"><picture><img src="{RAW}md/n-sponsor.svg" height="34" alt="Sponsor ni page"></picture></a>'; show = ""
    try:
        m = work(os.environ.get("TITLE", ""), os.environ.get("BODY", "")); tidy(); page(); ok = True
        n = " ".join(read(os.environ.get("BODY", "")).get("naam", "").split())[:28].lower(); e = next((e for e in load()["list"] if e["name"].lower() == n), None); f = boards().get(e["name"]) if e else None
        if f: show = f'\n\n<picture><img src="{RAW}ads/{f}" width="420" alt="Board"></picture>'
    except Stop as e: m = f"Na thayu: {e}\n\nAa form ma j upar ··· > **Edit** thi sudharo ne save karo, hu fari karish."; ok = False
    except Exception as e: print(repr(e)); m = "Na thayu: kaik takniki bhul aavi. Thodi var pachhi fari karo."; ok = False
    (R / "reply.md").write_text(f"### {I('check' if ok else 'warn')}{'Thai gayu' if ok else 'Na thayu'}\n\n" + re.sub("^Na thayu: ", "", m) + show + back, "utf-8"); print("ok" if ok else "no", m)
if __name__ == "__main__": {"forms": forms, "page": page, "issue": issue}[sys.argv[1]]()
