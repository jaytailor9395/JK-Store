#!/usr/bin/env python3
"""GitHub Releases ki APK files se store/apps.json banata hai.

Naam, version, size, icon APK ke andar se aate hain.
Extra jaankari (optional): store/<package>/info.json, icon.png, screenshots/*.png
"""
import datetime, glob, hashlib, json, os, re, subprocess, sys, tempfile, urllib.request, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STORE = os.path.join(ROOT, "store")
OUT = os.path.join(STORE, "apps.json")


def aapt():
    if os.environ.get("AAPT"):
        return os.environ["AAPT"]
    found = glob.glob(os.path.join(os.environ["ANDROID_HOME"], "build-tools", "*", "aapt2"))
    return max(found, key=lambda p: [int(x) for x in re.findall(r"\d+", p.split(os.sep)[-2])])


def one(pattern, text, default=""):
    m = re.search(pattern, text, re.M)
    return m.group(1) if m else default


def inspect(apk):
    """APK se jaankari nikalo."""
    t = subprocess.run([aapt(), "dump", "badging", apk], check=True, capture_output=True, text=True).stdout
    pkg = one(r"^package: name='([^']+)'", t)
    if not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+", pkg):
        raise ValueError(f"package name theek nahi: {pkg!r}")
    with open(apk, "rb") as f:
        digest = hashlib.sha256(f.read()).hexdigest()
    return {
        "package": pkg,
        "name": one(r"^application-label:'(.*)'$", t) or one(r"^application: label='([^']*)'", t) or pkg,
        "versionCode": int(one(r"versionCode='(\d+)'", t, "0")),
        "versionName": one(r"versionName='([^']*)'", t),
        "minSdk": int(one(r"^(?:minSdkVersion|sdkVersion):'(\d+)'", t, "1")),
        "abis": re.findall(r"'([^']+)'", one(r"^native-code:(.*)$", t)) + re.findall(r"'([^']+)'", one(r"^alt-native-code:(.*)$", t)),
        "size": os.path.getsize(apk),
        "sha256": digest,
    }, t


def save_icon(apk, badging, pkg):
    """Sabse bada PNG/WebP icon. Khud ka icon.png rakha ho to use nahi chhedte."""
    d = os.path.join(STORE, pkg)
    if os.path.exists(os.path.join(d, "icon.png")):
        return
    with zipfile.ZipFile(apk) as z:
        names = {i.filename: i.file_size for i in z.infolist()}
        listed = re.findall(r"^application-icon-(\d+):'([^']+)'", badging, re.M)
        picks = [p for _, p in sorted(listed, key=lambda x: -int(x[0])) if p.endswith((".png", ".webp"))]
        if not picks:
            picks = sorted((n for n in names if re.search(r"ic_launcher(_round)?\.(png|webp)$", n)), key=lambda n: -names[n])
        pick = next((p for p in picks if p in names), None)
        if pick:
            os.makedirs(d, exist_ok=True)
            with open(os.path.join(d, "auto-icon" + os.path.splitext(pick)[1]), "wb") as f:
                f.write(z.read(pick))


def details(pkg):
    """Hand-written info aur photos."""
    d = os.path.join(STORE, pkg)
    out = {}
    info = os.path.join(d, "info.json")
    if os.path.exists(info):
        with open(info, encoding="utf-8") as f:
            raw = json.load(f)
        out = {k: raw[k] for k in ("name", "developer", "category", "summary", "description") if raw.get(k)}
    for n in ("icon.png", "auto-icon.png", "auto-icon.webp"):
        if os.path.exists(os.path.join(d, n)):
            out["icon"] = f"store/{pkg}/{n}"
            break
    shots = sorted(s for e in ("png", "jpg", "jpeg", "webp") for s in glob.glob(os.path.join(d, "screenshots", "*." + e)))
    out["screenshots"] = [os.path.relpath(s, ROOT).replace(os.sep, "/") for s in shots]
    return out


def releases():
    r = subprocess.run(["gh", "api", "--paginate", "--slurp", f"repos/{os.environ['GITHUB_REPOSITORY']}/releases?per_page=100"],
                       check=True, capture_output=True, text=True).stdout
    return [x for page in json.loads(r) for x in page if not x["draft"] and not x["prerelease"]]


def build(rels, fetch, old):
    known = {a.get("assetId"): a for a in old}
    best, failed, total, past = {}, [], {}, {}
    for rel in rels:
        for asset in rel["assets"]:
            if not asset["name"].lower().endswith(".apk"):
                continue
            a = known.get(asset["id"])
            if a:
                a = {k: v for k, v in a.items() if k not in ("name", "history", "developer", "category", "summary", "description", "icon")}
                a["name"] = a["label"]
            else:
                with tempfile.TemporaryDirectory() as tmp:
                    p = os.path.join(tmp, "a.apk")
                    try:
                        fetch(asset, p)
                        a, badging = inspect(p)
                        save_icon(p, badging, a["package"])
                    except (subprocess.CalledProcessError, ValueError, zipfile.BadZipFile) as e:
                        failed.append(f"{asset['name']}: {e}")
                        continue
                a["label"] = a["name"]
            a.update(assetId=asset["id"], apk=asset["browser_download_url"],
                     updated=asset["updated_at"], whatsNew=(rel.get("body") or "").strip())
            total[a["package"]] = total.get(a["package"], 0) + asset.get("download_count", 0)
            past.setdefault(a["package"], {})[a["versionCode"]] = {"versionName": a["versionName"], "updated": a["updated"], "whatsNew": a["whatsNew"]}
            rank = lambda x: (x["versionCode"], len(x["abis"]) or 99, x["updated"])
            cur = best.get(a["package"])
            if cur is None or rank(a) > rank(cur):
                best[a["package"]] = a
    apps = [{**a, "downloads": total[p], "history": [past[p][v] for v in sorted(past[p], reverse=True)[:20]], **details(p)} for p, a in best.items()]
    return sorted(apps, key=lambda a: a["name"].lower()), failed


def load(name, empty):
    p = os.path.join(STORE, name)
    if not os.path.exists(p):
        return empty
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def firestore_rating(conf, pkg):
    """(average, ginti) Firestore se."""
    url = f"https://firestore.googleapis.com/v1/projects/{conf['project']}/databases/(default)/documents/apps/{pkg}:runAggregationQuery"
    body = {"structuredAggregationQuery": {"structuredQuery": {"from": [{"collectionId": "reviews"}]}, "aggregations": [
        {"alias": "n", "count": {}}, {"alias": "avg", "avg": {"field": {"fieldPath": "stars"}}}]}}
    req = urllib.request.Request(url, json.dumps(body).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=20) as r:
        f = json.load(r)[0]["result"]["aggregateFields"]
    avg = f["avg"].get("doubleValue", f["avg"].get("integerValue", 0))
    return round(float(avg), 1), int(f["n"]["integerValue"])


def add_ratings(apps, conf, ask=firestore_rating):
    if not (conf.get("project") and conf.get("apiKey")):
        for a in apps:
            a.pop("rating", None), a.pop("ratings", None)
        return
    for a in apps:
        try:
            a["rating"], a["ratings"] = ask(conf, a["package"])
        except (OSError, KeyError, ValueError, IndexError) as e:
            print(f"::warning::{a['package']} ki rating nahi mili, purani rakhi: {e}")


def site():
    """GitHub Pages chalu ho to share link usi page ka; warna khaali (tab app ka apna link chalta hai)."""
    try:
        r = subprocess.run(["gh", "api", f"repos/{os.environ['GITHUB_REPOSITORY']}/pages", "-q", ".html_url"], check=True, capture_output=True, text=True).stdout.strip()
        return r.replace("http://", "https://", 1)
    except (subprocess.CalledProcessError, OSError):
        return ""


def news(name, need, old, failed):
    """broadcast.json / festivals.json. Galti ho to purani list chalti rahe aur Actions me laal nishan aaye."""
    try:
        rows = load(name, [])
        if not isinstance(rows, list):
            raise ValueError("sabse bahar [ ] hona chahiye")
        seen = set()
        for i, x in enumerate(rows, 1):
            for k, rule in need.items():
                v = x.get(k, "")
                if not (isinstance(v, str) and re.fullmatch(rule, v)):
                    raise ValueError(f"{i} number me '{k}' theek nahi: {v!r}")
                for m in re.findall(r"\d{4}-\d\d-\d\d(?: \d\d:\d\d)?", v if k in ("from", "to", "countdown", "date", "end") else ""):
                    datetime.datetime.strptime(m, "%Y-%m-%d %H:%M" if " " in m else "%Y-%m-%d")
            if "id" in need and name == "broadcast.json":
                if x["id"] in seen:
                    raise ValueError(f"id {x['id']!r} do baar hai")
                seen.add(x["id"])
        return rows
    except (ValueError, AttributeError) as e:
        failed.append(f"store/{name}: {e}")
        return old


WHEN = r"\d{4}-\d\d-\d\d( \d\d:\d\d)?"
CAST = {"id": r"[\w-]{1,40}", "from": WHEN, "to": f"({WHEN})?", "countdown": f"({WHEN})?"}
FEST = {"id": r"[a-z]+", "date": r"\d{4}-\d\d-\d\d", "end": r"(\d{4}-\d\d-\d\d)?"}


def gh_fetch(asset, path):
    with open(path, "wb") as f:
        subprocess.run(["gh", "api", "-H", "Accept: application/octet-stream",
                        f"repos/{os.environ['GITHUB_REPOSITORY']}/releases/assets/{asset['id']}"], check=True, stdout=f)


if __name__ == "__main__":
    was = json.load(open(OUT, encoding="utf-8")) if os.path.exists(OUT) else {"apps": []}
    old = was["apps"]
    apps, failed = build(releases(), gh_fetch, old)
    conf = load("reviews.json", {})
    add_ratings(apps, conf)
    contact = load("contact.json", {})
    contact["site"] = contact.get("site") or site()
    casts, fests = news("broadcast.json", CAST, was.get("broadcast", []), failed), news("festivals.json", FEST, was.get("festivals", []), failed)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump({"apps": apps, "banners": load("banners.json", []), "reviews": conf, "contact": contact,
                   "festivals": fests, "broadcast": casts}, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(f"{len(apps)} apps store me hain")
    for x in failed:
        print(f"::error::Add nahi hua - {x}")
    sys.exit(1 if failed else 0)
