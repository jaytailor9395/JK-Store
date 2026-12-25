import subprocess as S, re, time, os
P='com.jk.ludo'; os.makedirs('shots',exist_ok=True)
def adb(*a): return S.run(['adb',*a],capture_output=True,timeout=120)
def sh(c): return adb('shell',c).stdout.decode(errors='replace')
W,H=map(int,re.search(r'(\d+)x(\d+)',sh('wm size')).groups())
def shot(n): open(f'shots/{n}.png','wb').write(adb('exec-out','screencap','-p').stdout)
def start(t=7): sh(f'am start -W -n {P}/.MainActivity'); time.sleep(t)
def top(): return re.findall(r'(?:topResumedActivity|mResumedActivity)[^\n]*? (\S+/\S+)',sh('dumpsys activity activities'))[:1]
def inst(*a): return adb('install',*a).stdout.decode().split()[-1:]
sh('settings put secure immersive_mode_confirmations confirmed; logcat -G 16M; logcat -c'); print('SDK',sh('getprop ro.build.version.sdk').strip())
print('store',inst('store.apk'))
adb('uninstall',P); print('C older build from store',inst('-i','com.jk.store','old.apk')); start(14); shot('6-update')
# in a game when the update turns up: the game goes on, the gate comes when it is left
sh(f'am force-stop {P}'); adb('uninstall',P); sh('svc wifi disable; svc data disable'); time.sleep(4); inst('-i','com.jk.store','old.apk'); start(6); shot('6b-offline-old-plays')
sh(f'input tap {W//2} {int(H*.688)}'); time.sleep(3); sh(f'input tap {W//2} {int(H*.957)}'); time.sleep(3); sh('svc wifi enable; svc data enable'); time.sleep(12); sh('input keyevent 3'); time.sleep(65); start(12); shot('6c-in-game'); sh('input keyevent 4'); time.sleep(2); sh(f'input tap {W//2} {int(H*.944)}'); time.sleep(4); shot('6d-left-game')
sh(f'am force-stop {P}; svc wifi disable; svc data disable'); time.sleep(3); start(); shot('7-update-offline'); sh('svc wifi enable; svc data enable'); time.sleep(6)
print('D updated by store',inst('-r','-i','com.jk.store','ludo.apk')); start(9); shot('8-after-update'); sh(f'am force-stop {P}; svc wifi disable; svc data disable'); start(); shot('9-offline-play'); sh('svc wifi enable; svc data enable')
log=adb('logcat','-d').stdout.decode(errors='replace'); print('CRASH',[l for l in log.splitlines() if 'FATAL EXCEPTION' in l or 'VerifyError' in l][:5]); print('JS',[l[-160:] for l in log.splitlines() if 'CONSOLE' in l and 'android_asset' in l][:8])
