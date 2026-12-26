"""Emulator par JK Player chalavi ne screenshot ane trailer banave. Channel badha ahiya j banela test video che."""
import os, re, subprocess, time, functools, threading, http.server

PKG = "com.jk.player"
OUT = "shots"
os.makedirs(OUT + "/screenshots", exist_ok=True)
os.makedirs("/tmp/www", exist_ok=True)
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

def run(*a, **k): return subprocess.run(a, check=True, capture_output=True, **k).stdout
def adb(*a): return run("adb", *a)
def sh(cmd): return adb("shell", cmd).decode()

CHANNELS = [("Demo One", "Demo", "0x7a1f10", "0xe0662b"), ("Demo Two", "Demo", "0x0f3d6e", "0x2bb0e0"),
            ("Nature Test", "Test", "0x0f5132", "0x8ac926"), ("Music Test", "Test", "0x3c1361", "0xd1495b")]
lines = ["#EXTM3U"]
for i, (name, group, a, b) in enumerate(CHANNELS):
    os.makedirs(f"/tmp/www/{i}", exist_ok=True)
    run("ffmpeg", "-y", "-f", "lavfi", "-i", f"gradients=s=1280x720:c0={a}:c1={b}:d=90:speed=0.02:r=25",
        "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo", "-t", "90",
        "-vf", f"drawtext=fontfile={FONT}:text='{name}':fontsize=96:fontcolor=white:x=(w-tw)/2:y=(h-th)/2",
        "-c:v", "libx264", "-profile:v", "baseline", "-pix_fmt", "yuv420p", "-g", "50", "-c:a", "aac",
        "-hls_time", "4", "-hls_playlist_type", "vod", f"/tmp/www/{i}/index.m3u8")
    lines.append(f'#EXTINF:-1 group-title="{group}",{name}\n{i}/index.m3u8')
open("/tmp/www/list.m3u", "w").write("\n".join(lines) + "\n")
server = http.server.ThreadingHTTPServer(("0.0.0.0", 8000), functools.partial(http.server.SimpleHTTPRequestHandler, directory="/tmp/www"))
threading.Thread(target=server.serve_forever, daemon=True).start()

def xml():
    for _ in range(5):
        try:
            sh("uiautomator dump /sdcard/u.xml")
            return sh("cat /sdcard/u.xml")
        except subprocess.CalledProcessError:
            time.sleep(2)
    raise SystemExit("uiautomator dump nathi thatu")

def xmlesc(s):  # uiautomator dump ni XML ma & jevа characters escape thai jay chhe
    return s.replace("&", "&amp;")

def tap(text):
    pattern = re.escape(xmlesc(text))
    for _ in range(10):
        m = re.search(r'(?:text|content-desc)="' + pattern + r'"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml(), re.I)
        if m:
            x1, y1, x2, y2 = map(int, m.groups())
            sh(f"input tap {(x1+x2)//2} {(y1+y2)//2}")
            time.sleep(1.5)
            return
        time.sleep(1)
    raise SystemExit("screen par na malyu: " + text)

def want(text):
    needle = xmlesc(text).lower()
    for _ in range(10):
        if needle in xml().lower(): return
        time.sleep(1)
    shot("fail")
    raise SystemExit("screen par na dekhayu: " + text)

def shot(name): open(f"{OUT}/screenshots/{name}.png", "wb").write(adb("exec-out", "screencap", "-p"))

adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk")
sh("settings put secure immersive_mode_confirmations confirmed")
sh("settings put global hide_error_dialogs 1")
time.sleep(30)
sh("am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS")
sh("svc wifi disable; svc data enable")
time.sleep(10)
rec = subprocess.Popen(["adb", "shell", "screenrecord --bit-rate 8000000 --time-limit 170 /sdcard/r.mp4"])
time.sleep(1)  # recorder shuru thava do, pehla frame miss na thaye
sh(f"am start -n {PKG}/.SplashActivity")
tap("Continue")  # first-launch terms/privacy consent, shown once the splash scene finishes (icon, "from JK Store - Verified", Terms/Privacy footer are all on screen here)
want("Playlist umero")
tap("+ Playlist umero")
tap("Naam"); sh("input text My%sList")
tap("Playlist URL (m3u / m3u8)"); sh("input text http://10.0.2.2:8000/list.m3u")
sh("input keyevent 111"); time.sleep(1)
shot("1")
tap("SAVE")
want("My List")
shot("2")
tap("My List")
want("4 channel")
shot("3")
tap("Demo Two")
time.sleep(8)
shot("4")
sh("input keyevent 4"); time.sleep(2)
want("Demo One")
m = re.search(r'text="Demo One"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
x1, y1, x2, y2 = map(int, m.groups())
sh(f"input swipe {(x1+x2)//2} {(y1+y2)//2} {(x1+x2)//2} {(y1+y2)//2} 900")
tap("Favorite ma umero")
want("★ Demo One")
shot("5")
time.sleep(3)  # outro badge ne baadma chhod stable shot
sh("pkill -INT screenrecord"); rec.wait(); time.sleep(3)
adb("pull", "/sdcard/r.mp4", "/tmp/r.mp4")

# Back out of the channel list to Home (the FAB content-desc only exists there).
sh("input keyevent 4"); time.sleep(2)
want("+ Playlist umero")

# Rotation: screen should survive a rotate without crashing, still on Home.
sh("settings put system accelerometer_rotation 0")
sh("settings put system user_rotation 1"); time.sleep(2)
want("+ Playlist umero")
sh("settings put system user_rotation 0"); time.sleep(2)
want("+ Playlist umero")

# Terms & Conditions / Privacy Policy: both links, reached from Settings, go back cleanly.
tap("Settings")
tap("Terms & Conditions")
want("JK Player has no channels of its own")
sh("input keyevent 4"); time.sleep(1)
want("ABOUT")
tap("Privacy Policy")
want("no sign-in, no account")
sh("input keyevent 4"); time.sleep(1)
want("ABOUT")
sh("input keyevent 4"); time.sleep(1)
want("+ Playlist umero")

# WiFi chalu karo etle block thavu joiye
sh("svc wifi enable")
time.sleep(8)
subprocess.run(["adb", "shell", "cmd wifi connect-network AndroidWifi open"])
want("fakt mobile data")
shot("wifi-block")
os.rename(f"{OUT}/screenshots/wifi-block.png", f"{OUT}/wifi-block.png")

# Real footage ONLY (splash with the new icon + "from JK Store - Verified" + Terms/Privacy footer,
# the Welcome popup, then the playlist/channel flow) - same house style as the other JK apps' trailers,
# no hand-drawn title cards. Outro badge via the shared tools/verified/verified.py + strip.mov.
run("ffmpeg", "-y", "-i", "/tmp/r.mp4", "-vf",
    "fps=30,scale=720:1280:force_original_aspect_ratio=decrease,pad=720:1280:(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p",
    "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p", "/tmp/raw-trailer.mp4")
dur = float(run("ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=nk=1:nw=1", "/tmp/raw-trailer.mp4"))
run("python3", "../tools/verified/verified.py", "/tmp/raw-trailer.mp4", f"{OUT}/trailer.mp4", str(round(dur - 3, 2)), "720", "1168")  # portrait phone trailer: patti 720 wide par scale, bottom par
server.shutdown()
print("OK")
