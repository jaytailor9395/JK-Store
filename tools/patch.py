#!/usr/bin/env python3
"""JK Store ka patch: patch/patch.json ko jaanch kar, JK ki key se sign karke store/com.jk.store/patch/<versionCode>.json banata hai.

python3 tools/patch.py check   sirf jaanch, kuch nahi likhta
python3 tools/patch.py make    sign bhi (JK_KEY_FILE aur JK_KEY_PASS chahiye)
Version hamesha wahi jo abhi store me live hai. Patch number khud +1. Poori jaankari: docs/PATCH.md
"""
import base64, datetime, glob, json, os, re, subprocess, sys, tempfile
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APP = os.path.join(ROOT, "app", "src", "main")
MARK = "JKPATCH1\n"  # Patch.java me bhi yahi
COLORS = ("accent", "accent_soft", "on_accent", "brand", "on_brand", "bg", "surface", "line", "ink", "muted")
PAIRS = (("ink", "bg"), ("ink", "surface"), ("muted", "bg"), ("accent", "bg"), ("on_accent", "accent"), ("on_brand", "brand"))
SLOT = re.compile(r"%[^%a-zA-Z]*[a-zA-Z%]")


def java(name):
    with open(os.path.join(APP, "java", "com", "jk", "store", name), encoding="utf-8") as f:
        return f.read()


def can():
    """On/band ho sakne wale hisse: Patch.java ki hi list."""
    return set(re.findall(r'"(\w+)"', re.search(r"CAN = .*?asList\((.*?)\)\)", java("Patch.java"), re.S).group(1)))


def texts():
    """App me asal me likhe shabd."""
    with open(os.path.join(APP, "res", "raw", "lang.json"), encoding="utf-8") as f:
        out = set(json.load(f))
    for p in glob.glob(os.path.join(APP, "java", "com", "jk", "store", "*.java")):
        out |= {json.loads(f'"{m}"') for m in re.findall(r'"((?:[^"\\\n]|\\[nt"\\])*)"', java(os.path.basename(p)))}
    return out


def base(folder):
    t = ET.parse(os.path.join(APP, "res", folder, "colors.xml")).getroot()
    return {x.get("name"): x.text for x in t if x.tag == "color"}


def contrast(a, b):
    def lum(h):
        v = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
        v = [x / 12.92 if x <= .03928 else ((x + .055) / 1.055) ** 2.4 for x in v]
        return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]
    x, y = sorted((lum(a), lum(b)), reverse=True)
    return (x + .05) / (y + .05)


def check(d):
    """Galtiyon ki list; khaali = sab theek."""
    bad = [f"'{k}' naam ka khana nahi hota" for k in d if k not in ("words", "colors", "normal", "off", "news")]
    known = texts()
    four = lambda v: isinstance(v, list) and len(v) == 4 and all(isinstance(x, str) for x in v)
    for k, v in d.get("words", {}).items():
        if k not in known:
            bad.append(f"words: app me ye likha hi nahi: {k!r}")
        if not four(v):
            bad.append(f"words: {k!r} ke 4 roop chahiye: Hinglish, English, Hindi, Gujarati ('' = jaisa tha)")
        elif any(x and SLOT.findall(x) != SLOT.findall(k) for x in v):
            bad.append(f"words: {k!r} ke %s / %d usi kram me rakho")
    for k, v in d.get("colors", {}).items():
        if k not in COLORS or not (isinstance(v, list) and len(v) == 2 and all(re.fullmatch(r"#[0-9A-Fa-f]{6}", str(x)) for x in v)):
            bad.append(f"colors: {k!r} theek nahi. Naam {', '.join(COLORS)} me se, aur [\"#din\", \"#raat\"]")
    if not bad:
        day = base("values")
        for i, now in enumerate((day, {**day, **base("values-night")})):
            now.update({k: v[i] for k, v in d.get("colors", {}).items()})
            for a, b in PAIRS:
                if {a, b} & set(d.get("colors", {})) and contrast(now[a], now[b]) < 4.5:
                    bad.append(f"colors: {'raat' if i else 'din'} me {a} aur {b} itne paas hain ki padha nahi jayega")
    allowed = can()
    for k, v in d.get("normal", {}).items():
        if k not in allowed or not isinstance(v, bool):
            bad.append(f"normal: {k!r} nahi chalega. Ye hi: {', '.join(sorted(allowed))}")
    bad += [f"off: {k!r} nahi chalega. Ye hi: {', '.join(sorted(allowed))}" for k in d.get("off", []) if k not in allowed]
    bad += [f"news: line {i} ke 4 roop chahiye" for i, v in enumerate(d.get("news", []), 1) if not four(v) or not v[0]]
    return bad


def live():
    with open(os.path.join(ROOT, "store", "apps.json"), encoding="utf-8") as f:
        return next((a["versionCode"], a["versionName"]) for a in json.load(f)["apps"] if a["package"] == "com.jk.store")


def sign(text, key, password):
    with tempfile.TemporaryDirectory() as t:
        pem = os.path.join(t, "k.pem")
        env = {**os.environ, "P": password}
        subprocess.run(["openssl", "pkcs12", "-in", key, "-nocerts", "-nodes", "-passin", "env:P", "-out", pem], check=True, env=env, capture_output=True)
        os.chmod(pem, 0o600)
        return base64.b64encode(subprocess.run(["openssl", "dgst", "-sha256", "-sign", pem], input=(MARK + text).encode(), check=True, capture_output=True).stdout).decode()


def envelope(d, code, n, key, password):
    text = json.dumps({"app": "com.jk.store", "code": code, "patch": n, **d}, ensure_ascii=False, separators=(",", ":"))
    return {"code": code, "patch": n, "data": text, "sig": sign(text, key, password)}


def history(name, code, n, news):
    """App ke "Version history > Patches" me bhi dikhe: baaki JK apps jaisi hi file."""
    p = os.path.join(ROOT, "store", "com.jk.store", "history.json")
    h = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
    pick = lambda i: [x[i] or x[0] for x in news]
    ist = datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=5, minutes=30)))
    h.setdefault("patches", []).append({"v": name, "code": code, "n": n, "date": ist.strftime("%Y-%m-%d"), "en": pick(1), "hi": pick(2), "gu": pick(3)})
    with open(p, "w", encoding="utf-8") as f:
        json.dump(h, f, ensure_ascii=False, indent=1)
        f.write("\n")


if __name__ == "__main__":
    with open(os.path.join(ROOT, "patch", "patch.json"), encoding="utf-8") as f:
        d = json.load(f)
    bad = check(d)
    for x in bad:
        print("::error::" + x)
    if bad:
        sys.exit(1)
    code, name = live()
    out = os.path.join(ROOT, "store", "com.jk.store", "patch", f"{code}.json")
    was = json.load(open(out, encoding="utf-8")) if os.path.exists(out) else {"patch": 0, "data": "{}"}
    if {k: v for k, v in json.loads(was["data"]).items() if k in d} == d:
        print("Naya kuch nahi: yahi patch pehle se live hai")
        sys.exit(0)
    if not was["patch"] and not any(d.values()):
        print("patch/patch.json khaali hai, banane ko kuch nahi")
        sys.exit(0)
    n = was["patch"] + 1
    if sys.argv[1:] == ["make"]:
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(out, "w", encoding="utf-8") as f:
            json.dump(envelope(d, code, n, os.environ["JK_KEY_FILE"], os.environ["JK_KEY_PASS"]), f, ensure_ascii=False, indent=1)
            f.write("\n")
        history(name, code, n, d.get("news", []))
    print(f"JK Store {name} ka Patch {n} {'taiyar' if sys.argv[1:] == ['make'] else 'theek hai'}")
