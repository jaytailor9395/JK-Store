#!/usr/bin/env python3
"""JK Volleyball sponsor na button. docs/SPONSOR.md par button > GitHub nu form > Create. Form malta workflow "Sponsor button" aa file chalave che.
   vb_button.py forms   : .github/ISSUE_TEMPLATE na form fari banavo (niche ni yaadi badlo pachhi)
   vb_button.py page    : docs/SPONSOR.md fari banavo (chalu sponsor ane emna button)
   vb_button.py issue   : BODY ane TITLE (env) vala form nu kaam karo, javab reply.md ma"""
import datetime, hashlib, io, json, os, pathlib, re, subprocess, sys, urllib.parse, urllib.request
R = pathlib.Path(__file__).resolve().parent.parent; D = R / "store/com.jk.volleyball"; F = D / "sponsors.json"; REPO = "https://github.com/jaytailor9395/JK-Store"
IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30)); SAME = "Jate pasand karo (chalu sponsor ma: pehla jevu)"
SIGN = {"Dukan": "shop", "Mobile": "phone", "Network, internet": "tower", "Khavanu, hotel": "food", "Cha, coffee": "tea", "Kapda": "shirt", "Class, school": "book", "Medical, doctor": "plus", "Salon, parlour": "cut", "Gadi, garage": "wheel", "Zaverat": "gem", "Gym": "gym", "Makan, property": "home", "Event, party": "party", "Repair, service": "tool", "Star (koi pan)": "star"}
STYLE = {"Patto": "band", "Kiran": "rays", "Card (safed)": "card", "Motu naam": "bold"}
COLOR = {"Lilo-vadli ane narangi": "0e7c86 f5a524", "Lal ane pilo": "b3261e ffd34d", "Blue ane pilo": "1849a9 ffc12e", "Lilo ane pilo": "0f6b3c f7e35a", "Jambli ane narangi": "5b2a86 ffb13d", "Kalo ane firozi": "101a24 35d0c0", "Narangi ane maroon": "f2a100 7a1414", "Safed ane lal": "f7f3ea c8321a"}
WAY = {"Sarke": "slide", "Upar jay": "roll", "Patti fare": "flip", "Dhime badlay": "fade", "Trasu kapay": "wipe", "Vachche thi khule": "open", "Khana": "tiles"}
DAYS = {"1 divas": 1, "7 divas": 7, "15 divas": 15, "30 divas": 30, "3 mahina": 90, "1 varas": 365}; EVER = "Hamesha"; DATE = "Niche chhelli tarikh lakhi che"; KEEP = "Tarikh na badlo (khali chalu sponsor mate)"
LAB = {"naam": "Naam", "line": "Nani line", "offer": "Offer no gol sikko", "phone": "Phone number", "nishan": "Dukan nu nishan", "design": "Design", "rang": "Rang", "badlav": "Board kai rite badlay", "ketla": "Ketla time sudhi", "sudhi": "Chhelli tarikh", "link": "Link", "photo": "Potanu banner ke logo", "code": "Game no code"}
class Stop(Exception): pass
def load(): return json.loads(F.read_text("utf-8"))
def now(): return datetime.datetime.now(IST).replace(tzinfo=None)
# ---------- forms
def q(s): return json.dumps(s, ensure_ascii=False)
def inp(i, desc="", ph="", must=False, kind="input"): return f"  - type: {kind}\n    id: {i}\n    attributes:\n      label: {q(LAB[i])}\n" + (f"      description: {q(desc)}\n" if desc else "") + (f"      placeholder: {q(ph)}\n" if ph else "") + (f"    validations:\n      required: true\n" if must else "")
def drop(i, opts, desc="", must=False, first=True): return f"  - type: dropdown\n    id: {i}\n    attributes:\n      label: {q(LAB[i])}\n" + (f"      description: {q(desc)}\n" if desc else "") + "      options:\n" + "".join(f"        - {q(o)}\n" for o in opts) + ("      default: 0\n" if first else "") + ("    validations:\n      required: true\n" if must else "")
def md(t): return f"  - type: markdown\n    attributes:\n      value: {q(t)}\n"
def head(n, d, t): return f"# tools/vb_button.py forms thi bane che, hathe na badlo\nname: {q(n)}\ndescription: {q(d)}\ntitle: {q(t)}\nbody:\n"
def forms():
    T = R / ".github/ISSUE_TEMPLATE"; T.mkdir(parents=True, exist_ok=True); when = list(DAYS) + [EVER, DATE, KEEP]; w = "Fakt Jay na account thi moklelu form chale che. Bharo ane niche **Create** dabavo. 1 minute ma ahi j javab aavse."
    (T / "sponsor.yml").write_text(head("Sponsor muko ke badlo", "JK Volleyball ma navi jaherat, ke chalu jaherat ma fer", "Sponsor muko") + md(w) + inp("naam", "Board par je dekhase. Chalu sponsor badalvo hoy to e j naam rakho", "Shree Mobile", True) + drop("ketla", when, "Aaje hamna thi sharu", True, False) + inp("line", "", "Repair ane recharge, Utran") + inp("offer", "Khali = nahi", "20% off") + inp("phone", "Khali = nahi. Badha ne dekhase", "98250 00000") + drop("nishan", [SAME] + list(SIGN)) + drop("rang", [SAME] + list(COLOR)) + drop("design", [SAME] + list(STYLE)) + drop("badlav", [SAME] + list(WAY)) + inp("sudhi", "Khali 'Niche chhelli tarikh lakhi che' pasand karyu hoy to", "31-1-2027 10:00") + inp("link", "Website ke WhatsApp: https://wa.me/91...", "https://") + inp("photo", "Hoy to j: ahi photo umero (aado, 2:1). Photo muko to lakheli design ni jagya e e j dekhase", kind="textarea") + inp("code", "Game > Screen > Sponsor > Jaherat banavo > Code copy. Code hoy to rang, design ane nishan pasand karvani jarur nathi", "JKAD|..."), "utf-8")
    (T / "sponsor-tarikh.yml").write_text(head("Sponsor ni tarikh badlo", "Chalu sponsor ne vadhare ke ochha divas rakho", "Sponsor tarikh") + md(w) + inp("naam", "", "Shree Mobile", True) + drop("ketla", list(DAYS) + [EVER, DATE], "Hamna thi ganay che", True, False) + inp("sudhi", "Khali 'Niche chhelli tarikh lakhi che' pasand karyu hoy to", "31-1-2027 10:00"), "utf-8")
    (T / "sponsor-kadho.yml").write_text(head("Sponsor kadho", "JK Volleyball mathi jaherat kadhi nakho", "Sponsor kadho") + md("Naam barabar hoy to niche **Create** dabavo. " + w) + inp("naam", "", "Shree Mobile", True), "utf-8")
    (T / "config.yml").write_text("blank_issues_enabled: true\n")
# ---------- page
def url(t, **k): return f"{REPO}/issues/new?" + urllib.parse.urlencode({"template": t, **{a: b for a, b in k.items() if b}}, quote_via=urllib.parse.quote)
def nice(s):
    if not s: return "hamesha"
    d = datetime.datetime.fromisoformat(s); return f"{d.day}-{d.month}-{d.year}" + (d.strftime(" %H:%M") if "T" in s else "")
def over(e): t = e.get("to", ""); return bool(t) and now() >= (datetime.datetime.fromisoformat(t) if "T" in t else datetime.datetime.fromisoformat(t) + datetime.timedelta(days=1))
def cell(s): return re.sub(r"([\\|`*_<>\[\]])", r"\\\1", str(s))
def page():
    B = lambda f, alt: f'<img src="btn/{f}.svg" alt="{alt}" height="40">'; L = load()["list"]
    o = ["# JK Volleyball na sponsor", "", "Button dabavo, form bharo, niche **Create** dabavo. 1 minute ma thai jase, ane 5-10 minute ma game ma dekhase.", "", f'<a href="{url("sponsor.yml", title="Sponsor muko")}">{B("navo", "Navo sponsor muko")}</a>', "", "## Chalu sponsor", ""]
    for e in [e for e in L if not over(e)] + [e for e in L if over(e)]:
        end = over(e); n = e["name"]; bits = [x for x in (e.get("line"), e.get("off"), e.get("ph")) if x]
        o += [f"### {cell(n)}" + ("  (puro thai gayo)" if end else ""), "", (cell(", ".join(bits)) + "<br>" if bits else "") + ("Puro thayo: " if end else "Kya sudhi: ") + nice(e.get("to", "")) + (f"<br>Sharu: {nice(e['from'])}" if e.get("from", "")[:10] > now().date().isoformat() else ""), "",
              f'<a href="{url("sponsor.yml", title=f"Sponsor badlo: {n}", naam=n, line=e.get("line"), offer=e.get("off"), phone=e.get("ph"), link=e.get("link"))}">{B("badlo", "Badlo")}</a> <a href="{url("sponsor-tarikh.yml", title=f"Sponsor tarikh: {n}", naam=n)}">{B("tarikh", "Tarikh")}</a> <a href="{url("sponsor-kadho.yml", title=f"Sponsor kadho: {n}", naam=n)}">{B("kadho", "Kadho")}</a>', ""]
    if not L: o += ["Hamna koi sponsor nathi.", ""]
    o += ["---", "", f"Chhelle badlayu: {nice(now().strftime('%Y-%m-%dT%H:%M'))} (India time)", ""]
    o += [f"Ek sathe {len([e for e in L if not over(e)])} / 6 sponsor. Kya kya dekhase e batavva: game > Screen > Sponsor > *Jaherat kya kya dekhay*.", "", "Form badha joi shake che, etle ema khangi vaat na lakho. Bija koi form mokle to kai badlatu nathi.", ""]
    (R / "docs/SPONSOR.md").write_text("\n".join(o), "utf-8")
# ---------- one form
def read(body):
    P = {}; back = {v: k for k, v in LAB.items()}
    for h, v in re.findall(r"^### +(.+?)[ \t]*\r?\n(.*?)(?=^### |\Z)", body.replace("\r", "") + "\n", re.S | re.M):
        k = back.get(h.strip(), ""); v = v.strip() if k == "photo" else (v.strip().splitlines() or [""])[0].strip() # ek line na khana ma pehli line j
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
    if title.startswith("Sponsor tarikh"):
        if old is None: raise Stop(f"'{n}' naam no sponsor nathi. Chalu: {names}")
        A = load(); e = next(x for x in A["list"] if x["name"] == old["name"]); t = until(P, old); e.pop("to", None); e.update({"to": t} if t else {}); F.write_text(json.dumps(A, ensure_ascii=False, indent=1) + "\n", "utf-8"); return f"**{n}** have {nice(t)}{' sudhi' if t else ''} rehse."
    t = until(P, old); o = old or {}; ph = P.get("photo", ""); img = photo(ph, n) if ph.strip() else o.get("img", "") if old else ""
    pick = lambda k, M, was: M.get(P.get(k, ""), "") or ("" if P.get("code") else was)
    c = (pick("rang", COLOR, f"{o.get('c1', '')} {o.get('c2', '')}").split() + ["", ""])[:2]; look = " ".join(x for x in (pick("nishan", SIGN, o.get("ic", "")), pick("design", STYLE, o.get("st", "")), pick("badlav", WAY, o.get("tr", ""))) if x)
    L = P.get("line", ""); hi, en = (o.get("hi", ""), o.get("en", "")) if old and L == o.get("line", "") else ("", "")
    run("add", "--name=" + n, "--gu=" + L, "--hi=" + hi, "--en=" + en, "--off=" + P.get("offer", ""), "--ph=" + P.get("phone", ""), "--look=" + look, "--c1=" + c[0], "--c2=" + c[1], "--code=" + P.get("code", ""), "--from=" + o.get("from", ""), "--to=" + t, "--link=" + P.get("link", "").strip(), "--img=" + img)
    return f"**{n}** {'badlai gayo' if old else 'mukai gayo'}. {'Hamesha rehse' if not t else nice(t) + ' sudhi rehse'} (India time). 5-10 minute pachhi internet sathe game kholo."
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
    if os.environ.get("GITHUB_OUTPUT"): open(os.environ["GITHUB_OUTPUT"], "a").write(f"ok={'yes' if ok else 'no'}\n")
if __name__ == "__main__": {"forms": forms, "page": page, "issue": issue}[sys.argv[1]]()
