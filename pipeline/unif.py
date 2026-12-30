# default-block uniforms per dumped fragment shader, counted as the size they take in vec4 slots
import glob,re,sys
SZ={'mat4':4,'mat3':3,'mat2':2}
rows=[]
for f in glob.glob('/tmp/shd/FS_*'):
    s=open(f).read()
    # preprocess with cpp
    import subprocess
    body=re.sub(r'^#version.*$','',s,flags=re.M); body=re.sub(r'^#extension.*$','',body,flags=re.M)
    p=subprocess.run(['cpp','-P','-undef','-w','-DGL_ES=0','-'],input=body,capture_output=True,text=True).stdout
    tot=0;big=[]
    for m in re.finditer(r'(?<![\w)])uniform\s+((?:highp|mediump|lowp)\s+)?(\w+)(?:\[(\w+)\])?\s+(\w+)\s*(?:\[\s*(\w+)\s*\])?\s*;',p):
        t,arr=m.group(2),m.group(3) or m.group(5)
        n=int(re.sub(r'\D','',arr)) if arr else 1
        if m.group(4) and len(re.findall(r'\b'+m.group(4)+r'\b',p))<2: continue
        v=SZ.get(t,1)*n; tot+=v; big.append((v,t,m.group(4),arr))
    big.sort(reverse=True); mats=re.findall(r'\bm_(\w+)',p)
    rows.append((tot,f[-10:],len(p),sorted(set(mats))[:6],big[:6]))
for r in sorted(rows,reverse=True)[:14]: print(r)
