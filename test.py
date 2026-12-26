import subprocess as S, re, time, os, json, random
P='com.jk.ludo'; os.makedirs('shots',exist_ok=True); J=json.load(open('spots.json'))
def adb(*a):
    try: return S.run(['adb',*a],capture_output=True,timeout=150)
    except S.TimeoutExpired: print('ADB STUCK',a[:3],flush=True); return S.CompletedProcess(a,1,b'',b'')
def sh(c): return adb('shell',c).stdout.decode(errors='replace')
W,H=map(int,re.search(r'(\d+)x(\d+)',sh('wm size')).groups())
def shot(n): open(f'shots/{n}.png','wb').write(adb('exec-out','screencap','-p').stdout)
def start(t=8): sh(f'am start -W -n {P}/.MainActivity'); time.sleep(t)
def inst(*a): return adb('install',*a).stdout.decode().split()[-1:]
def at(k,t=2.5): sh(f'input tap {int(J[k][0]*W)} {int(J[k][1]*H)}'); time.sleep(t)
def dump():
    for _ in range(4):
        sh('rm -f /sdcard/u.xml; uiautomator dump /sdcard/u.xml'); x=sh('cat /sdcard/u.xml')
        if "isn't responding" in x or "keeps stopping" in x:
            print('POPUP',re.findall(r'text="([^"]*(?:responding|stopping)[^"]*)"',x),flush=True)
            m=re.search(r'text="Wait"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',x)
            if m: a,b,c,d=map(int,m.groups()); sh(f'input tap {(a+c)//2} {(b+d)//2}')
            time.sleep(3); continue
        if '<node' in x: return x
        time.sleep(2)
    return ''
def front(): return re.findall(r'(?:topResumedActivity|mResumedActivity|ResumedActivity)[^\n]*? (\S+/\S+)',sh('dumpsys activity activities'))[:1]
def texts(): return [t for t in re.findall(r'(?:text|content-desc)="([^"]+)"',dump())]
def tap(name,scroll=9):
    for _ in range(scroll):
        dump(); time.sleep(1)
        for m in re.finditer(r'<node[^>]*?(?:text|content-desc)="'+re.escape(name)+r'[^"]*"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',dump()):
            a,b,c,d=map(int,m.groups())
            if c>a and d>b and b>H*.12 and d<=H: sh(f'input tap {(a+c)//2} {(b+d)//2}'); time.sleep(1); print('TAP',name,flush=True); return True
        sh(f'input swipe {W//2} {int(H*.75)} {W//2} {int(H*.5)} 400'); time.sleep(2)
    print('NOT FOUND',name,flush=True); return False
def net(on): sh('svc wifi %s; svc data %s'%(('enable',)*2 if on else ('disable',)*2)); time.sleep(8 if on else 4)
SDK=sh('getprop ro.build.version.sdk').strip()
time.sleep(60); dump()
sh('settings put secure immersive_mode_confirmations confirmed; logcat -G 16M; logcat -c'); print('SDK',sh('getprop ro.build.version.sdk').strip(),'WEBVIEW',re.findall(r'versionName=(\S+)',sh('dumpsys package com.google.android.webview'))[:1])
print('store',inst('store.apk'))
print('A outside',inst('ludo.apk')); start(); shot('1-outside-blocked'); print('A',texts()[:6])
adb('uninstall',P); net(False); dump(); print('B 1.0.0 from store',inst('-i','com.jk.store','old.apk')); start(); dump(); at('comp'); at('start',4)
for _ in range(3): at('dice',4)
shot('2-old-game'); sh('input keyevent 3'); time.sleep(2); net(True); sh(f'am force-stop {P}'); print('START',sh(f'am start -W -n {P}/.MainActivity').split('\n')[:4])
for i in range(8): time.sleep(2); print('front',front(),flush=True); shot(f'3-{i}')
shot('3-update-required'); print('B',texts()[:6])
print('C updated',inst('-r','-i','com.jk.store','ludo.apk')); start(10); dump(); shot('4-home-after-update'); at('cont',4); shot('5-old-game-continues'); sh('input keyevent 4'); time.sleep(2); at('leave',3)
def back(why):
    if P not in ''.join(front()): print('LEFT THE GAME',why,front(),flush=True); start(8); return True
back('after update'); time.sleep(20); back('20 s later'); shot('5b-home'); at('comp',2); tap('Custom'); sh(f'input swipe {W//2} {int(H*.7)} {W//2} {int(H*.45)} 400'); time.sleep(1); shot('6-custom')
for r in ('5 min','Start with one token out','Two dice','Capture backwards','Magic squares'): tap(r)
shot('7-rules-on')
for _ in range(6): sh(f'input swipe {W//2} {int(H*.8)} {W//2} {int(H*.25)} 200')
time.sleep(1); at('start',3); time.sleep(5); shot('8-new-game'); t0=time.time(); n=0; end=False
pts=[f'input tap {int(x*W)} {int(y*H)}' for x,y in J['path']]
while time.time()-t0<460 and not end:
    at('dice2',2.4); sh('; '.join(random.sample(pts,19))); n+=1
    if n%6==0: shot(f'9-play-{n:02d}'); end='Home' in ' '.join(texts()) and time.time()-t0>200
print('D rounds',n,'seconds',int(time.time()-t0)); time.sleep(3); shot('9z-finish'); print('D',texts()[:25])
sh(f'am force-stop {P}'); start(9); at('room2',3); x=dump(); shot('10-room'); at('name',2); sh('input text EmuJay'+SDK); sh('input keyevent 111'); time.sleep(1); at('make',2); j=S.Popen(['node','join.js','EmuJay'+SDK],stdout=S.PIPE,text=True); time.sleep(18); shot('11-room-joined'); print('E',texts()[:20]); print(j.communicate()[0])
sh(f'am force-stop {P}'); net(False); start(); shot('12-offline'); print('F offline',texts()[:6]); print('ALIVE',sh(f'pidof {P}').strip()); net(True)
log=adb('logcat','-d').stdout.decode(errors='replace'); open('shots/why.txt','w').write('\n'.join(l for l in log.splitlines() if re.search(r'ActivityTaskManager|ActivityManager: (Kill|Force|Process|Start proc|ANR)|wm_|JK|jk\.ludo|webview.*(updat|replac)|PackageManager.*(webview|replac)|WebViewUpdate|InputDispatcher.*home|interceptKey|Lmk|lowmemory',l,re.I))[-900000:])
print('CRASH',[l for l in log.splitlines() if ('FATAL EXCEPTION' in l or 'VerifyError' in l or 'ANR in com.jk' in l)][:5]); print('JS',sorted({l.split('CONSOLE')[1][-190:] for l in log.splitlines() if 'CONSOLE' in l and 'android_asset' in l})[:10])
