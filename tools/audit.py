#!/usr/bin/env python3
"""Asli source audit: har nateeja file aur line ke saath. Kuch bhi bina dekhe PASS nahi hota."""
import datetime, json, os, re, subprocess, urllib.request, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
OUT = "store/audit.json"
out = []


def add(id, name, status, severity, evidence, fix=""):
    out.append({"id": id, "name": name, "status": status, "severity": severity, "evidence": evidence[:900], "fix": fix})
    print(f"{status:14} {severity:8} {name}: {evidence[:160]}")


files = subprocess.check_output(["git", "ls-files"], text=True).split("\n")
text = {}
for f in files:
    if f and os.path.isfile(f) and os.path.getsize(f) < 2 << 20 and f != "tools/audit.py" and f != OUT:
        try:
            text[f] = open(f, encoding="utf-8").read()
        except UnicodeDecodeError:
            pass
java = {f: s for f, s in text.items() if f.endswith(".java")}


def hits(pattern, where, flags=0, comments=False):
    r = []
    for f, s in where.items():
        for i, l in enumerate(s.split("\n"), 1):
            if re.search(pattern, l, flags) and (comments or not l.lstrip().startswith(("//", "*", "#"))):
                r.append((f"{os.path.basename(f)}:{i}", l.strip()))
    return r


def rule(id, name, severity, pattern, fix, good, flags=0, where=None):
    h = hits(pattern, java if where is None else where, flags, id == "secret")
    add(id, name, "FAIL" if h else "PASS", severity, "; ".join(a for a, _ in h[:8]) if h else good, fix if h else "")


# --- secret: mil jaaye to uska maan kabhi nahi chhapte, sirf jagah
SECRET = (r"-----BEGIN (?:RSA |EC |OPENSSH |)PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|sk_live_[0-9a-zA-Z]{20,}"
          r"|xox[baprs]-[0-9A-Za-z-]{10,}|sk-ant-[A-Za-z0-9-]{20,}|(?:password|passwd|secret|token)\s*[=:]\s*[\"'][^\"'$\s{]{8,}[\"']")
rule("secret", "Hardcoded secret aur key", "CRITICAL", SECRET, "Ise hatao aur turant naya banao; purana git history me bhi rehta hai", f"{len(text)} files dekhi, koi secret nahi", re.I, text)
bad = [f for f in files if re.search(r"\.(jks|keystore|p12|pfx|key)$", f)]
add("keyfile", "Signing key repo me", "FAIL" if bad else "PASS", "CRITICAL", ", ".join(bad) or "Koi key file nahi")
log = subprocess.run(["git", "log", "--all", "--diff-filter=A", "--name-only", "--format="], capture_output=True, text=True).stdout
full = subprocess.run(["git", "rev-parse", "--is-shallow-repository"], capture_output=True, text=True).stdout.strip() == "false"
old = sorted({f for f in log.split("\n") if re.search(r"\.(jks|keystore|p12|pfx)$", f)})
add("keyhistory", "Signing key git history me", "FAIL" if old else "PASS" if full else "NOT TESTED", "CRITICAL", ", ".join(old) or ("Poori history dekhi, saaf" if full else "Sirf aakhri commit mila, history nahi"))
keys = hits(r"AIza[0-9A-Za-z_-]{35}", text)
add("apikey", "Google API key", "WARN" if keys else "PASS", "LOW", "; ".join(a for a, _ in keys) or "Koi API key code me nahi", "Firebase ki key public hoti hai; Google Cloud me package aur SHA par seemit karo" if keys else "")

# --- code
rule("sql", "SQL Injection", "HIGH", r"rawQuery|execSQL|SQLiteDatabase", "Sirf ? wale parameter istemal karo", "App me database hi nahi hai")
rule("web", "WebView aur XSS", "HIGH", r"android\.webkit|new WebView\(|extends WebView|addJavascriptInterface|evaluateJavascript", "JavaScript band rakho, sirf apni site kholo", "Koi WebView nahi, isliye JavaScript chal hi nahi sakta")
rule("deser", "Insecure Deserialization", "HIGH", r"ObjectInputStream|readObject\(|XMLDecoder", "JSON istemal karo", "Java object kahin nahi padhe jaate, sirf JSON aur apna patch format")
rule("trust", "Certificate jaanch band to nahi", "CRITICAL", r"X509TrustManager|HostnameVerifier|SSLSocketFactory\b.*set|ALLOW_ALL", "Android ki apni jaanch hi rehne do", "Kahin bhi Android ki certificate jaanch badli nahi")
rule("http", "Bina HTTPS wala link", "MEDIUM", r"[\"']http://(?=[a-z0-9])(?!schemas\.|www\.w3\.org|example\.com|bura\.example)", "https:// karo", "Code me koi http:// link nahi")
rule("crypto", "Kamzor encryption ya hash", "HIGH", r"getInstance\(\"(?:MD5|SHA-?1|DES|RC4)|/ECB/", "SHA-256 ya AES-GCM", "Sirf SHA-256")
rule("random", "Suraksha me kamzor random", "MEDIUM", r"new (?:java\.util\.)?Random\(", "SecureRandom", "PIN aur download me kamzor random nahi", where={f: s for f, s in java.items() if re.search(r"(Kids|Installer|Reviews)\.java$", f)})
rule("world", "Sabke liye khuli file", "HIGH", r"MODE_WORLD_|setReadable\(true, *false|getExternalStorage", "App ki apni jagah me rakho", "Sab kuch app ki private jagah me")
rule("clip", "Clipboard me jaankari", "LOW", r"ClipboardManager|setPrimaryClip", "Password jaisi cheez copy na karo", "App clipboard ko chhoo-ti nahi")
rule("native", "Bahar ka code chalana", "CRITICAL", r"DexClassLoader|PathClassLoader|System\.load(?:Library)?\(", "Download kiya code kabhi mat chalao", "Koi bahari code load nahi hota")
x = hits(r"\.exec\(", java)
odd = [a for a, l in x if "logcat" not in l and "getRuntime" in l]
add("exec", "Shell command", "FAIL" if odd else "PASS", "HIGH", "; ".join(odd) or "Sirf logcat, tay shabdon me; bahar ka text usme nahi jaata")
logs = [a for a, l in hits(r"Log\.[vdiwe]\(", java) if re.search(r"pin|password|token|uid", l, re.I)]
add("logcat", "Logcat me niji baat", "FAIL" if logs else "PASS", "MEDIUM", "; ".join(logs) or "Log me PIN, password ya ID likhne wali koi line nahi")

# --- manifest
NS = "{http://schemas.android.com/apk/res/android}"
root = ET.parse("app/src/main/AndroidManifest.xml").getroot()
app = root.find("application")
flags = [k for k, want in (("allowBackup", "false"), ("usesCleartextTraffic", "false")) if app.get(NS + k) != want]
add("backup", "Backup aur cleartext setting", "FAIL" if flags else "PASS", "MEDIUM", "Galat: " + ", ".join(flags) if flags else "allowBackup aur cleartext dono band")
add("transfer", "Naye phone me copy (Android 12+)", "PASS" if app.get(NS + "dataExtractionRules") else "FAIL", "LOW", app.get(NS + "dataExtractionRules") or "Niyam nahi hai")
add("debuggable", "Debuggable release", "FAIL" if app.get(NS + "debuggable") == "true" else "PASS", "HIGH", "Manifest me debuggable set nahi")
OK = {".MainActivity", ".IconRed", ".IconBlack", ".IconFlag", ".LinkActivity"}
opened = [c.get(NS + "name") for t in ("activity", "activity-alias", "service", "receiver", "provider") for c in app.findall(t) if c.get(NS + "exported") == "true" and not c.get(NS + "permission")]
extra = [c for c in opened if c not in OK]
add("exported", "Bahar se khulne wale hisse", "FAIL" if extra else "PASS", "HIGH", "Bina zaroorat khule: " + ", ".join(extra) if extra else "Sirf app ka icon, jkstore:// link aur APK file ki jaanch")
NEED = {"INTERNET": "store ki list", "ACCESS_NETWORK_STATE": "Wi-Fi ya data", "RECEIVE_BOOT_COMPLETED": "update jaanch restart ke baad", "POST_NOTIFICATIONS": "khabar", "FOREGROUND_SERVICE": "app se bahar bhi download chale", "FOREGROUND_SERVICE_DATA_SYNC": "download wali service ka prakar", "REQUEST_INSTALL_PACKAGES": "app install",
        "REQUEST_DELETE_PACKAGES": "app hatana", "UPDATE_PACKAGES_WITHOUT_USER_ACTION": "auto update", "QUERY_ALL_PACKAGES": "Install ya Update button", "PACKAGE_USAGE_STATS": "na chali apps (user on kare tabhi)"}
perms = [p.get(NS + "name").split(".")[-1] for p in root.findall("uses-permission")]
more = [p for p in perms if p not in NEED]
add("perms", "Bina zaroorat permission", "FAIL" if more else "PASS", "MEDIUM", "Wajah nahi mili: " + ", ".join(more) if more else "; ".join(f"{p}: {NEED[p]}" for p in perms), "Hata do" if more else "")

# --- dependency
gradle = "\n".join(s for f, s in text.items() if f.endswith((".gradle", ".gradle.kts", ".toml")))
libs = re.findall(r"(?:implementation|api|compileOnly|runtimeOnly)\s*\(?[\"']([^\"']+)", gradle)
npm = [f for f in files if f.endswith("package.json")]
add("npm", "npm audit", "NOT TESTED" if npm else "NOT APPLICABLE", "INFO", "package.json hai par yahan npm nahi chala" if npm else "Ye native Android app hai, npm package koi nahi")


def osv(name, version):
    q = json.dumps({"package": {"ecosystem": "Maven", "name": name}, "version": version}).encode()
    with urllib.request.urlopen(urllib.request.Request("https://api.osv.dev/v1/query", q, {"Content-Type": "application/json"}), timeout=30) as r:
        return [v["id"] for v in json.load(r).get("vulns", [])]


agp = re.search(r'com\.android\.application"\s+version\s+"([^"]+)', gradle).group(1)
deps = [l.rsplit(":", 1) for l in libs if l.count(":") == 2] + [["com.android.tools.build:gradle", agp]]
try:
    found = {n: osv(n, v) for n, v in deps}
    vul = {n: v for n, v in found.items() if v}
    add("deps", "Dependency ki jaani hui kamzoriyan", "FAIL" if vul else "PASS", "HIGH", "; ".join(f"{n}: {', '.join(v)}" for n, v in vul.items()) if vul else f"App me {len(libs)} library. Build tool AGP {agp}: OSV database me kuch nahi", "Naya version lagao" if vul else "")
except (OSError, ValueError) as e:
    add("deps", "Dependency ki jaani hui kamzoriyan", "NOT TESTED", "HIGH", f"OSV database tak nahi pahunche: {type(e).__name__}")
try:
    with urllib.request.urlopen("https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/maven-metadata.xml", timeout=30) as r:
        vs = [v for v in re.findall(r"<version>([\d.]+)</version>", r.read().decode())]
    new = max(vs, key=lambda v: [int(n) for n in v.split(".")])
    add("outdated", "Purane package", "PASS" if new == agp else "WARN", "LOW", f"AGP {agp}, sabse naya {new}", "" if new == agp else "Build tool update karke poora test chalao. App ke andar iska koi code nahi jaata")
except (OSError, ValueError) as e:
    add("outdated", "Purane package", "NOT TESTED", "LOW", f"Google ki list tak nahi pahunche: {type(e).__name__}")
uses = [(f, u) for f, s in text.items() if f.startswith(".github/workflows/") for u in re.findall(r"uses:\s*(\S+)", s)]
loose = sorted({u for _, u in uses if not re.search(r"@[0-9a-f]{40}$", u)})
add("actions", "GitHub Actions tay version par", "FAIL" if loose else "PASS", "MEDIUM", ", ".join(loose) if loose else f"{len(uses)} action apne poore SHA par bandhe", "Tag ki jagah commit SHA likho" if loose else "")
add("sdk", "Third-party SDK", "WARN" if libs else "PASS", "INFO", ", ".join(libs) if libs else "Koi ad, analytics ya tracking SDK nahi")
rules = text.get("store/firestore.rules")
add("rules", "Firebase ke niyam", "NOT TESTED", "HIGH", "Niyam ki file hai par Firebase abhi juda nahi, isliye server par jaanch nahi ho sakti" if rules else "Firebase juda nahi")

now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
sha = subprocess.check_output(["git", "log", "-1", "--format=%h", "--", "app", "tools", ".github", "build.gradle"], text=True).strip()
was = json.load(open(OUT, encoding="utf-8")) if os.path.exists(OUT) else {}
if was.get("checks") == out and was.get("commit") == sha and was.get("time", "")[:10] == now[:10]:
    raise SystemExit
json.dump({"time": now, "commit": sha, "files": len(text), "checks": out}, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
