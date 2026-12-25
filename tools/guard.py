#!/usr/bin/env python3
"""Security aur App Health ka test: nateeje sach hain ya nahi, ye alag se milakar."""
import json, re, sys, time
from phone import *

SDK = int(sh("getprop ro.build.version.sdk"))
SEC, DEVICE, HEALTH = 0, 1, 2
WEIGHT = {"CRITICAL": 40, "HIGH": 20, "MEDIUM": 10, "LOW": 4, "INFO": 0}


def now():
    try:
        return {r["id"]: r for r in json.loads(sh(f"run-as {PKG} cat files/guard-now.json"))}
    except ValueError:
        return {}


def past():
    try:
        return json.loads(sh(f"run-as {PKG} cat files/guard-past.json"))
    except ValueError:
        return []


def security(m):
    s = 100
    for r in m.values():
        if r["r"] == SEC:
            s -= {"FAIL": WEIGHT[r["v"]], "WARN": WEIGHT[r["v"]] // 2}.get(r["s"], 0)
    return max(0, s)


def health(m):
    got = []
    for g in {r["g"] for r in m.values() if r["r"] == HEALTH}:
        v = [({"PASS": 100, "WARN": 55, "FAIL": 0}[r["s"]], {"HIGH": 3, "MEDIUM": 2}.get(r["v"], 1)) for r in m.values() if r["r"] == HEALTH and r["g"] == g and r["s"] in ("PASS", "WARN", "FAIL")]
        if v:
            got.append(int(sum(a * b for a, b in v) / sum(b for _, b in v) + .5))
    return int(sum(got) / len(got) + .5) if len(got) >= 4 else -1


def scan(name, wait=150):
    n = len(past())
    find_tap(name)
    for _ in range(wait // 3):
        time.sleep(3)
        if len(past()) > n:
            time.sleep(3)
            return True
        alive()
    bad.append(f"{name} poora nahi hua")
    return False


def is_(m, id, *want):
    got = m.get(id, {}).get("s")
    if got not in want:
        bad.append(f"{id}: {got}, chahiye {want}: {m.get(id, {}).get('p')}")


fresh()
sh("locksettings clear --old 1234")
start()
time.sleep(3)
popup()
part("Security aur App Health")
time.sleep(1)
shot("01-khaali")
if xml().count("score:NOT TESTED") != 2:
    bad.append("bina scan ke score dikha")
scan("Full System Diagnostic", 260)
shot("02-nateeja")
m = now()
for r in m.values():
    print(f"{r['s']:15} {r['v']:9} {r['id']:14} {r['p'][:170]}", flush=True)
for r in m.values():
    if "Jaanch nahi chal paayi" in r["p"]:
        bad.append(f"jaanch chali hi nahi: {r['id']} {r['p']}")
    if not r["p"]:
        bad.append(f"bina saboot: {r['id']}")
# jinka sach hume pata hai
if int(re.findall(r"\d+", m.get("start", {}).get("p", "0"))[0]) > 8000:
    bad.append("khulne ka samay jhootha: " + m["start"]["p"])
is_(m, "sign", "NOT TESTED")  # test build asli key se nahi
is_(m, "adb", "FAIL")
is_(m, "emulator", "WARN")
is_(m, "screenlock", "FAIL")
is_(m, "lock", "WARN")
is_(m, "list", "FAIL")
is_(m, "xss", "NOT APPLICABLE")
is_(m, "battery", "NOT TESTED")
is_(m, "mitm", "PASS", "NOT TESTED")
for i in ("clear", "path", "input", "exported", "files", "prefs", "backup", "tls", "api", "rw", "settings", "resources", "nav", "features", "init", "crash", "online", "logcat"):
    is_(m, i, "PASS")
if SDK < 30:
    is_(m, "anr", "NOT TESTED")
if not any(k.startswith("src_") for k in m):
    bad.append("source audit nahi aayi")
back()
time.sleep(1)
shot("03-dashboard")
x = xml()
want_s, want_h = security(m), health(m)
print("SCORE:", want_s, want_h, re.findall(r"score:\w+", x), flush=True)
if f"score:{want_s}" not in x or f"score:{want_h}" not in x:
    bad.append(f"score hisaab se alag: chahiye {want_s} {want_h}")
for i in range(6):
    swipe(.5, .75, .5, .3)
    shot(f"04-dashboard{i}")

# --- safe auto-fix: faltu cache
sh(f"run-as {PKG} mkdir -p cache/img")
sh(f"run-as {PKG} dd if=/dev/zero of=cache/img/kachra bs=1048576 count=130")
home()
part("Security aur App Health")
scan("Complete App Health Scan", 200)
m = now()
print("CACHE:", m.get("cachesize"), flush=True)
if m.get("cachesize", {}).get("f") != "FIXED" or "kachra" in sh(f"run-as {PKG} ls cache/img"):
    bad.append("faltu cache khud saaf nahi hua")
back()

# --- setting badalna aur wapas lena
if SDK >= 28:
    sh("locksettings set-pin 1234")
    home()
    part("Security aur App Health")
    for _ in range(12):  # saare mudde ki list
        t = re.findall(r'text="(Saare \d+ dekho)"', xml())
        if t and tap_text(t[0], above=int(size()[1] - 70 * dp)):
            break
        swipe(.5, .7, .5, .4)
    time.sleep(2)
    find_tap("App lock on karo")
    time.sleep(1.5)
    tap_text("THEEK HAI") or tap_text("Theek hai")
    time.sleep(3)
    if 'name="lock" value="true"' not in pref("jk"):
        bad.append("App lock fix nahi laga")
    is_(now(), "lock", "PASS")
    part("Security aur App Health") if not shows("Security aur App Health") else None
    home_ok = pref("vitals")
    if "undo_lock" not in home_ok:
        bad.append("wapas lene ka raasta nahi bacha")
    sh("locksettings clear --old 1234")
    setp("boolean", "lock", None)

# --- asli crash: pakda jaana chahiye
if SDK >= 28:
    home()
    sh(f"am crash {PKG}")
    time.sleep(4)
    adb("logcat", "-b", "crash", "-c")  # ye humne khud karaya
    home()
    part("Security aur App Health")
    scan("Stability Audit", 60)
    m = now()
    print("CRASH:", m.get("crash"), flush=True)
    is_(m, "crash", "WARN", "FAIL")
    shot("05-crash")
    back()

# --- PDF
find_tap("PDF share karo")
time.sleep(5)
shot("06-share")
adb("shell", f"run-as {PKG} cat cache/JK-Store-Security-Health-Report.pdf > /data/local/tmp/r.pdf")
adb("pull", "/data/local/tmp/r.pdf", "shots/report.pdf")
if not open("shots/report.pdf", "rb").read(5) == b"%PDF-":
    bad.append("PDF nahi bani")

# --- bina internet: jhootha PASS nahi
sh("input keyevent 4")
sh("input keyevent 3")
time.sleep(1.5)
sh("svc wifi disable; svc data disable")
time.sleep(4)
if "bytes from" not in sh("ping -c1 -W2 github.com"):
    home()
    part("Security aur App Health")
    scan("Network Security Scan", 120)
    m = now()
    is_(m, "tls", "NOT TESTED")
    is_(m, "mitm", "NOT TESTED")
    shot("07-bina-internet")
sh("svc wifi enable; svc data enable")
if SDK >= 28:  # jaan-boojh kar karaya crash ginti me nahi
    log = adb("logcat", "-d").stdout.decode(errors="replace")
    rest = [l for l in re.findall(r"Process: " + re.escape(PKG) + r".*\n.*", log) if "shell-induced crash" not in l]
    adb("logcat", "-c")
    if rest:
        bad.append("app crash hui: " + rest[0][:300])
finish()
