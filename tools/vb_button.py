#!/usr/bin/env python3
"""JK Volleyball sponsor na button. docs/SPONSOR.md par button > GitHub nu form > Create. Form malta workflow "Sponsor button" aa file chalave che.
   vb_button.py forms   : .github/ISSUE_TEMPLATE na form fari banavo (niche ni yaadi badlo pachhi)
   vb_button.py page    : docs/SPONSOR.md fari banavo (chalu sponsor ane emna button)
   vb_button.py issue   : BODY ane TITLE (env) vala form nu kaam karo, javab reply.md ma"""
import datetime, hashlib, io, json, os, pathlib, re, subprocess, sys, urllib.parse, urllib.request
R = pathlib.Path(__file__).resolve().parent.parent; D = R / "store/com.jk.volleyball"; F = D / "sponsors.json"; REPO = "https://github.com/jaytailor9395/JK-Store"
sys.path.insert(0, str(R / "tools")); from vb_sponsor import PLACES
IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30)); SAME = "Jate pasand karo (chalu sponsor ma: pehla jevu)"
SIGN = {"Dukan": "shop", "Mobile": "phone", "Network, internet": "tower", "Khavanu, hotel": "food", "Cha, coffee": "tea", "Kapda": "shirt", "Class, school": "book", "Medical, doctor": "plus", "Salon, parlour": "cut", "Gadi, garage": "wheel", "Zaverat": "gem", "Gym": "gym", "Makan, property": "home", "Event, party": "party", "Repair, service": "tool", "Star (koi pan)": "star"}
STYLE = {"Patto": "band", "Kiran": "rays", "Card (safed)": "card", "Motu naam": "bold"}
COLOR = {"Lilo-vadli ane narangi": "0e7c86 f5a524", "Lal ane pilo": "b3261e ffd34d", "Blue ane pilo": "1849a9 ffc12e", "Lilo ane pilo": "0f6b3c f7e35a", "Jambli ane narangi": "5b2a86 ffb13d", "Kalo ane firozi": "101a24 35d0c0", "Narangi ane maroon": "f2a100 7a1414", "Safed ane lal": "f7f3ea c8321a"}
WAY = {"Sarke": "slide", "Upar jay": "roll", "Patti fare": "flip", "Dhime badlay": "fade", "Trasu kapay": "wipe", "Vachche thi khule": "open", "Khana": "tiles"}
DAYS = {"1 divas": 1, "7 divas": 7, "15 divas": 15, "30 divas": 30, "3 mahina": 90, "1 varas": 365}; EVER = "Hamesha"; DATE = "Niche chhelli tarikh lakhi che"; KEEP = "Tarikh na badlo (khali chalu sponsor mate)"
NAME = {"wall": "Building par mota board", "ring": "Medan ni chare baju", "floor": "Jamin par", "led": "Moti screen", "hand": "Public na hath ma banner", "flag": "Public na zanda", "ump": "Umpire pase", "gate": "Gate pase", "start": "Match sharu thay tyare", "break": "Time-out ma", "replay": "Replay ma", "result": "Match puri thay tyare"}
TICK = {NAME[k] + (f" ({n} board)" if n > 1 else ""): k for k, n in PLACES.items()}
SOME = {f"{NAME[k]}: khali {n}": f"{k}:{n}" for k, N in (("wall", (1, 2, 3)), ("ring", (3, 5, 8)), ("floor", (1, 2)), ("hand", (1, 2)), ("led", (1, 2)), ("gate", (1,))) for n in N}
SMALL = "gate ump floor"; MID = SMALL + " ring hand flag"; BIG = MID + " wall led replay"
ASIS = "Badhi jagya (chalu sponsor ma: pehla jevi)"; OWN = "Custom: niche tick karu chu"
PACK = {"Nanu: gate + umpire + jamin": SMALL, "Madhyam: Nanu + medan ni chare baju + banner + zanda": MID, "Motu: Madhyam + building + moti screen + replay": BIG, "Badhi 12 jagya": "all"}
LAB = {"paket": "Kai jagya (package)", "jagya": "Jagya", "thodi": "Akhi nahi, thodi j", "naam": "Naam", "line": "Nani line", "offer": "Offer no gol sikko", "phone": "Phone number", "nishan": "Dukan nu nishan", "design": "Design", "rang": "Rang", "badlav": "Board kai rite badlay", "ketla": "Ketla time sudhi", "sudhi": "Chhelli tarikh", "link": "Link", "photo": "Potanu banner ke logo", "code": "Game no code"}
class Stop(Exception): pass
def load(): return json.loads(F.read_text("utf-8"))
def now(): return datetime.datetime.now(IST).replace(tzinfo=None)
# ---------- forms
def q(s): return json.dumps(s, ensure_ascii=False)
def inp(i, desc="", ph="", must=False, kind="input"): return f"  - type: {kind}\n    id: {i}\n    attributes:\n      label: {q(LAB[i])}\n" + (f"      description: {q(desc)}\n" if desc else "") + (f"      placeholder: {q(ph)}\n" if ph else "") + (f"    validations:\n      required: true\n" if must else "")
def drop(i, opts, desc="", must=False, first=True): return f"  - type: dropdown\n    id: {i}\n    attributes:\n      label: {q(LAB[i])}\n" + (f"      description: {q(desc)}\n" if desc else "") + "      options:\n" + "".join(f"        - {q(o)}\n" for o in opts) + ("      default: 0\n" if first else "") + ("    validations:\n      required: true\n" if must else "")
def ticks(desc, must=False): return f"  - type: checkboxes\n    id: jagya\n    attributes:\n      label: {q(LAB['jagya'])}\n      description: {q(desc)}\n      options:\n" + "".join(f"        - label: {q(t)}\n" for t in TICK)
def some(desc): return f"  - type: dropdown\n    id: thodi\n    attributes:\n      label: {q(LAB['thodi'])}\n      description: {q(desc)}\n      multiple: true\n      options:\n" + "".join(f"        - {q(t)}\n" for t in SOME)
def md(t): return f"  - type: markdown\n    attributes:\n      value: {q(t)}\n"
def head(n, d, t): return f"# tools/vb_button.py forms thi bane che, hathe na badlo\nname: {q(n)}\ndescription: {q(d)}\ntitle: {q(t)}\nbody:\n"
def forms():
    T = R / ".github/ISSUE_TEMPLATE"; T.mkdir(parents=True, exist_ok=True); when = list(DAYS) + [EVER, DATE, KEEP]; w = "Fakt Jay na account thi moklelu form chale che. Bharo ane niche **Create** dabavo. 1 minute ma ahi j javab aavse."
    (T / "sponsor.yml").write_text(head("Sponsor muko ke badlo", "JK Volleyball ma navi jaherat, ke chalu jaherat ma fer", "Sponsor muko") + md(w) + inp("naam", "Board par je dekhase. Chalu sponsor badalvo hoy to e j naam rakho", "Shree Mobile", True) + drop("ketla", when, "Aaje hamna thi sharu", True, False) + drop("paket", [ASIS] + list(PACK) + [OWN], "Ketla paisa aapya e pramane pasand karo") + ticks("Custom mate tick karo. Package pasand karyu hoy to tick kareli jagya upar thi vadhara ni ganase") + some("Jem ke 6 mathi 2 j building board. Khali rakho to akhi jagya") + inp("line", "", "Repair ane recharge, Utran") + inp("offer", "Khali = nahi", "20% off") + inp("phone", "Khali = nahi. Badha ne dekhase", "98250 00000") + drop("nishan", [SAME] + list(SIGN)) + drop("rang", [SAME] + list(COLOR)) + drop("design", [SAME] + list(STYLE)) + drop("badlav", [SAME] + list(WAY)) + inp("sudhi", "Khali 'Niche chhelli tarikh lakhi che' pasand karyu hoy to", "31-1-2027 10:00") + inp("link", "Website ke WhatsApp: https://wa.me/91...", "https://") + inp("photo", "Hoy to j: ahi photo umero (aado, 2:1). Photo muko to lakheli design ni jagya e e j dekhase", kind="textarea") + inp("code", "Game > Screen > Sponsor > Jaherat banavo > Code copy. Code hoy to rang, design ane nishan pasand karvani jarur nathi", "JKAD|..."), "utf-8")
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
def page():
    B = lambda f, alt: f'<img src="btn/{f}.svg" alt="{alt}" height="40">'; L = load()["list"]
    o = ["# JK Volleyball na sponsor", "", "Button dabavo, form bharo, niche **Create** dabavo. 1 minute ma thai jase, ane 5-10 minute ma game ma dekhase.", "", f'<a href="{url("sponsor.yml", title="Sponsor muko")}">{B("navo", "Navo sponsor muko")}</a>', "", "## Chalu sponsor", ""]
    for e in [e for e in L if not over(e)] + [e for e in L if over(e)]:
        end = over(e); n = e["name"]; bits = [x for x in (e.get("line"), e.get("off"), e.get("ph")) if x]
        o += [f"### {cell(n)}" + ("  (puro thai gayo)" if end else ""), "", (cell(", ".join(bits)) + "<br>" if bits else "") + ("Puro thayo: " if end else "Kya sudhi: ") + nice(e.get("to", "")) + (f"<br>Sharu: {nice(e['from'])}" if e.get("from", "")[:10] > now().date().isoformat() else "") + f"<br>Jagya: {said(at(e))}", "",
              f'<a href="{url("sponsor.yml", title=f"Sponsor badlo: {n}", naam=n, line=e.get("line"), offer=e.get("off"), phone=e.get("ph"), link=e.get("link"))}">{B("badlo", "Badlo")}</a> <a href="{url("sponsor-tarikh.yml", title=f"Sponsor tarikh: {n}", naam=n)}">{B("tarikh", "Tarikh")}</a> <a href="{url("sponsor-jagya-umero.yml", title=f"Sponsor jagya umero: {n}", naam=n)}">{B("umero", "Jagya umero")}</a> <a href="{url("sponsor-jagya-kadho.yml", title=f"Sponsor jagya kadho: {n}", naam=n)}">{B("hatavo", "Jagya kadho")}</a> <a href="{url("sponsor-kadho.yml", title=f"Sponsor kadho: {n}", naam=n)}">{B("kadho", "Sponsor kadho")}</a>', ""]
    if not L: o += ["Hamna koi sponsor nathi.", ""]
    V = [e for e in L if not over(e)]; o += ["## 12 jagya", "", "| | Jagya | Kona pase |", "|---|---|---|"]
    for i, k in enumerate(PLACES, 1):
        W = [cell(e["name"]) + (f" ({at(e)[k]}/{PLACES[k]})" if at(e)[k] < PLACES[k] else "") for e in V if k in at(e)]; o.append(f"| {i} | {NAME[k]}" + (f" ({PLACES[k]})" if PLACES[k] > 1 else "") + " | " + (", ".join(W) or "**Khali**") + " |")
    o += ["", "Khali jagya ma JK Store ni potani jaherat dekhay che. Ek jagya ma be sponsor hoy to vara farti dekhay.", "", "| Package | Jagya |", "|---|---|"] + [f"| {n.split(':')[0]} | {said(PLACES if v == 'all' else {k: PLACES[k] for k in v.split()})} |" for n, v in PACK.items()] + [f"| Custom | tame tick karo e |", ""]
    o += ["---", "", f"Chhelle badlayu: {nice(now().strftime('%Y-%m-%dT%H:%M'))} (India time)", ""]
    o += [f"Ek sathe {len([e for e in L if not over(e)])} / 6 sponsor. Kya kya dekhase e batavva: game > Screen > Sponsor > *Jaherat kya kya dekhay*.", "", "Form badha joi shake che, etle ema khangi vaat ke kone ketla paisa aapya e na lakho. Bija koi form mokle to kai badlatu nathi.", ""]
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
    A, S = chosen(P); k = P.get("paket", "") or ASIS # package, ane tick
    if k == OWN and not A and not S: raise Stop("Custom ma ochha ma ochhi ek jagya tick karo")
    where = "" if k == ASIS and not A and not S else flat({**({} if k not in PACK else PLACES if PACK[k] == "all" else {x: PLACES[x] for x in PACK[k].split()}), **A, **S})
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
    back = f"\n\n[Sponsor ni page]({REPO}/blob/main/docs/SPONSOR.md)"
    try: m = work(os.environ.get("TITLE", ""), os.environ.get("BODY", "")); tidy(); page(); ok = True
    except Stop as e: m = f"Na thayu: {e}\n\nAa form ma j upar ··· > **Edit** thi sudharo ne save karo, hu fari karish."; ok = False
    except Exception as e: print(repr(e)); m = "Na thayu: kaik takniki bhul aavi. Thodi var pachhi fari karo."; ok = False
    (R / "reply.md").write_text(m + back, "utf-8"); print("ok" if ok else "no", m)
if __name__ == "__main__": {"forms": forms, "page": page, "issue": issue}[sys.argv[1]]()
