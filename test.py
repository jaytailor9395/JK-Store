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

def tapText(*w):
    sh('uiautomator dump /sdcard/u.xml'); x=sh('cat /sdcard/u.xml')
    for t in w:
        m=re.search(r'text="[^"]*'+t+r'[^"]*"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',x)
        if m: a=list(map(int,m.groups())); sh(f'input tap {(a[0]+a[2])//2} {(a[1]+a[3])//2}'); return t
    return ''
def press(k,ms): sh(f'input swipe {int(J[k][0]*W)} {int(J[k][1]*H)} {int(J[k][0]*W)} {int(J[k][1]*H)} {ms}')
J.update({'n_name':[.6,.275],'n_code':[.5,.538],'n_join':[.5,.62]} if int(SDK)<34 else {'n_name':[.6,.315],'n_code':[.5,.579],'n_join':[.5,.662]})
print('OLD',inst('-i','com.jk.store','old.apk')); start(12); at('go',8); shot('00-patch'); at('pnow',14); at('comp',3); at('start',4)
for _ in range(3): at('dice',5)
sh('input keyevent 3'); time.sleep(3); stop()
print('NEW',inst('-r','-i','com.jk.store','ludo.apk')); start(12); shot('01-terms'); at('n_go',6); shot('02-home'); at('n_cont',5); shot('03-old-game'); at('n_big',2); shot('04-big'); stop()
start(11); at('n_me',3); shot('05-profile'); stop()
import subprocess; peer=subprocess.Popen(['node','peer.js'],stdout=open('shots/peer.txt','w'),stderr=subprocess.STDOUT)
for _ in range(40):
    if os.path.exists('code.txt'): break
    time.sleep(1)
code=open('code.txt').read().strip() if os.path.exists('code.txt') else '000000'; print('code',code)
start(11); at('n_room',3); at('n_name',2); sh('input text Phone'); time.sleep(1); sh('input keyevent 111'); time.sleep(1.5); at('n_code',2); sh('input text '+code); time.sleep(1); sh('input keyevent 111'); time.sleep(1.5); shot('06-join'); at('n_join',12); shot('07-room')
time.sleep(4); press('n_mic',2500); time.sleep(2); shot('08-ask'); print('ALLOW',tapText('While using','Allow')); time.sleep(3); shot('09-after'); press('n_mic',3000); time.sleep(3); shot('10-sent'); press('n_mic',2500); time.sleep(8); shot('11-got'); at('n_chat',3); shot('12-chat')
print('GRANT',re.findall(r'RECORD_AUDIO: granted=\w+',sh(f'dumpsys package {P}'))[:1]); peer.wait(timeout=60) if peer.poll() is None else None
print('PATCH',sh(f'run-as {P} ls files')[:200])
log=adb('logcat','-d').stdout.decode(errors='replace'); L=log.splitlines(); print('LINE',[l[-160:] for l in L if 'JKLudo' in l][:12]); print('CRASH',[l for l in L if ('VerifyError' in l or 'ANR in com.jk' in l or ('Process: com.jk.ludo' in l))][:5]); print('JS',sorted({l.split('CONSOLE')[1][-190:] for l in L if 'CONSOLE' in l and 'android_asset' in l})[:10])
