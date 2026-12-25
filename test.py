import subprocess as S, json, re, time, os
P='com.jk.ludo'; spots=json.load(open('spots.json')); os.makedirs('shots',exist_ok=True)
def adb(*a): return S.run(['adb',*a],capture_output=True,timeout=120)
def sh(c): return adb('shell',c).stdout.decode(errors='replace')
W,H=map(int,re.search(r'(\d+)x(\d+)',sh('wm size')).groups())
def tap(k): x,y=spots[k]; sh(f'input tap {int(x*W)} {int(y*H)}')
def shot(n): open(f'shots/{n}.png','wb').write(adb('exec-out','screencap','-p').stdout)
def ui():
    for _ in range(4):
        sh('uiautomator dump /sdcard/u.xml'); x=sh('cat /sdcard/u.xml')
        if '<node' in x: return x
        time.sleep(1)
    return ''
def start(): print(sh(f'am start -W -n {P}/.MainActivity | grep -E "Status|TotalTime"').split())
print('SIZE',W,H,'SDK',sh('getprop ro.build.version.sdk').strip()); sh('settings put secure immersive_mode_confirmations confirmed'); sh('logcat -G 16M; logcat -c')
print('WEBVIEW',re.findall(r'versionName=\S+',sh('dumpsys package com.google.android.webview'))[:1])
print('OUTSIDE INSTALL',adb('install','ludo.apk').stdout.decode().strip()); start(); time.sleep(6); shot('1-outside'); print('OUTSIDE MESSAGE',re.findall(r'text="([^"]*JK Store[^"]*)"',ui()))
adb('uninstall',P)
print('STORE',adb('install','store.apk').stdout.decode().strip()); print('FROM STORE',adb('install','-i','com.jk.store','ludo.apk').stdout.decode().strip()); print(sh(f'dumpsys package {P} | grep -i installerPackage').strip())
start(); time.sleep(6); shot('2-home'); x=ui(); print('DIALOG AFTER STORE INSTALL','Please install' in x)
print('SOUND PLAYING',bool(re.search(r'state:started',sh(f"dumpsys audio | grep -A0 -E 'usage=USAGE_(MEDIA|GAME)' | grep started")) ))
tap('comp'); time.sleep(2); shot('3-setup'); tap('start'); time.sleep(3); shot('4-game')
for i in range(8): tap('dice'); time.sleep(6)
shot('5-playing'); sh('input keyevent 3'); time.sleep(2); sh(f'am force-stop {P}'); print('SAVED FILE',sh(f'dumpsys package {P} | grep -c userId').strip())
start(); time.sleep(5); shot('6-reopened'); tap('cont'); time.sleep(3); shot('7-continued')
sh('input keyevent 4'); time.sleep(2); shot('8-back-key'); tap('leave'); time.sleep(3)
tap('room2'); time.sleep(2); tap('name'); time.sleep(1); sh('input text EmuJay'); sh('input keyevent 111'); time.sleep(1.5); shot('9-room'); tap('make'); time.sleep(9); shot('10-lobby')
print(S.run(['node','join.js'],capture_output=True,text=True).stdout); shot('11-joined')
log=adb('logcat','-d').stdout.decode(errors='replace'); print('CRASH',[l for l in log.splitlines() if 'FATAL EXCEPTION' in l or 'VerifyError' in l][:5]); print('JS',[l[-200:] for l in log.splitlines() if 'CONSOLE' in l][:10]); print('ALIVE',sh(f'pidof {P}').strip())
