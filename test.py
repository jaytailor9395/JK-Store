import subprocess as S, re, time, os, json
P='com.jk.ludo'; os.makedirs('shots',exist_ok=True); J=json.load(open('spots.json'))
def adb(*a):
    try: return S.run(['adb',*a],capture_output=True,timeout=150)
    except S.TimeoutExpired: print('ADB STUCK',a[:3],flush=True); return S.CompletedProcess(a,1,b'',b'')
def sh(c): return adb('shell',c).stdout.decode(errors='replace')
W,H=map(int,re.search(r'(\d+)x(\d+)',sh('wm size')).groups())
def shot(n): open(f'shots/{n}.png','wb').write(adb('exec-out','screencap','-p').stdout)
def start(t): sh(f'am start -W -n {P}/.MainActivity'); time.sleep(t)
def stop(): sh(f'am force-stop {P}'); time.sleep(1)
def inst(*a): return adb('install',*a).stdout.decode().split()[-1:]
def at(k,t=2): sh(f'input tap {int(J[k][0]*W)} {int(J[k][1]*H)}'); time.sleep(t)
def net(on): sh('svc wifi %s; svc data %s'%(('enable',)*2 if on else ('disable',)*2)); time.sleep(9 if on else 4)
def front(): return ''.join(re.findall(r'(?:topResumedActivity|ResumedActivity)[^\n]*? (\S+/\S+)',sh('dumpsys activity activities'))[:1])
def film(n,secs=6):
    p=S.Popen(['adb','shell','screenrecord','--time-limit',str(secs),'--bit-rate','12000000','/sdcard/v.mp4']); time.sleep(1.2); sh('input keyevent 3'); time.sleep(.3); sh(f'monkey -p {P} -c android.intent.category.LAUNCHER 1'); p.wait(); time.sleep(1); adb('pull','/sdcard/v.mp4',f'shots/{n}.mp4')
SDK=sh('getprop ro.build.version.sdk').strip(); time.sleep(75); sh('settings put secure immersive_mode_confirmations confirmed; logcat -G 16M; logcat -c; am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS')
print('SDK',SDK,'store',inst('store.apk'))
def hold(k,ms,n):
    p=S.Popen(['adb','shell',f'input swipe {int(J[k][0]*W)} {int(J[k][1]*H)} {int(J[k][0]*W)} {int(J[k][1]*H)} {ms}']); time.sleep(1.4); shot(n); p.wait(); time.sleep(1)
def drag(n):
    for _ in range(n): sh(f'input swipe {W//2} {int(H*.8)} {W//2} {int(H*.3)} 350'); time.sleep(.5)
print('A 1.0.5',inst('-i','com.jk.store','ludo.apk')); start(14); shot('01-first'); at('go',4); shot('02-home'); time.sleep(8); shot('03-home')
stop(); start(12); shot('04-second-start'); at('learn',3); drag(12); time.sleep(2); shot('05-list-end'); stop()
start(12); shot('06-third'); at('learn',3); drag(12); time.sleep(2); shot('07-list-end'); stop()
print('PATCH',sh(f'run-as {P} ls files')[:200])
log=adb('logcat','-d').stdout.decode(errors='replace'); L=log.splitlines(); print('LINE',[l[-160:] for l in L if 'JKLudo' in l][:12]); print('CRASH',[l for l in L if ('VerifyError' in l or 'ANR in com.jk' in l or ('Process: com.jk.ludo' in l))][:5]); print('JS',sorted({l.split('CONSOLE')[1][-190:] for l in L if 'CONSOLE' in l and 'android_asset' in l})[:10])
