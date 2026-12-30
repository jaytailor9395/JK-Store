// ---------- players
const SK=['#c08a60','#a8734c','#d0996c','#95643f','#d8a87c'];
function person(o){const R=new T.Group(),mat=PH({shininess:10}),J=o.j,S=o.s,sk=o.sk,grp=(p,x,y,z)=>{const g=new T.Group();g.position.set(x,y,z);p.add(g);return g},put=(p,f)=>{const b=new Batch();f(b);p.add(b.mesh(mat))};
 const hip=grp(R,0,.93,0);put(hip,b=>b.add(SPH,S,0,-.02,0,.185,.15,.14));
 const tor=grp(hip,0,.05,0);put(tor,b=>{b.add(limb(.17,.155,.34,16),J,0,.42,0,1.2,1,.8);b.add(SPH,J,0,.44,0,.225,.1,.12);b.add(CYL,sk,0,.55,0,.055,.12,.055);b.add(TOR,o.t,0,.52,0,.075,.075,.1,PI/2)});
 const nt=(n,nm)=>cv(256,256,g=>{g.fillStyle=o.t;g.strokeStyle='rgba(0,0,0,.45)';g.lineWidth=6;g.textAlign='center';if(nm){g.font=`800 46px ${FN}`;g.fillText(nm,128,62)}g.font=`800 ${nm?150:130}px ${FN}`;g.strokeText(n,128,nm?200:170);g.fillText(n,128,nm?200:170)});
 for(const f of[0,1]){const m=new T.Mesh(new T.CylinderGeometry(.176,.166,.3,12,1,true,f?PI-.85:-.85,1.7),new T.MeshStandardMaterial({map:nt(o.n,f?o.nm:''),transparent:true,roughness:.7,metalness:.03,polygonOffset:true,polygonOffsetFactor:-2}));m.scale.set(1.2,1,.83);m.position.y=.28;tor.add(m)}
 const hd=grp(tor,0,.62,0);put(hd,b=>{b.add(SPH,sk,0,.13,0,.125,.155,.135);b.add(SPH,'#17120f',0,.175,-.022,.134,.14,.138);b.add(SPH,'#17120f',0,.262,.05,.1,.05,.085);if(o.cap)b.add(SPH,o.cap,0,.2,0,.142,.13,.15).box(o.cap,0,.2,.17,.2,.02,.12);
  for(const s of[-1,1]){b.add(SPL,'#ffffff',s*.047,.15,.117,.025,.02,.014);b.add(SPL,'#130d0a',s*.047,.15,.129,.012,.014,.008);b.box('#17120f',s*.048,.188,.124,.05,.012,.02,0,0,s*-.1);b.add(SPL,sk,s*.125,.13,0,.02,.036,.025)}
  b.add(SPL,sk,0,.112,.137,.02,.028,.022);b.box('#7a3a2c',0,.055,.119,.05,.01,.012);if(o.m)b.box(o.mc||'#17120f',0,.078,.128,.085,.02,.02);if(o.b)b.add(SPH,'#1a1411',0,.05,.03,.105,.07,.1)});
 const arm=s=>{const a=grp(tor,s*.235,.44,0);put(a,b=>{b.add(limb(.075,.06,.13),J);b.add(limb(.05,.042,.28),sk)});const e=grp(a,0,-.29,0);put(e,b=>{b.add(limb(.043,.032,.24),sk);b.add(SPL,sk,0,-.31,.005,.036,.062,.026);b.add(CYL,o.t,0,-.2,0,.041,.035,.041)});return[a,e]};
 const leg=s=>{const a=grp(hip,s*.1,-.04,0);put(a,b=>{b.add(limb(.1,.105,.22),S);b.add(limb(.075,.058,.42),sk)});const k=grp(a,0,-.42,0);put(k,b=>{b.add(limb(.058,.042,.38),sk);b.add(limb(.05,.047,.12),'#f4f1ea',0,-.24,0);b.add(SPH,o.sh||'#e9e9ee',0,-.415,.055,.055,.05,.135);b.box('#d64a2a',0,-.45,.05,.1,.025,.25)});return[a,k]};
 const aL=arm(1),aR=arm(-1),lL=leg(1),lR=leg(-1);R.scale.setScalar(o.h||1);
 R.pose=(p,pitch=0)=>{hip.rotation.x=pitch;tor.rotation.x=p[0];aL[0].rotation.set(p[1],0,p[3]);aR[0].rotation.set(p[2],0,-p[4]);aL[1].rotation.x=p[5];aR[1].rotation.x=p[6];lL[0].rotation.x=p[7];lR[0].rotation.x=p[8];lL[1].rotation.x=p[9];lR[1].rotation.x=p[10];hd.rotation.x=-p[0]*.7+(p[11]||0);hd.rotation.y=p[12]||0;
  const L=(h,k)=>.42*Math.cos(h)+.42*Math.cos(h+k)+.5*.18;hip.position.y=mix(Math.max(L(p[7],p[9]),L(p[8],p[10]))+.04,.22,ss(0,1.2,pitch))};return R}
//        lean  sL   sR   zL  zR  eL   eR   hL   hR   kL  kR headx heady
const P={stand:[.02,.05,.05,.13,.13,-.2,-.2,0,0,.03,.03,0,0],ready:[.42,-.7,-.7,.2,.2,-.9,-.9,-.62,-.62,1.05,1.05,-.1,0],bump:[.5,-1.15,-1.15,-.3,-.3,-.05,-.05,-.75,-.6,1.25,1.1,-.2,0],set:[-.08,-2.6,-2.6,.28,.28,-.75,-.75,-.15,-.05,.3,.2,-.45,0],wind:[-.38,-2.5,-2.7,.25,.35,-.2,-1.75,.35,.45,1.1,1.3,-.2,0],hit:[.42,-.4,-1.75,.3,.05,-.7,0,-.45,-.3,.5,.6,.1,0],block:[.03,-2.95,-2.95,.12,.12,0,0,0,.05,.15,.2,-.1,0],cheer:[-.12,-2.85,-2.85,.4,.4,-.25,-.25,-.1,-.1,.2,.2,-.2,0],sad:[.3,-.1,-.1,.1,.1,-.15,-.15,0,0,.05,.05,.5,0],fold:[.0,-.75,-.75,-.25,-.25,-1.75,-1.75,0,0,.03,.03,0,0],dive:[-.25,-2.9,-2.9,.05,.05,-.05,-.05,.25,.1,.2,.5,-.7,0],fist:[-.05,.1,-2.6,.15,.25,-.4,-.7,0,0,.05,.05,-.15,0]};
const lp=(a,b,k)=>a.map((v,i)=>mix(v,b[i],k));
const NAMES=[['Dhruv','45'],['Parth','18'],['Mohit','01'],['Asli','07'],['Meet','03'],['Harshil','05'],['Sunny','05'],['Neel','11'],['Ankit','15'],['Hiren','13'],['Krish','15'],['JAY','26'],['Montu','2'],['Pratik','22']];
const mkP=(i,j,s,t)=>{const p=person({j,s,t,n:NAMES[i][1],nm:NAMES[i][0],sk:SK[(i*3+1)%5],m:i%3==0,b:i%4==2,h:.97+((i*37)%10)/110});p.name=NAMES[i][0];p.num=NAMES[i][1];CT.add(p);return p};
const OR='#ee6a16',TE='#0f9c93',BL='#2456b8';
const ALL=NAMES.map((n,i)=>mkP(i,i<6||i==12?OR:TE,'#22242c','#fff6df'));
const TA=ALL.slice(0,6),TB=ALL.slice(6,12);
const TS=[...Array(6)].map((_,i)=>{const p=person({j:BL,s:'#f2f2f2',t:'#ffffff',n:String(i+1),nm:'',sk:SK[(i*2)%5],m:i%2==1,b:i==2,h:.98+i*.008});CT.add(p);return p});
const UMP=person({j:'#fdfdf8',s:'#3b3f4a',t:'#3b3f4a',n:'',nm:'',sk:SK[0],m:1,mc:'#e8e8e8',cap:'#c8321a'});UMP.position.set(0,1.55,5.95);UMP.rotation.y=PI;CT.add(UMP);
// formation: Dhruv Parth Mohit Asli Meet Harshil / Sunny Neel Ankit Hiren Krish Malay
const FA=[[-2.2,3],[-6.4,0],[-1.7,.2],[-2.2,-3],[-6.2,-3],[-6.6,3]],FB=[[2.2,-3],[6.4,0],[1.7,-.2],[2.2,3],[6.2,3],[6.6,-3]];
// contacts: [t, team(0 A,1 B), player idx, type, u, y, w]
const RA=[[.8,1,5,'serve',9.3,2.45,-3],[2.1,0,1,'bump',-6,.85,.6],[3.25,0,2,'set',-1.3,2.15,-.2],[4.45,0,0,'smash',-.75,3.0,2.7],[4.8,-1,0,'floor',5.6,.12,-1.6]];
const RB=[[3,0,5,'serve',-9.3,2.45,3],[4.25,1,1,'bump',6,.85,-.4],[5.25,1,2,'set',1.4,2.15,.1],[6.35,1,3,'smash',.7,3.0,2.5],[6.42,0,0,'block',-.05,2.8,2.45],[7.3,1,4,'dive',3.3,.3,3.2],[8.5,1,2,'set',1.6,2.15,.2],[9.65,1,0,'smash',.75,3.0,-2.8],[10.08,0,1,'dive',-6.2,.32,-1.2],[11.35,0,2,'set',-1.4,2.15,-.4],[12.5,0,3,'smash',-.75,3.0,-2.9],[12.86,-1,0,'floor',5.8,.12,1.9]];
RB.extra=[[6.42,0,2,'block',-.45,0,1.75]];RA.extra=[[4.5,1,3,'block',.45,0,2.6]];
const RC=[[.4,1,5,'serve',9.3,2.45,-3],[1.7,0,1,'bump',-6,.85,.6],[2.8,0,2,'set',-1.3,2.15,-.2],[3.9,0,3,'set',-2,2.15,-2.6],[5.2,1,1,'bump',6,.85,.4],[6.3,1,2,'set',1.4,2.15,.2],[7.5,1,3,'set',2,2.15,2.7],[8.8,0,4,'bump',-6,.85,-2.4],[9.9,0,2,'set',-1.3,2.15,0],[11.2,0,0,'set',-2,2.15,2.8]];
const H=r=>r[r.length-1];
function ballAt(r,t){let a=r[0];if(t<a[0]){const k=a[0]-t;if(k<.75){const T0=.75-k;return[a[4],1.15+(a[5]-1.15+4.9*.5625)/.75*T0-4.9*T0*T0,a[6]]}return[a[4]*.985,1.12,a[6]]}
 for(let i=0;i<r.length-1;i++){const b=r[i+1];a=r[i];if(t<=b[0]){const D=b[0]-a[0],s=t-a[0],vy=(b[5]-a[5]+4.9*D*D)/D;return[mix(a[4],b[4],s/D),a[5]+vy*s-4.9*s*s,mix(a[6],b[6],s/D)]}}
 const e=H(r),p=r[r.length-2],s=t-e[0],vx=(e[4]-p[4])/(e[0]-p[0])*.42,vz=(e[6]-p[6])/(e[0]-p[0])*.42;let y=0,q=s,v=5.2;while(q>2*v/9.8&&v>.6){q-=2*v/9.8;v*=.55}y=v>.6?v*q-4.9*q*q:0;const m=1.6*(1-Math.exp(-s/1.6));return[e[4]+vx*m,.12+Math.max(0,y),e[6]+vz*m]}
function animTeam(P6,F,side,r,t,win){const dir=side?-PI/2:PI/2,end=H(r)[3]=='floor'?H(r)[0]:99,ev=[...r,...(r.extra||[])].filter(e=>e[1]===side);
 P6.forEach((p,i)=>{const mine=ev.filter(e=>e[2]===i),ks=[[-9,...F[i]]];
  for(const e of mine){const bk=side?1:-1;let u=e[4],w=e[6];if(e[3]=='bump')u+=bk*.42;if(e[3]=='set')u+=bk*.12;if(e[3]=='smash'){u+=bk*.24;w+=0;ks.push([e[0]-1.0,u+bk*2.6,w*1.05])}if(e[3]=='dive')u+=bk*1.15;if(e[3]=='serve'){ks[0]=[-9,u+bk*.35,w];u+=bk*.25}if(e[3]=='block')u=bk*.42;
   const last=ks[ks.length-1];ks.push([Math.max(last[0]+.02,e[0]-(e[3]=='smash'?.04:.22)),u,w]);ks.push([e[0]+(e[3]=='dive'?.75:.35),u+(e[3]=='smash'?-bk*.12:0),w]);ks.push([e[0]+1.35,...F[i]])}
  for(let k=1;k<ks.length;k++)if(ks[k][0]<ks[k-1][0])ks.splice(k-1,1),k=0;
  const pos=q=>{if(q<=ks[0][0])return[ks[0][1],ks[0][2]];for(let k=1;k<ks.length;k++)if(q<=ks[k][0]){const s=k==1&&ks[0][0]<-5?ss(ks[k][0]-1.1,ks[k][0],q):ss(ks[k-1][0],ks[k][0],q);return[mix(ks[k-1][1],ks[k][1],s),mix(ks[k-1][2],ks[k][2],s)]}const l=ks[ks.length-1];return[l[1],l[2]]};
  let[a,b]=pos(t);const[a2,b2]=pos(t+.05),sp=Math.hypot(a2-a,b2-b)/.05;let po=P.ready.slice(),y=0,pit=0,yaw=dir;const br=Math.sin(t*3+i*1.7)*.04;po[0]+=br;po[7]+=br;po[8]+=br;
  const run=cl(sp/2.6);if(run>.02){const f=t*11+i,s=Math.sin(f),c=Math.sin(f+PI);po=lp(po,[.28,s*.9,c*.9,.15,.15,-1.3,-1.3,-c*.85-.15,-s*.85-.15,.5+.55*Math.max(0,Math.cos(f+PI)),.5+.55*Math.max(0,Math.cos(f)),0,0],run);const ma=Math.atan2(a2-a,b2-b);let d=ma-dir;d=Math.atan2(Math.sin(d),Math.cos(d));yaw=dir+cl(d,-1.1,1.1)*run*.75}
  for(const e of mine){const d=t-e[0],k=e[3];const env=(p1,p2,p3,p4)=>ss(p1,p2,d)*(1-ss(p3,p4,d));
   if(k=='bump'){po=lp(po,P.bump,env(-.45,-.15,.12,.45));if(d>-.1&&d<.25){po[1]-=.35*ss(-.1,.08,d);po[2]-=.35*ss(-.1,.08,d)}yaw=mix(yaw,dir,env(-.4,-.1,.2,.5))}
   if(k=='set'){po=lp(po,P.set,env(-.4,-.12,.15,.5));if(d>-.12&&d<.3){po[5]=mix(po[5],-.05,ss(-.12,.06,d));po[6]=po[5]}yaw=mix(yaw,dir-(side?-1:1)*(e[6]>=0?.9:.9)*.6,env(-.4,-.1,.2,.5))}
   if(k=='smash'||k=='serve'){const jh=k=='smash'?.86:.0;po=lp(po,P.wind,env(-.55,-.28,-.07,.02));po=lp(po,P.hit,env(-.07,.05,.3,.6));{const r=ss(-.12,-.015,d)*(1-ss(.3,.5,d));po[2]=mix(po[2],mix(-3.0,-.9,ss(.005,.17,d)),r);po[6]=mix(po[6],0,r);po[4]=mix(po[4],.03,r);po[0]=mix(po[0],mix(-.02,.4,ss(0,.17,d)),r)}if(jh)y=Math.max(y,(jh+.1)*(1-(d/.42)**2));yaw=mix(yaw,dir,env(-.5,-.3,.3,.6))}
   if(k=='block'){po=lp(po,P.block,env(-.4,-.12,.2,.5));y=Math.max(y,.66*(1-(d/.38)**2));yaw=dir}
   if(k=='dive'){const m=env(-.3,-.02,.45,.95);po=lp(po,P.dive,m);pit=1.42*m;yaw=mix(yaw,dir,env(-.3,-.05,.5,.9))}}
  if(t>end+.15){const m=ss(end+.15,end+.6,t);if(win===side){po=lp(po,P.cheer,m);po[1]+=Math.sin(t*9+i)*.25*m;po[2]+=Math.cos(t*8+i)*.25*m;y=Math.max(y,Math.abs(Math.sin(t*5.2+i*.9))*.36*m);const q=ss(end+.5,end+2.2,t);a=mix(a,-3+Math.cos(i*1.05)*1.15,q);b=mix(b,Math.sin(i*1.05)*1.15,q);{const cx=side?3:-3;const th=i*1.05;a=mix(a,cx+Math.cos(th)*1.15,q);yaw=mix(yaw,Math.atan2(-Math.cos(th),-Math.sin(th)),q)}}else po=lp(po,P.sad,m)}
  p.position.set(a,y,b);p.rotation.y=yaw;p.pose(po,pit)})}
// ---------- crowd
const CN=[];{const add=(u,w,o={})=>CN.push({x:CX+u,z:CZ+w,y:0,ry:Math.atan2(-u*.55,-w),s:rr(.9,1.06),team:u<0?0:1,ph:rnd()*6.28,e:rr(.6,1.1),...o});
 for(const w of[7.4,8.5,9.7,10.9,12])for(let u=-13;u<=13;u+=.78){if(Math.abs(u)<.9&&w<8)continue;add(u+rr(-.15,.15),w+rr(-.2,.2))}
 for(const w of[-7.7,-8.8,-9.9,-11])for(let u=-13;u<=13;u+=.82){if(u>-7.6&&u<-.6&&w<-8)continue;add(u+rr(-.15,.15),w+rr(-.2,.2))}
 for(const u of[-12,-13.1,-14.2,12,13.1,14.2])for(let w=-6.3;w<=6.3;w+=.85)add(u+rr(-.2,.2),w+rr(-.15,.15),{ry:u<0?PI/2:-PI/2});
 for(let i=0;i<26;i++){const c=CN[rnd()*CN.length|0];c.s=.68}
 for(const[p,ry]of GAL)CN.push({x:p.x,y:p.y+.02,z:p.z,ry,s:.97,team:p.x<CX?0:1,ph:rnd()*6.28,e:.55,w:rnd()<.5});
 for(let i=0;i<9;i++)CN.push({x:0,y:0,z:0,ry:0,s:i<5?.68:.98,team:i%2,ph:i,e:.3,walk:i})}
const SPX=new T.SphereGeometry(1,7,5),limc=(r1,r2,L,n)=>{const c=[[.0001,-L-r2],[r2*.8,-L-r2*.6],[r2,-L],[r1,0],[r1*.75,r1*.66],[.0001,r1]].map(a=>new T.Vector2(...a));return new T.LatheGeometry(c,n)};const NC=CN.length,bd=new Batch();bd.add(limc(.17,.16,.42,8),'#ffffff',0,1.38,0,1.15,1,.75);bd.add(SPX,'#33343d',0,.9,0,.2,.13,.135);for(const s of[-.09,.09]){bd.add(limc(.085,.06,.8,5),'#33343d',s,.86,0);bd.add(SPX,'#2a2422',s,.05,.04,.06,.05,.12)}
const hb=new Batch();hb.add(SPX,'#ffffff',0,.13,0,.115,.145,.125);hb.add(SPX,'#1a1512',0,.18,-.02,.125,.125,.128);for(const s of[-.04,.04])hb.add(BOX,'#1a1512',s,.14,.115,.02,.022,.012);
const ab=new Batch();ab.add(limc(.052,.034,.52,5),'#ffffff');const ab2=new Batch();ab2.add(limc(.068,.058,.16,5),'#ffffff');
const im=(b)=>{const m=new T.InstancedMesh(b.geo(),new T.MeshStandardMaterial({vertexColors:true,roughness:.88,metalness:.02}),b.n2||NC);m.castShadow=true;m.receiveShadow=true;m.frustumCulled=false;scene.add(m);return m};ab.n2=ab2.n2=NC*2;
const mB=im(bd),mH=im(hb),mA=im(ab),mS=im(ab2);mS.castShadow=false;const SHC=[['#f07a1f','#ffb03a','#e2541a','#fff0d6','#f6c667'],['#2f8f8a','#2b61bd','#7fc7d9','#eef4f6','#1c4f7a']],SAR=['#c2255c','#7b2cbf','#d9480f','#2b8a3e','#e8b500'];
CN.forEach((c,i)=>{const k=new T.Color(c.w?pick(SAR):pick(SHC[c.team])).convertSRGBToLinear(),s=new T.Color(pick(SK)).convertSRGBToLinear();mB.setColorAt(i,k);mH.setColorAt(i,s);for(const j of[0,1]){mA.setColorAt(i*2+j,s);mS.setColorAt(i*2+j,k)}});
const O=new T.Object3D(),O2=new T.Object3D(),QM=new T.Matrix4();
function crowd(t,ex,lead){CN.forEach((c,i)=>{const e=cl(ex[c.team]*c.e,0,1.2);let x=c.x,z=c.z,y=c.y,ry=c.ry,am=0;if(c.walk!==undefined){const k=c.walk,d=22+k*17+t*(k<5?4.6:1.5);if(d<100){x=d;z=k%2?1.6:-1.5;ry=PI/2}else{x=98.4+(k%3)*1.2;z=d-100;ry=0}if(z>84)y=-9;am=1}
 const j=Math.abs(Math.sin(t*(5.5+c.e)+c.ph))*.34*Math.max(0,e-.35);O.position.set(x,y+j,z);O.rotation.set(am*.08,ry+Math.sin(t*.7+c.ph)*.12,Math.sin(t*2.2+c.ph)*.035);O.scale.setScalar(c.s);O.updateMatrix();mB.setMatrixAt(i,O.matrix);
 O2.position.set(0,1.5,0);O2.rotation.set(-.05,Math.sin(t*.9+c.ph)*.3,0);O2.scale.setScalar(1);O2.updateMatrix();QM.multiplyMatrices(O.matrix,O2.matrix);mH.setMatrixAt(i,QM);
 for(const s of[0,1]){const sg=s?-1:1,cp=Math.sin(t*(7+c.e*2)+c.ph+s*.6),up=cl(e*1.25-(c.ph%1)*.5);let rx=mix(-.5-.25*cp*e,-2.75+cp*.35,ss(.25,.85,up)),rz=sg*mix(-.0,.3,up);if(am){rx=Math.sin(t*10+c.ph+s*PI)*.9;rz=0}O2.position.set(sg*.205,1.36,0);O2.rotation.set(rx,0,rz);O2.updateMatrix();QM.multiplyMatrices(O.matrix,O2.matrix);mA.setMatrixAt(i*2+s,QM);mS.setMatrixAt(i*2+s,QM)}});
 for(const m of[mB,mH,mA,mS])m.instanceMatrix.needsUpdate=true}
// flags
const flagT=(c,d,x)=>cv(256,160,g=>{g.fillStyle=c;g.fillRect(0,0,256,160);g.fillStyle=d;g.fillRect(0,118,256,18);g.fillStyle='#fff6df';g.font=`800 52px ${FN}`;g.textAlign='center';g.fillText(x,128,84)});
const FT=[flagT('#ee6a16','#7a1f12','ગોવિંદ પાર્ક'),flagT('#13807a','#f5a524','ગોવિંદ પાર્ક'),flagT('#2456b8','#ffffff','સનરાઇઝ')];
const FB2=FT.map(t=>{const c=t.clone();c.needsUpdate=true;c.wrapS=T.RepeatWrapping;c.repeat.x=-1;c.offset.x=1;return c});const FL=[];for(let i=0;i<18;i++){const s=i%2,nr=i>=14,u=(s?1:-1)*(nr?rr(12.2,13.6):rr(2,12.5)),w=nr?rr(-5,1):rr(7.8,11.8),g=new T.PlaneGeometry(1.5,.95,12,1);g.translate(.75,0,0);const m=new T.Mesh(g,new T.MeshStandardMaterial({map:FT[s],side:0,roughness:.65,metalness:0}));m.castShadow=true;m.add(new T.Mesh(g,new T.MeshStandardMaterial({map:FB2[s],side:1,roughness:.65,metalness:0})));const G=new T.Group(),p=new T.Mesh(CYL,new T.MeshStandardMaterial({color:0x8a6a45,roughness:.5,metalness:.15}));p.scale.set(.022,2.6,.022);p.position.y=1.3;m.position.y=2.1;G.add(p,m);G.position.set(u,1.35,w);G.sd=s;G.ph=rnd()*6;G.f=m;CT.add(G);FL.push(G)}
function flags(t,ex){for(const G of FL){const e=.35+ex[G.sd]*.8;G.rotation.z=Math.sin(t*3.2+G.ph)*.45*e;G.rotation.x=Math.cos(t*2.6+G.ph)*.2*e;G.f.rotation.y=Math.sin(t*1.1+G.ph)*.5;const p=G.f.geometry.attributes.position;for(let i=0;i<p.count;i++){const x=p.getX(i);p.setZ(i,Math.sin(x*4.5-t*9+G.ph)*.13*x)}p.needsUpdate=true;G.f.geometry.computeVertexNormals()}}
