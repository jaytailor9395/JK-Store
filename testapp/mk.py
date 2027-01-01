#!/usr/bin/env python3
"""mk.py game out T1 : a copy of the game with the test part (test/) laid over it. The real game is never touched.
The copy is its own app (com.jk.volleyball.test, code 9080), so the live patches of the real game stay away from it."""
import sys,os,re,shutil
H=os.path.dirname(os.path.abspath(__file__)); src,dst,b=sys.argv[1:4]; os.makedirs(dst,exist_ok=True)
for x in os.listdir(dst):
    if x!='.godot': p=os.path.join(dst,x); shutil.rmtree(p) if os.path.isdir(p) else os.remove(p)
for x in os.listdir(src):
    if x in('.godot','android','override.cfg'): continue
    p=os.path.join(src,x); q=os.path.join(dst,x); shutil.copytree(p,q) if os.path.isdir(p) else shutil.copy2(p,q)
if not os.path.exists(dst+'/.godot') and os.path.exists(src+'/.godot'): shutil.copytree(src+'/.godot',dst+'/.godot')
shutil.copytree(H+'/test',dst+'/test')
def ed(f,L):
    s=open(f).read()
    for a,c in L: assert a in s,(f,a); s=s.replace(a,c)
    open(f,'w').write(s)
ed(dst+'/project.godot',[('config/name="JK Volleyball"','config/name="JK Volleyball Test"'),('code=80\n','code=9080\nbuild="%s"\n'%b),('[audio]','[autoload]\nTester="*res://test/tester.gd"\n\n[audio]')])
f=dst+'/export_presets.cfg'; ed(f,[('package/name="JK Volleyball"','package/name="JK Volleyball Test"'),('version/code=80\n','version/code=9080\n')]); s=open(f).read(); open(f,'w').write(re.sub(r'version/name="[^"]*"','version/name="0.8.0-%s"'%b,s))
ed(dst+'/src/main.gd',[('if OS.has_feature("emu") and not by_link:','if false:')]) # on the emulator the test part walks, not the tour
print('ok',dst,b)
