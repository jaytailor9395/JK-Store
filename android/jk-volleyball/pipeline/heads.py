from tex import *
from rig import KEEP
import sys
W=(178,128,94);M=(162,113,81);D=(140,95,66);F=(188,138,104)
HL=[('Male_Adult_10',M,.8),('Male_Adult_17',M,.9),('Male_Adult_02',W,.5),('Business_Male_01',M,.55),('Male_Adult_06',W,.35),('Business_Male_03',W,.8),('Male_Adult_01',M,.5),('Male_Adult_20',D,.45),('Business_Male_06',M,.8),('Sports_Male_04',W,.45),('Sports_Male_01',M,.4),('Male_Adult_07',D,.6),('Male_Adult_11',M,.35),('Business_Male_05',D,.7),
 ('Sports_Male_02',M,.45),('Sports_Male_03',D,.8),('Male_Adult_04',D,.7),('Male_Adult_08',M,.35),('Business_Male_02',M,.8),('Male_Adult_09',W,.7),('Male_Adult_14',M,.6),('Male_Adult_13',M,.6)]
G=json.load(open('/home/claude/g/heads.json')) if os.path.exists('/home/claude/g/heads.json') else {}
if __name__=='__main__':
    J={'bones':KEEP,'meshes':{},'heads':[]};f=open('/home/claude/g/work/mesh.bin','wb')
    def put(name,d,ks):
        r=[]
        for k in ks:
            if k+'_p' not in d:continue
            p=d[k+'_p'].astype('<f4');n=d[k+'_n'];n=(n/np.linalg.norm(n,axis=1,keepdims=True)).astype('<f4');uv=d[k+'_uv'].astype('<f4');uv2=np.c_[p[:,0],p[:,1]].astype('<f4');bi=d[k+'_bi'].astype('<i4');bw=d[k+'_bw'].astype('<f4');t=d[k+'_t'][:,[0,2,1]].astype('<i4').reshape(-1)
            o=f.tell()
            for a in(p,n,uv,uv2,bi,bw,t):f.write(a.tobytes())
            r.append(dict(kind=k,o=o,nv=len(p),ni=len(t)))
        J['meshes'][name]=dict(s=r,rest=d['bones'].round(5).tolist())
    ns=dict(np.load(A+'Sports_Male_04.npz'));ns['bones']=np.load(A+'Sports_Male_02.npz')['bones']
    p=ns['head_p']+np.array([0,.0165,0]);t=ns['head_t'];ok=(p[t][:,:,1].max(1)<1.565);nn=ns['head_n']/np.linalg.norm(ns['head_n'],axis=1,keepdims=True)
    fz=np.clip((1.50-p[:,1])/.05,0,1)[:,None];hz=np.linalg.norm(p[:,[0,2]]-np.array([0,.02]),axis=1)
    ns2=dict(bones=ns['bones'],neck_p=p-nn*(.007+.004*fz),neck_n=nn,neck_uv=ns['head_uv'],neck_bi=ns['head_bi'],neck_bw=ns['head_bw'],neck_t=t[ok])
    put('neck',ns2,['neck'])
    put('b0',np.load(A+'Sports_Male_02.npz'),['body']);put('b1',np.load(A+'Sports_Male_04.npz'),['body'])
    ims=[]
    for i,(n,t,h) in enumerate(HL):
        ims.append(head(n,f'h{i}',t,h)[::4,::4]);d=dict(np.load(A+n+'.npz'));d['bones']=np.load(A+'Sports_Male_02.npz')['bones'];
        for k in('head_p','opac_p'):
            if k in d:d[k]=d[k]+np.array([0,.0165,0])*(n[:6]!='Sports' or n.endswith('01') or n.endswith('04'))
        put(f'h{i}',d,['head','opac']);J['heads'].append(dict(src=n,tone=t))
    f.close();json.dump(J,open('/home/claude/g/work/mesh.json','w'))
    while len(ims)%8:ims.append(ims[0]*0)
    Image.fromarray((np.concatenate([np.concatenate(ims[i:i+8],1) for i in range(0,len(ims),8)])*255).astype(np.uint8)).save('/home/claude/g/a.jpg')
