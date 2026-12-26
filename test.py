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
print('A outside',inst('ludo.apk')); start(9); shot('01-outside'); adb('uninstall',P)
print('low',inst('-i','com.jk.store','low.apk')); start(12); at('go',3); time.sleep(8); shot('02-a'); time.sleep(15); shot('02-b'); time.sleep(20); shot('02-c'); stop(); start(9); shot('03-again'); at('gst',6); shot('04-store'); stop()
print('update',inst('-r','-i','com.jk.store','ludo.apk')); start(12); at('go',5); shot('05-open'); stop(); print('patch',inst('-r','-i','com.jk.store','pgood.apk')); start(20); shot('06-patch'); at('pnow',9); shot('07-patch-on')
log=adb('logcat','-d').stdout.decode(errors='replace'); L=log.splitlines(); print('LINE',[l[-160:] for l in L if 'JKLudo' in l][:12]); print('CRASH',[l for l in L if ('VerifyError' in l or 'ANR in com.jk' in l or ('Process: com.jk.ludo' in l))][:5]); print('JS',sorted({l.split('CONSOLE')[1][-190:] for l in L if 'CONSOLE' in l and 'android_asset' in l})[:10])
