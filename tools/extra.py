
def probe(tag):
    sh("am force-stop com.jk.probe; logcat -c; monkey -p com.jk.probe -c android.intent.category.LAUNCHER 1")
    time.sleep(25)
    x = sh("logcat -d")
    print(tag, [l.split(": ", 1)[-1] for l in x.splitlines() if "PROBE" in l or "JKCheck days" in l or "SCRIPT ERROR" in l or "USER ERROR" in l], flush=True)
    shot(tag)
    return x
print(adb("install", "tools/tmp/probe.apk").stdout.decode())
time.sleep(5)
x = probe("p1-bahar")
if "state=out" not in x: bad.append("probe bahar se: out nahi")
sh("am force-stop com.jk.probe")
home()
print(sh("am start -a android.intent.action.VIEW -d 'jkstore://app?id=com.jk.probe'"))
time.sleep(8)
shot("p2-store")
find_tap("JK Store se verify karo")
for i in range(20):
    time.sleep(3)
    if source("com.jk.probe") == PKG: break
    for t in ("Install", "INSTALL", "Update", "UPDATE", "NEXT"):
        if tap_text(t, dialog=True): break
print("PROBE SOURCE", source("com.jk.probe"))
x = probe("p3-verify-baad")
if "state=ok" not in x or "saved=true" not in x: bad.append("probe verify ke baad: ok nahi")
k = "kit-app/build/outputs/apk/release/kit-app-release.apk"
print(adb("install", k).stdout.decode())
def kit(tag):
    sh("am force-stop com.jk.kit; logcat -c; monkey -p com.jk.kit -c android.intent.category.LAUNCHER 1")
    time.sleep(6)
    shot(tag)
    print(tag, [l for l in sh("logcat -d -s KIT").splitlines() if "run=" in l], flush=True)
kit("k1-bahar")
sh("settings put global auto_time 0; su 0 toybox date -s @$(($(date +%s)+691200))")
adb("root"); time.sleep(4)
sh("settings put global auto_time 0; toybox date -s @$(($(date +%s)+691200))")
kit("k2-8-din-baad")
sh("pm uninstall com.jk.kit"); print(adb("install", "-i", PKG, k).stdout.decode())
kit("k3-store-se")
