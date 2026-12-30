const T=THREE,V=(x,y,z)=>new T.Vector3(x,y,z),PI=Math.PI;
let _s=7;const rnd=()=>{_s=(_s*16807)%2147483647;return _s/2147483647},rr=(a,b)=>a+rnd()*(b-a),pick=a=>a[rnd()*a.length|0];
const cl=(x,a=0,b=1)=>Math.max(a,Math.min(b,x)),mix=(a,b,k)=>a+(b-a)*k,ss=(a,b,x)=>{x=cl((x-a)/(b-a));return x*x*(3-2*x)};
class Batch{constructor(){this.p=[];this.n=[];this.c=[];this.m=new T.Matrix4()}
 add(g,col,x=0,y=0,z=0,sx=1,sy=1,sz=1,rx=0,ry=0,rz=0){const G=g.index?g.toNonIndexed():g,m=new T.Matrix4().compose(V(x,y,z),new T.Quaternion().setFromEuler(new T.Euler(rx,ry,rz)),V(sx,sy,sz)).premultiply(this.m),nm=new T.Matrix3().getNormalMatrix(m),P=G.attributes.position,N=G.attributes.normal,c=new T.Color(col).convertSRGBToLinear(),v=V(0,0,0);
  for(let i=0;i<P.count;i++){v.fromBufferAttribute(P,i).applyMatrix4(m);this.p.push(v.x,v.y,v.z);v.fromBufferAttribute(N,i).applyMatrix3(nm).normalize();this.n.push(v.x,v.y,v.z);this.c.push(c.r,c.g,c.b)}return this}
 box(col,x,y,z,w,h,d,rx,ry,rz){return this.add(BOX,col,x,y,z,w,h,d,rx,ry,rz)}
 geo(){const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(this.p,3));g.setAttribute('normal',new T.Float32BufferAttribute(this.n,3));g.setAttribute('color',new T.Float32BufferAttribute(this.c,3));return g}
 mesh(mat,cast=true){const m=new T.Mesh(this.geo(),mat);m.castShadow=cast;m.receiveShadow=true;return m}}
const BOX=new T.BoxGeometry(1,1,1),CYL=new T.CylinderGeometry(1,1,1,14),SPH=new T.SphereGeometry(1,16,12),SPL=new T.SphereGeometry(1,9,7),CONE=new T.ConeGeometry(1,1,9),ICO=new T.IcosahedronGeometry(1,1),TOR=new T.TorusGeometry(1,.16,6,18);
const limb=(r1,r2,L,n=10)=>{const p=[];for(let i=0;i<=5;i++){const a=i/5*PI/2;p.push(new T.Vector2(Math.max(.0001,r2*Math.sin(a)),-L-r2*Math.cos(a)))}for(let i=0;i<=5;i++){const a=i/5*PI/2;p.push(new T.Vector2(Math.max(.0001,r1*Math.cos(a)),r1*Math.sin(a)))}return new T.LatheGeometry(p,n)};
const PH=(o={})=>new T.MeshStandardMaterial({vertexColors:true,roughness:.82,metalness:.04,...o});
const cv=(w,h,f)=>{const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'),w,h);const t=new T.CanvasTexture(c);t.encoding=T.sRGBEncoding;t.anisotropy=8;return t};
const FN='BL,BG';
const scene=new T.Scene();scene.fog=new T.Fog(0xffffff,60,260);
const W=new Batch(),WN=new Batch(),LF=new Batch(),LAMP=new Batch();
const CX=104,CZ=102;
// ---------- houses
const WALL=['#f0d9b0','#e8b98a','#dfe6d8','#f3c9b8','#cfe0ea','#f5efe0','#e6c36e','#d9a79a','#b9d3c0','#efe2ef'];
function at(x,z,ry){return new T.Matrix4().makeRotationY(ry).setPosition(x,0,z)}
const GAL=[];
function house(x,z,ry,w,d,fl,gal){const M=at(x,z,ry),c=pick(WALL),tr=pick(['#fff6e6','#a8432f','#ffffff','#7a5a48']),H=fl*3.05+.35;[W,WN,LF].forEach(b=>b.m=M);
 W.box(c,0,H/2,-d/2,w-.08,H,d);W.box('#b9a68c',0,.17,.55,w-.1,.34,1.1);
 for(let f=0;f<fl;f++){const y=.35+f*3.05;W.box(tr,0,y+3.0,-d/2,w+.12,.16,d+.2);
  const dx=rnd()<.5?-1:1;
  if(!f){W.box('#5b3420',dx*w*.22,y+1.05,.03,1.05,2.1,.08);W.box('#8a5a35',dx*w*.22,y+1.05,.08,.8,1.8,.04);WN.box('#ffd890',-dx*w*.24,y+1.5,.03,1.3,1.1,.07);for(let i=-2;i<=2;i++)W.box('#40352f',-dx*w*.24+i*.27,y+1.5,.09,.035,1.15,.03);W.box(tr,-dx*w*.24,y+.9,.06,1.5,.1,.18)}
  else{W.box(tr,0,y+.02,.55,w-.15,.14,1.25);W.box(tr,0,y+1.02,1.13,w-.15,.07,.07);const n=Math.round(w/.28);for(let i=0;i<=n;i++)W.box(tr==='#ffffff'?'#8a8f96':tr,-w/2+.12+i*(w-.24)/n,y+.55,1.13,.035,.95,.035);
   W.box('#6b4630',dx*w*.2,y+1.05,.03,.95,2.05,.07);WN.box('#ffdf9e',-dx*w*.22,y+1.45,.03,1.5,1.25,.07);W.box('#e9e4da',-dx*w*.22,y+1.45,.08,.05,1.25,.04);
   if(rnd()<.5)W.box('#eceff1',-dx*w*.36,y+2.45,.2,.8,.5,.3);
   if(rnd()<.45){const cc=['#d6453d','#2f77b5','#f0b429','#3a9b68','#ffffff'];for(let i=0;i<4;i++)W.box(pick(cc),-w*.3+i*.55,y+.72,1.2,.42,.62,.03)}
   if(gal||rnd()<.3)GAL.push([V(rr(-w*.3,w*.3),y+.1,.75).applyMatrix4(M),ry])}}
 W.box(tr,0,H+.45,0,w,.9,.12);W.box(c,-w/2+.06,H+.45,-d/2,.12,.9,d);W.box(c,w/2-.06,H+.45,-d/2,.12,.9,d);
 if(rnd()<.65){W.add(CYL,'#1d1f22',rr(-w*.25,w*.25),H+1,-d*.6,.6,1.2,.6)}
 if(rnd()<.45)for(let i=0;i<2;i++)W.box('#1c3560',-w*.2+i*w*.38,H+1.05,-d*.32,w*.34,.06,1.7,.45);
 [W,WN,LF].forEach(b=>b.m=new T.Matrix4())}
function tree(x,z,h,asop){W.add(CYL,'#6a4a30',x,h*.25,z,.16,h*.5,.16);if(asop){for(let i=0;i<7;i++)LF.add(SPL,pick(['#2f6b2c','#3c7d34','#27602b']),x+rr(-.1,.1),h*.3+i*h*.11,z+rr(-.1,.1),.95-i*.1,h*.13,.95-i*.1)}else for(let i=0;i<34;i++){const a=rr(0,6.28),e=rr(-.5,1.5),R=h*.27,r=R*Math.cos(e);LF.add(ICO,pick(['#4a8a3c','#5a9e48','#3f7a36','#6cae52']),x+Math.cos(a)*r,h*.72+Math.sin(e)*R*.85,z+Math.sin(a)*r,h*rr(.09,.14),h*rr(.07,.11),h*rr(.09,.14),a,a)}}
function bike(x,z,ry,c){W.m=at(x,z,ry);for(const s of[-.62,.62])W.add(TOR,'#1b1b1d',0,.31,s,.27,.27,.27,0,PI/2);W.box(c,0,.72,.12,.24,.26,.55);W.box('#222428',0,.78,-.35,.24,.12,.62);W.box('#7d8288',0,.42,0,.22,.3,.45);W.box(c,0,.62,-.65,.18,.16,.4);W.box('#888d92',0,.75,.62,.06,.75,.06,-.35);W.box('#333333',0,1.05,.5,.62,.05,.05);WN.m=W.m;WN.box('#fff2c0',0,.88,.68,.15,.15,.06);W.m=new T.Matrix4();WN.m=W.m}
function carB(b,c){b.box(c,0,.62,0,1.65,.55,3.9);b.box(c,0,1.1,-.2,1.45,.55,2.1);b.box('#1d2a35',0,1.12,-.2,1.5,.4,1.9);b.box('#1d2a35',0,1.12,-.2,1.3,.42,2.16);for(const a of[-.8,.8])for(const s of[-1.25,1.25])b.add(CYL,'#18181a',a,.33,s,.33,.2,.33,0,0,PI/2);b.box('#fff5d0',.55,.68,1.96,.35,.16,.05);b.box('#fff5d0',-.55,.68,1.96,.35,.16,.05)}
function autoB(b){b.box('#1f8a4c',0,.65,-.2,1.25,.6,1.9);b.box('#f2c21b',0,1.72,-.25,1.3,.14,2.0);b.box('#f2c21b',0,1.35,-1.18,1.25,.8,.1);b.box('#1f8a4c',0,.75,.95,.75,.7,.5,-.25);b.box('#9fc4d6',0,1.35,.78,1.1,.6,.05,-.25);for(const a of[-.6,.6]){b.box('#222222',a,1.3,.72,.05,.8,.05);b.box('#222222',a,1.3,-.2,.05,.8,.05);b.add(CYL,'#18181a',a,.25,-.7,.25,.14,.25,0,0,PI/2)}b.add(CYL,'#18181a',0,.25,1.1,.25,.14,.25,0,0,PI/2);b.box('#fff5d0',0,.85,1.24,.22,.2,.05)}
function busB(b){b.box('#f4f6f8',0,1.7,0,2.4,2.5,9.5);b.box('#e2572b',0,.85,0,2.44,.5,9.54);b.box('#1c2b36',0,2.1,0,2.46,.9,8.6);b.box('#1c2b36',0,2,4.73,2.1,1.2,.08);for(let i=-4;i<5;i++)b.box('#f4f6f8',0,2.1,i*.98,2.48,.95,.1);for(const a of[-1.1,1.1])for(const s of[-3,3])b.add(CYL,'#18181a',a,.5,s,.5,.3,.5,0,0,PI/2)}
// ground planes
function plane(x,z,w,d,y,mat){const m=new T.Mesh(new T.PlaneGeometry(w,d,1,1),mat);m.rotation.x=-PI/2;m.position.set(x,y,z);m.receiveShadow=true;scene.add(m);return m}
const noise=(base,sp,n,rp)=>{const t=cv(512,512,(g,w,h)=>{g.fillStyle=base;g.fillRect(0,0,w,h);for(let i=0;i<n;i++){g.fillStyle=pick(sp);g.globalAlpha=rr(.05,.4);const r=rr(.5,3.2);g.beginPath();g.arc(rnd()*w,rnd()*h,r,0,7);g.fill()}for(let i=0;i<40;i++){g.fillStyle=pick(sp);g.globalAlpha=.06;g.beginPath();g.arc(rnd()*w,rnd()*h,rr(20,80),0,7);g.fill()}});t.wrapS=t.wrapT=T.RepeatWrapping;t.repeat.set(rp[0],rp[1]);return t};
const GM=(t,o={})=>new T.MeshStandardMaterial({map:t,roughness:.92,metalness:.02,...o});
const dirt=(a,b)=>noise('#b98a5c',['#8f6540','#d5aa7c','#a67748','#e0bb90','#7f5a3a'],4200,[a,b]);
plane(60,50,460,420,-.03,GM(noise('#a99a82',['#8d8069','#c2b498'],2500,[60,55])));
plane(-12.5,40,19,420,0,GM(noise('#4d4c4f',['#3c3b3e','#626166','#57565a'],4000,[4,80])));
plane(49,0,102,7,.01,GM(noise('#97928a',['#7e7a73','#b0aba2'],3000,[24,2])));
plane(100,41,8.4,92,.015,GM(noise('#97928a',['#7e7a73','#b0aba2'],3000,[2,22])));
plane(CX,CZ,34,31,.02,GM(dirt(7,6)));
plane(-55,30,62,300,.01,GM(noise('#6d9a4a',['#578338','#86b25e','#4c7731'],4000,[14,60])));
W.box('#c9c3b5',-12.5,.18,40,.7,.36,400);for(let i=0;i<30;i++){tree(-12.5,-60+i*8,2.2,true)}
for(let i=-14;i<40;i++)for(const s of[-17.2,-7.8])W.box('#eeeae0',s,.015,i*6,.14,.02,2.6);
// garden side
for(let i=0;i<60;i++){const z=-62+i*2.6;if(Math.abs(z)<4)continue;W.box('#d7c7a4',-24,.45,z,.3,.9,2.6);W.box('#3d6b46',-24,1.3,z,.06,.9,2.5)}
for(let i=0;i<48;i++){const x=rr(-60,-27),z=rr(-55,75);if(!(z>-32&&z<8))tree(x,z,rr(4.5,8))}
for(const s of[-3.6,3.6])W.box('#c97b4a',-24,2,s,.9,4,.9);
// lane 
for(let x=6,i=0;x<92;i++){const w=rr(4.8,6);if(x>17&&x<25){tree(x+2,-6.5,6);x+=5;continue}house(x+w/2,-4.1,0,w,9,pick([2,2,3]));x+=w}
for(let x=6;x<90;){const w=rr(4.8,6);if(x>30&&x<37){tree(x+2,6.5,6.5);x+=5;continue}house(x+w/2,4.1,PI,w,9,pick([2,3,3]));x+=w}
for(let z=15;z<82;){const w=rr(4.8,6);house(95.2,z+w/2,PI/2,w,9,pick([2,2,3]));z+=w}
for(let z=-12;z<82;){const w=rr(4.8,6);house(104.8,z+w/2,-PI/2,w,9,pick([2,3,2]));z+=w}
for(let z=-60;z<-8;z+=6)house(-1,z,-PI/2,6,10,pick([2,3]));for(let z=10;z<120;z+=6)house(-1,z,-PI/2,6,10,pick([2,3,4]));
// around plot
for(let z=86;z<122;z+=6.2)house(84.5,z+3,PI/2,6.2,9,4,1);for(let z=86;z<122;z+=5.6)house(123.5,z+3,-PI/2,5.6,9,3,1);for(let x=86;x<123;x+=5.8)house(x+2.9,121.5,PI,5.8,9,pick([3,3,4]),1);
for(let x=-30;x<180;x+=9)for(const z of[150,-32])if(rnd()<.8)house(x,z,PI,8,12,pick([4,5,6]));for(let z=-20;z<150;z+=9)house(150,z,-PI/2,8,12,pick([4,5,6]));
for(const[a,b,c,d]of[[87.2,CZ,.2,31],[120.8,CZ,.2,31],[CX,117.5,33.6,.2],[112.5,86.6,16.6,.2],[92,86.6,9.4,.2]])W.box('#d9c9a8',a,.55,b,c,1.1,d);
for(const[x,z]of[[89,115],[119,115.5],[119,89],[89.2,89]])tree(x,z,7);tree(97.3,116,8,1);tree(110,116.2,8,1);
const BC=['#c8321a','#1f4e8c','#222222','#0e7c86','#8c1c3a','#d8d8d8'];for(let i=0;i<16;i++)bike(rr(8,88),pick([-2.75,2.75]),PI/2+rr(-.2,.2),pick(BC));for(let i=0;i<20;i++){const s=pick([-1,1]);bike(100+s*3.5,rr(10,82),PI/2+rr(-.25,.25),pick(BC))}
// gate
for(const s of[-3.9,3.9]){W.box('#c8321a',0,2.2,s,.95,4.4,.95);W.box('#f5efe0',0,4.5,s,1.2,.25,1.2);W.box('#f5efe0',0,.3,s,1.15,.6,1.15);LAMP.add(SPH,'#fff0c0',0,4.9,s,.26,.26,.26);W.box('#f5a524',-.5,2.4,s,.06,2.6,.5)}
W.box('#7a1f12',0,5.35,0,.5,1.35,8.6);W.box('#f5a524',0,6.1,0,.6,.14,8.9);
for(const s of[-6.2,6.2])W.box('#f0d9b0',0,1.1,s*1.0,.3,2.2,3.6);
const sign=(txt,w,h,bg,fg,fs)=>new T.Mesh(new T.PlaneGeometry(w,h),new T.MeshStandardMaterial({map:cv(1024,1024*h/w|0,(g,W2,H2)=>{g.fillStyle=bg;g.fillRect(0,0,W2,H2);g.fillStyle=fg;g.textAlign='center';g.textBaseline='middle';g.font=`800 ${fs}px ${FN}`;g.fillText(txt,W2/2,H2*.55)}),roughness:.55,metalness:.05,emissive:0x221108}));
const gs=sign('ગોવિંદ પાર્ક સોસાયટી',8.2,1.2,'#7a1f12','#ffe9c4',104);gs.position.set(-.27,5.36,0);gs.rotation.y=-PI/2;scene.add(gs);
W.box('#2f5a3a',-24,4.6,0,.4,1.3,8);const gg=sign('ઉત્રાણ ગાર્ડન',7.4,1.1,'#2f5a3a','#fff3dc',110);gg.position.set(-23.77,4.6,0);gg.rotation.y=PI/2;scene.add(gg);
const leaf=s=>{const b=new Batch();for(let i=0;i<9;i++)b.box('#2b2f36',0,1.5,s*(.2+i*.39),.06,2.7,.05);for(const y of[.3,1.5,2.8])b.box('#2b2f36',0,y,s*1.72,.08,.1,3.4);b.add(CYL,'#f5a524',0,1.9,s*1.72,.42,.09,.42,0,0,PI/2);const m=b.mesh(PH());m.position.set(0,0,-s*3.4);scene.add(m);return m};const gL=leaf(1),gR=leaf(-1);
// flood poles, festoon
const POLES=[[88.6,87.6],[119.6,87.6],[88.6,116.6],[119.6,116.6]];for(const[x,z]of POLES){W.add(CYL,'#7b8188',x,4.5,z,.09,9,.09);const a=Math.atan2(CX-x,CZ-z);LAMP.m=at(x,z,a);LAMP.box('#fffbe8',-.45,9,.12,.75,.55,.12,.5);LAMP.box('#fffbe8',.45,9,.12,.75,.55,.12,.5);LAMP.m=new T.Matrix4()}
const FC=['#ffb347','#ff6b4a','#ffe08a','#6fd3c7'];for(const[a,b]of[[0,1],[2,3],[0,2],[1,3]])for(let i=1;i<26;i++){const k=i/26,x=mix(POLES[a][0],POLES[b][0],k),z=mix(POLES[a][1],POLES[b][1],k);LAMP.add(SPL,FC[i%4],x,7.2-Math.sin(k*PI)*1.8,z,.1,.12,.1)}
for(let z=12;z<82;z+=17){W.add(CYL,'#7b8188',96.4,3,z,.07,6,.07);W.box('#7b8188',97.1,6,z,1.5,.06,.06);LAMP.box('#ffe2a0',97.8,5.93,z,.5,.08,.2)}
// cow
{const c='#e9dcc6';W.m=at(97.6,44,.25);W.add(SPH,c,0,1.0,0,.36,.4,.85);W.add(SPH,c,0,1.25,.95,.17,.24,.3,.5);W.add(SPH,c,0,1.42,1.2,.14,.16,.27,.5);for(const a of[-.2,.2])for(const s of[-.55,.55])W.add(CYL,c,a,.38,s,.075,.76,.075);W.add(SPH,'#d8c4a4',0,1.38,.35,.18,.2,.25);for(const a of[-1,1]){W.add(CONE,'#54483c',a*.13,1.66,1.05,.035,.3,.035,0,0,-a*.4);W.add(SPL,c,a*.22,1.45,1.05,.12,.05,.07)}W.box('#cdb898',0,.85,-.85,.05,.7,.05);W.m=new T.Matrix4()}
const winMat=PH({emissive:0xffb040,emissiveIntensity:0}),lampMat=new T.MeshBasicMaterial({vertexColors:true});
scene.add(W.mesh(PH()),LF.mesh(new T.MeshStandardMaterial({vertexColors:true,roughness:.65,metalness:.0})),WN.mesh(winMat,false),LAMP.mesh(lampMat,false));
const veh=f=>{const b=new Batch();f(b);const m=b.mesh(PH());scene.add(m);return m};
const VE=[[veh(autoB),-9,-22,7,1],[veh(busB),-5.6,34,9,1],[veh(b=>carB(b,'#c8321a')),-19,95,-9,-1],[veh(autoB),-16,20,-7,-1],[veh(b=>carB(b,'#e8e8ea')),-8.6,-130,8,1]];
// ---------- court
const CT=new T.Group();CT.position.set(CX,0,CZ);scene.add(CT);
const lt=cv(1024,512,(g,w,h)=>{const m=u=>(u+9.5)/19*w,n=v=>(v+5)/10*h;g.strokeStyle='#fffdf4';g.lineWidth=6;const ln=(a,b,c,d)=>{for(let i=0;i<60;i++){g.globalAlpha=rr(.55,1);g.beginPath();g.moveTo(mix(m(a),m(c),i/60)+rr(-1,1),mix(n(b),n(d),i/60)+rr(-1,1));g.lineTo(mix(m(a),m(c),(i+1)/60),mix(n(b),n(d),(i+1)/60));g.stroke()}};ln(-9,-4.5,9,-4.5);ln(-9,4.5,9,4.5);for(const u of[-9,-3,0,3,9])ln(u,-4.5,u,4.5)});
const lines=new T.Mesh(new T.PlaneGeometry(19,10),new T.MeshStandardMaterial({map:lt,transparent:true,roughness:.5,metalness:0,polygonOffset:true,polygonOffsetFactor:-2}));lines.rotation.x=-PI/2;lines.position.y=.035;lines.receiveShadow=true;CT.add(lines);
const NET=new T.Group();CT.add(NET);{const b=new Batch();for(const s of[-5.1,5.1]){b.add(CYL,'#7a8086',0,1.3,s,.055,2.6,.055);b.box('#d9d9d9',0,.9,s*1.13,.02,2.1,.02,s>0?-.55:.55)}b.box('#fff8e8',0,2.42,0,.03,.09,10);b.box('#fff8e8',0,1.45,0,.03,.05,10);for(const s of[-4.5,4.5])for(let i=0;i<6;i++)b.box(i%2?'#ffffff':'#d6362a',0,1.6+i*.3,s,.03,.3,.03);NET.add(b.mesh(PH()));
 const t=cv(1024,128,(g,w,h)=>{g.strokeStyle='#26221f';g.lineWidth=2.2;for(let i=0;i<=100;i++){g.beginPath();g.moveTo(i*w/100,0);g.lineTo(i*w/100,h);g.stroke()}for(let i=0;i<=10;i++){g.beginPath();g.moveTo(0,i*h/10);g.lineTo(w,i*h/10);g.stroke()}});
 const m=new T.Mesh(new T.PlaneGeometry(10,1),new T.MeshBasicMaterial({map:t,transparent:true,side:2,opacity:.75,depthWrite:false}));m.rotation.y=PI/2;m.position.y=1.93;NET.add(m)}
// umpire stand
{const b=new Batch();for(const a of[-.35,.35])for(const s of[-.3,.3])b.box('#8a5a35',a,.8,5.9+s,.07,1.6,.07);b.box('#a06a3f',0,1.6,5.9,.8,.08,.75);for(let i=1;i<4;i++)b.box('#8a5a35',0,i*.4,5.6,.7,.05,.05);CT.add(b.mesh(PH()))}
const ball=new T.Mesh(new T.SphereGeometry(.125,20,16),new T.MeshStandardMaterial({roughness:.35,metalness:.04,map:cv(256,128,(g,w,h)=>{g.fillStyle='#fff6df';g.fillRect(0,0,w,h);const c=['#f5a524','#c8321a','#fff6df','#1f4e8c'];for(let i=0;i<8;i++){g.fillStyle=c[i%4];g.beginPath();g.moveTo(i*32,0);g.quadraticCurveTo(i*32+26,h/2,i*32,h);g.lineTo(i*32+22,h);g.quadraticCurveTo(i*32+46,h/2,i*32+22,0);g.fill()}})}));ball.castShadow=true;CT.add(ball);
const glow=cv(64,64,g=>{const r=g.createRadialGradient(32,32,0,32,32,32);r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(0,0,64,64)});
const trail=[...Array(16)].map(()=>{const s=new T.Sprite(new T.SpriteMaterial({map:glow,color:0xff8a20,blending:T.AdditiveBlending,transparent:true,depthWrite:false}));CT.add(s);return s});
const dust=[...Array(46)].map(()=>{const s=new T.Sprite(new T.SpriteMaterial({map:glow,color:0xc99a6a,transparent:true,depthWrite:false}));s.u={a:rr(0,6.28),v:rr(.6,3.2),h:rr(.5,2.4),r:rr(.25,.7)};CT.add(s);return s});
const beams=POLES.map(([x,z])=>{const s=new T.Sprite(new T.SpriteMaterial({map:glow,color:0xfff0cc,blending:T.AdditiveBlending,transparent:true,depthWrite:false,fog:false}));s.position.set(x,9,z);s.scale.set(5,5,1);scene.add(s);return s});
