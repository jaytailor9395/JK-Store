#!/usr/bin/env python3
"""GitHub Releases ki APK files se store/apps.json banata hai.

Naam, version, size, icon APK ke andar se aate hain.
Extra jaankari (optional): store/<package>/info.json, icon.png, screenshots/*.png
"""
import datetime, glob, hashlib, json, os, re, subprocess, sys, tempfile, urllib.request, zipfile

import delta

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
        "permissions": sorted(
            p for p in set(re.findall(r"^uses-permission(?:-sdk-23)?: name='([^']+)'", t, re.M))
            if not p.endswith(".DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION")  # AGP khud banave che, user ne batavva jevu nathi
        ),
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


def fresh(path):
    """Photo ke link me uska fingerprint: photo badle to link badle, tab har phone nayi photo khud laata hai."""
    f = os.path.join(ROOT, path)
    if not path.startswith("store/") or not os.path.isfile(f):
        return path  # bahar ka link ya pehle se ?v= wala
    with open(f, "rb") as x:
        return f"{path}?v={hashlib.sha256(x.read()).hexdigest()[:8]}"


def icon_for(d, code):
    """icon-from-6.png = versionCode 6 aane par hi: list ka icon hamesha phone me lagne wali app jaisa rahe."""
    hit = [(int(m.group(1)), n) for n in (os.listdir(d) if os.path.isdir(d) else []) for m in [re.fullmatch(r"icon-from-(\d+)\.png", n)] if m and int(m.group(1)) <= code]
    return [max(hit)[1]] if hit else []


def details(pkg, code=0):
    """Hand-written info aur photos."""
    d = os.path.join(STORE, pkg)
    out = {}
    info = os.path.join(d, "info.json")
    if os.path.exists(info):
        with open(info, encoding="utf-8") as f:
            raw = json.load(f)
        out = {k: raw[k] for k in ("name", "developer", "category", "summary", "description", "video", "kids", "tags", "ram") if raw.get(k)}
    for n in icon_for(d, code) + ["icon.png", "auto-icon.png", "auto-icon.webp"]:
        if os.path.exists(os.path.join(d, n)):
            out["icon"] = fresh(f"store/{pkg}/{n}")
            break
    for n in ("before", "after"):  # "pehle aur baad me" ki do photo
        hit = [p for e in ("png", "jpg", "jpeg", "webp") for p in glob.glob(os.path.join(d, f"{n}.{e}"))]
        if hit:
            out[n] = fresh(os.path.relpath(hit[0], ROOT).replace(os.sep, "/"))
    if "video" not in out and os.path.exists(os.path.join(d, "trailer.mp4")):
        out["video"] = fresh(f"store/{pkg}/trailer.mp4")  # trailer badle to phone me rakha purana na chale
    shots = sorted(s for e in ("png", "jpg", "jpeg", "webp") for s in glob.glob(os.path.join(d, "screenshots", "*." + e)))
    news = sorted(s for e in ("png", "jpg", "jpeg", "webp") for s in glob.glob(os.path.join(d, "new", "*." + e)))
    if news:  # naye version ki photo, update se pehle dikhti hain
        out["news"] = [fresh(os.path.relpath(s, ROOT).replace(os.sep, "/")) for s in news]
    out["screenshots"] = [fresh(os.path.relpath(s, ROOT).replace(os.sep, "/")) for s in shots]
    return out


RETIRED_TAG_PREFIXES = ("jk-player-", "jk-volleyball-step1-")  # step1: juni web-view vali volleyball, have asli game ave che  # app hati nakhi pan GitHub release delete nathi thai sakta; e tags future build me kabhi count na thay


def releases():
    r = subprocess.run(["gh", "api", "--paginate", "--slurp", f"repos/{os.environ['GITHUB_REPOSITORY']}/releases?per_page=100"],
                       check=True, capture_output=True, text=True).stdout
    return [x for page in json.loads(r) for x in page
            if not x["draft"] and not x["tag_name"].startswith(RETIRED_TAG_PREFIXES)]


FACTS = ("versionCode", "versionName", "minSdk", "abis", "permissions", "size", "sha256")
SMALL = 15 << 20  # itna bada patch repo me nahi rakhte


def small(app, fetch, was, failed):
    """Pichhle version se naye tak ka chhota patch, agar aadhe se kaafi kam ho."""
    d = os.path.join(STORE, app["package"], "delta")
    prev = next((h for h in app["history"] if h["versionCode"] < app["versionCode"] and h["abis"] == app["abis"]), None)
    keep = None
    if prev:
        key = f"{prev['sha256'][:12]}-{app['sha256'][:12]}"
        keep = os.path.join(d, key + ".jkp")
        app["deltaKey"] = key
        if was.get("deltaKey") != key and app["size"] < 200 << 20:
            try:
                with tempfile.TemporaryDirectory() as tmp:
                    a, b = os.path.join(tmp, "a.apk"), os.path.join(tmp, "b.apk")
                    fetch({"id": prev.get("assetId")}, a)
                    fetch({"id": app.get("assetId")}, b)
                    p = delta.make(a, b)
                    with open(b, "rb") as f:
                        ok = delta.apply(a, p) == f.read()
                if ok and len(p) < min(SMALL, app["size"] * .6):
                    os.makedirs(d, exist_ok=True)
                    with open(keep, "wb") as f:
                        f.write(p)
            except (OSError, subprocess.CalledProcessError, ValueError, zipfile.BadZipFile) as e:
                print(f"::warning::{app['package']} ka chhota update nahi bana, poori file chalegi: {e}")
        if os.path.exists(keep):
            app["deltas"] = [{"from": prev["versionCode"], "fromSha": prev["sha256"], "size": os.path.getsize(keep),
                              "url": os.path.relpath(keep, ROOT).replace(os.sep, "/")}]
    for f in glob.glob(os.path.join(d, "*.jkp")):  # purane patch ab kisi kaam ke nahi
        if f != keep:
            os.remove(f)


def build(rels, fetch, old):
    known = {}
    for a in old:
        for x in (a, a.get("beta") or {}, *a.get("history", [])):
            if x.get("assetId") and "permissions" in x:
                known[x["assetId"]] = {k: x[k] for k in ("package", "label", *FACTS)}
    best, beta, failed, total, past = {}, {}, [], {}, {}
    rank = lambda x: (x["versionCode"], len(x["abis"]) or 99, x["updated"])
    for rel in rels:
        for asset in rel["assets"]:
            if not asset["name"].lower().endswith(".apk"):
                continue
            a = known.get(asset["id"])
            if a:
                a = {**a, "name": a["label"]}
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
            if rel.get("prerelease"):  # beta tester club
                if a["package"] not in beta or rank(a) > rank(beta[a["package"]]):
                    beta[a["package"]] = a
                continue
            mine = past.setdefault(a["package"], {})
            if a["versionCode"] not in mine or rank(a) > rank(mine[a["versionCode"]]):
                mine[a["versionCode"]] = a
            cur = best.get(a["package"])
            if cur is None or rank(a) > rank(cur):
                best[a["package"]] = a
    line = lambda a: {k: a[k] for k in ("package", "label", "whatsNew", "updated", "apk", "assetId", *FACTS)}
    apps = []
    for p, a in best.items():
        x = {**a, "downloads": total[p], "history": [line(past[p][v]) for v in sorted(past[p], reverse=True)[:20]], **details(p, a["versionCode"])}
        if p in beta and beta[p]["versionCode"] > a["versionCode"]:
            x["beta"] = line(beta[p])
        before = next((o for o in old if o["package"] == p), {})
        small(x, fetch, before, failed)
        try:
            x["patches"] = patches(x, before.get("patches"))
        except (ValueError, KeyError, TypeError) as e:  # patch ki file galat ho to bhi app list me rahe
            x["patches"] = before.get("patches", [])
            failed.append(f"{p} ki patch history: {e}")
        apps.append(x)
    return sorted(apps, key=lambda a: a["name"].lower()), failed


def plain(x):
    """Patch ka likha hua, line ki list me. Ek hi text ho ya list, dono chalega."""
    rows = x if isinstance(x, list) else str(x or "").split("\n")
    return [re.sub(r"^[-•\s]+", "", str(r)).strip()[:200] for r in rows if str(r).strip(" -•")][:12]


def patches(app, was):
    """Chhote sudhar (patch) ki alag history: version wahi rehta hai, isliye Releases me nahi dikhte.
    1. store/<package>/history.json ki "patches" list (haath se ya us app ke patch workflow se).
    2. Naya patch jo sirf patch file me hai: patch.json (Cricket), patch/<code>.json (Ludo, Volleyball), game.json (Car). Ek baar dikha to list me rehta hai."""
    d = os.path.join(STORE, app["package"])
    names = {h["versionCode"]: h["versionName"] for h in app["history"]}
    out = {}

    def put(code, n, date="", v="", words=None):
        k = (int(code), int(n))
        x = out.setdefault(k, {"v": str(v or names.get(k[0], "")), "code": k[0], "n": k[1], "date": str(date or ""), "en": [], "hi": [], "gu": []})
        x["date"] = x["date"] or str(date or "")
        for g in ("en", "hi", "gu"):
            x[g] = x[g] or plain((words or {}).get(g))

    def read(name):
        try:
            with open(os.path.join(d, name), encoding="utf-8") as f:
                return json.load(f)
        except (OSError, ValueError):
            return None

    for x in (read("history.json") or {}).get("patches", []):
        put(x["code"], x["n"], x.get("date"), x.get("v"), x)
    for x in was or []:
        put(x["code"], x["n"], x.get("date"), x.get("v"), x)
    today = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(minutes=330)).strftime("%Y-%m-%d")
    q = read("patch.json")
    if isinstance(q, dict) and q.get("patch") and q.get("code"):
        put(q["code"], q["patch"], today, words=q.get("note") if isinstance(q.get("note"), dict) else {"en": q.get("note")})
    for f in sorted(glob.glob(os.path.join(d, "patch", "*.json"))):
        q = read(os.path.join("patch", os.path.basename(f)))
        if isinstance(q, dict) and isinstance(q.get("data"), str):
            q = json.loads(q["data"])
            if q.get("for") and q.get("n"):
                put(q["for"], q["n"], q.get("date") or today, words=q.get("note") if isinstance(q.get("note"), dict) else {"en": q.get("note")})
    q = read("game.json")
    if isinstance(q, dict) and isinstance(q.get("data"), str):
        for x in json.loads(q["data"]).get("patches", []):
            if isinstance(x, dict) and (x.get("n") or x.get("id")) and str(x.get("n") or x.get("id")).isdigit():
                w = x.get("note") or x.get("notes") or x.get("text")
                put(x.get("code") or x.get("min_code") or app["versionCode"], x.get("n") or x["id"], x.get("date") or today, words=w if isinstance(w, dict) else {"en": w})
    return [out[k] for k in sorted(out, reverse=True)][:60]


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
            if "id" in need and name != "festivals.json":
                if x["id"] in seen:
                    raise ValueError(f"id {x['id']!r} do baar hai")
                seen.add(x["id"])
        return rows
    except (ValueError, AttributeError) as e:
        failed.append(f"store/{name}: {e}")
        return old


WHEN = r"\d{4}-\d\d-\d\d( \d\d:\d\d)?"
CAST = {"id": r"[\w-]{1,40}", "from": WHEN, "to": f"({WHEN})?", "countdown": f"({WHEN})?"}
STORY = {"id": r"[\w-]{1,40}", "title": r".{1,80}", "from": WHEN, "to": f"({WHEN})?"}
SOON = {"id": r"[\w-]{1,40}", "name": r".{1,60}", "date": f"({WHEN})?"}
VOTE = {"id": r"[\w-]{1,40}", "ask": r".{1,120}", "to": f"({WHEN})?"}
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
    stories, soon = news("stories.json", STORY, was.get("stories", []), failed), news("soon.json", SOON, was.get("soon", []), failed)
    votes = news("vote.json", VOTE, [was["vote"]] if was.get("vote") else [], failed)
    stories, soon = ([{**x, "image": fresh(x["image"])} if x.get("image") else x for x in l] for l in (stories, soon))
    patches = [json.load(open(p, encoding="utf-8")) for p in sorted(glob.glob(os.path.join(STORE, "com.jk.store", "patch", "*.json")))]  # JK Store ke apne patch
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump({"patches": patches, "maintenance": load("com.jk.store/maintenance.json", {}), "apps": apps, "banners": [{**b, "image": fresh(b["image"])} if isinstance(b, dict) and b.get("image") else b for b in load("banners.json", [])], "reviews": conf, "contact": contact,
                   "festivals": fests, "broadcast": casts, "stories": stories, "soon": soon, "vote": votes[0] if votes else {}}, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(f"{len(apps)} apps store me hain")
    for x in failed:
        print(f"::error::Add nahi hua - {x}")
    sys.exit(1 if failed else 0)
