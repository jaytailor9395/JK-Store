#!/usr/bin/env python3
"""Adds the phone parts (widget, reminders, share, invite link) to the APK that Godot exported. usage: post.py in.apk out.apk"""
import sys,os,re,subprocess,zipfile,shutil,struct
H=os.path.dirname(os.path.abspath(__file__)); src,dst=sys.argv[1:3]; X=H+'/t/x'; env=dict(os.environ); env.pop('JAVA_TOOL_OPTIONS',None)
def run(*a): r=subprocess.run(a,capture_output=True,text=True,env=env); (print(r.stdout[-1500:],r.stderr[-1500:]),sys.exit(1)) if r.returncode else None
shutil.rmtree(H+'/t',ignore_errors=True); run('java','-jar',H+'/dl/apktool.jar','d','-f','-s','--no-assets','-o',X,src)
m=open(X+'/AndroidManifest.xml').read(); pk=re.search(r'android:authorities="([^"]+)\.fileprovider"',m).group(1)
m=m.replace('android:allowBackup="false"','android:allowBackup="true"').replace('android:hasFragileUserData="false"','android:hasFragileUserData="true"')
A='<category android:name="android.intent.category.LAUNCHER"/>\n            </intent-filter>'; assert m.count(A)==1
m=m.replace(A,A+'''
            <intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="jkvb" android:host="room"/>
                <data android:scheme="jkvb" android:host="clan"/>
                <data android:scheme="jkvb" android:host="friend"/>
            </intent-filter>''')
K='mcc|mnc|locale|touchscreen|colorMode|layoutDirection|fontScale|fontWeightAdjustment'.split('|') # Godot closes when Android restarts its screen, so the game takes every one of these changes itself
def cc(q): v=q.group(1).split('|'); return 'android:configChanges="%s"'%'|'.join(v+[k for k in K if k not in v])
assert 'android:configChanges="' in m; m=re.sub(r'android:configChanges="([^"]*)"',cc,m)
m=m.replace('</application>','''    <provider android:name="com.jk.volleyball.Files" android:authorities="%s.files" android:exported="false" android:grantUriPermissions="true"/>
        <provider android:name="com.jk.volleyball.Card" android:authorities="%s.jk" android:exported="true"/>
        <service android:name="com.jk.volleyball.Mail" android:permission="android.permission.BIND_JOB_SERVICE" android:exported="true"/>
        <receiver android:name="com.jk.volleyball.Remind" android:exported="false">
            <intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/></intent-filter>
        </receiver>
        <receiver android:name="com.jk.volleyball.Score" android:exported="true" android:label="JK Volleyball">
            <intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE"/></intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/jk_widget_info"/>
        </receiver>
    </application>'''%(pk,pk))
if '<queries' not in m: m=m.replace('</manifest>','    <queries>\n    </queries>\n</manifest>') # the other JK games and JK Store: to see whether they are installed
assert '</queries>' in m; m=m.replace('</queries>',''.join('    <package android:name="%s"/>\n    '%q for q in ['com.jk.store','com.jk.cricket','com.jk.ludo','com.jk.cargame'])+'</queries>',1)
for p in ['INTERNET','ACCESS_NETWORK_STATE','ACCESS_WIFI_STATE','CHANGE_WIFI_MULTICAST_STATE','RECORD_AUDIO','MODIFY_AUDIO_SETTINGS','POST_NOTIFICATIONS','RECEIVE_BOOT_COMPLETED']:
    if 'permission.%s"'%p not in m: m=m.replace('</manifest>','    <uses-permission android:name="android.permission.%s"/>\n</manifest>'%p)
m=m.replace('</manifest>','    <uses-feature android:name="android.hardware.microphone" android:required="false"/>\n</manifest>'); open(X+'/AndroidManifest.xml','w').write(m)
def w(p,s): os.makedirs(os.path.dirname(X+'/res/'+p),exist_ok=True); open(X+'/res/'+p,'w').write('<?xml version="1.0" encoding="utf-8"?>\n'+s)
N='xmlns:android="http://schemas.android.com/apk/res/android"'
w('xml/jk_widget_info.xml','<appwidget-provider %s android:minWidth="250dp" android:minHeight="70dp" android:updatePeriodMillis="86400000" android:initialLayout="@layout/jk_widget" android:resizeMode="horizontal" android:widgetCategory="home_screen"/>'%N)
w('drawable/jk_bg.xml','<shape %s android:shape="rectangle"><solid android:color="#F00B2F36"/><corners android:radius="20dp"/><stroke android:width="2dp" android:color="#F5A524"/></shape>'%N)
w('drawable/jk_ball.xml','<vector %s android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:fillType="evenOdd" android:pathData="M12,2A10,10 0,1 0,12 22A10,10 0,1 0,12 2ZM12.9,4.1C15.8,4.4 18.3,6.2 19.4,8.8C17,8.1 14.6,8.3 12.6,9.4C12.9,7.7 13,5.9 12.9,4.1ZM10.9,4.1C11,8.2 10,11.9 7.6,14.6C6.200,12.500 5.500,10 5.600,7.200C6.900,5.500 8.800,4.300 10.900,4.100ZM4.400,9.800C4.900,13.900 7.200,17.500 10.700,19.700C7,19.200 4.100,16 4.100,12C4.100,11.200 4.200,10.500 4.400,9.800ZM9.100,15.900C11.800,13.300 14.500,10.500 19.800,10.900C20,12.900 19.500,14.800 18.400,16.300C15.400,17.500 12,17.500 9.100,15.900ZM11.500,18.700C13.200,18.900 14.900,18.800 16.500,18.400C15.200,19.400 13.700,19.900 12,19.900Z"/></vector>'%N)
T='<TextView android:id="@+id/jk_%s" android:layout_width="%s" android:layout_height="wrap_content" android:text="%s" android:textColor="%s" android:textSize="%s" %s android:singleLine="true" android:ellipsize="end"/>'
w('layout/jk_widget.xml','<LinearLayout %s android:id="@+id/jk_root" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:gravity="center_vertical" android:padding="12dp" android:background="@drawable/jk_bg"><LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:gravity="center_vertical">'%N+T%('a','0dp','JK Volleyball','#FFF7F3EA','16sp','android:layout_weight="1" android:textStyle="bold"')+T%('s','wrap_content','-','#FFF5A524','24sp','android:paddingLeft="8dp" android:paddingRight="8dp" android:textStyle="bold"')+T%('b','0dp','','#FFF7F3EA','16sp','android:layout_weight="1" android:gravity="end" android:textStyle="bold"')+'</LinearLayout>'+T%('l','match_parent','','#CCF7F3EA','13sp','')+T%('h','match_parent','','#FFF5A524','13sp','')+'</LinearLayout>')
f=X+'/res/values-anydpi-v26/mipmaps.xml'
if os.path.exists(f): q=open(f).read().replace('>false<','>@mipmap/icon_monochrome<'); open(f,'w').write(q)
run('java','-jar',H+'/dl/apktool.jar','b','-o',H+'/t/r.apk',X)
R=zipfile.ZipFile(H+'/t/r.apk'); S=zipfile.ZipFile(src); new={n for n in R.namelist() if n=='AndroidManifest.xml' or n=='resources.arsc' or n.startswith('res/')}
dex=[n for n in S.namelist() if re.fullmatch(r'classes\d*\.dex',n)]; nx='classes%d.dex'%(len(dex)+1)
out=open(dst,'wb'); Z=zipfile.ZipFile(out,'w')
def put(name,data,stored):
    i=zipfile.ZipInfo(name,(1981,1,1,1,1,2)); i.compress_type=zipfile.ZIP_STORED if stored else zipfile.ZIP_DEFLATED; i.external_attr=0o644<<16
    if stored:
        al=16384 if name.endswith('.so') else 4; off=out.tell()+30+len(name.encode())+6; pad=(-off)%al; i.extra=struct.pack('<HHH',0xD935,2+pad,al)+b'\0'*pad
    Z.writestr(i,data,compresslevel=6)
for n in S.infolist():
    if n.filename in new or n.filename.startswith('res/') or n.filename in('AndroidManifest.xml','resources.arsc') or re.match(r'META-INF/.*\.(SF|RSA|MF|EC|DSA)$',n.filename): continue
    put(n.filename,S.read(n),n.compress_type==0)
for n in sorted(new): put(n,R.read(n),R.getinfo(n).compress_type==0 or n=='resources.arsc')
put(nx,open(H+'/jk.dex','rb').read(),False); Z.close(); out.close(); print('ok',pk,nx,os.path.getsize(dst))
