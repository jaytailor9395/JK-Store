/* JK Volleyball - Step 1 real playable prototype (v2)
   Reuses the detailed court/character/lighting assets from world.js + people.js
   (same assets used in the cinematic trailer) with REAL interactive controls. */
(function(){
const T = THREE, V=(x,y,z)=>new T.Vector3(x,y,z), PI=Math.PI;
const canvas = document.getElementById('c');

// ---------- renderer / camera / lighting (reusing trailer-quality setup) ----------
const RN = new T.WebGLRenderer({canvas, antialias:true});
RN.setSize(innerWidth, innerHeight);
RN.shadowMap.enabled = true; RN.shadowMap.type = T.PCFSoftShadowMap;
RN.outputEncoding = T.sRGBEncoding; RN.toneMapping = T.ACESFilmicToneMapping; RN.toneMappingExposure = 1.3;
const cam = new T.PerspectiveCamera(58, innerWidth/innerHeight, 0.1, 700);

const hemi = new T.HemisphereLight(0xffffff,0x886644,.5); scene.add(hemi);
const sun = new T.DirectionalLight(0xffffff,1); sun.castShadow=true; sun.shadow.mapSize.set(2048,2048);
sun.shadow.bias=-.0006; sun.shadow.normalBias=.03; scene.add(sun, sun.target);
const sky = new T.Mesh(new T.SphereGeometry(500,32,20), new T.ShaderMaterial({side:1,depthWrite:false,fog:false,
  uniforms:{a:{value:new T.Color()},b:{value:new T.Color()},d:{value:V(0,1,0)},g:{value:new T.Color()}},
  vertexShader:'varying vec3 v;void main(){v=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
  fragmentShader:'varying vec3 v;uniform vec3 a,b,d,g;void main(){vec3 q=normalize(v);float y=max(q.y,0.);vec3 c=mix(b,a,pow(y,.55));float s=max(dot(q,normalize(d)),0.);c+=g*(pow(s,6.)*.3);gl_FragColor=vec4(c,1.);}'
})); scene.add(sky);
const C3 = h=>new T.Color(h).convertSRGBToLinear();
function daylight(fx,fz,R){
  sun.color=C3('#fff6e2'); sun.intensity=1.6;
  const el=58*PI/180, az=120*PI/180, d=V(Math.sin(az)*Math.cos(el),Math.sin(el),-Math.cos(az)*Math.cos(el));
  sun.target.position.set(fx,0,fz); sun.position.copy(d).multiplyScalar(90).add(sun.target.position); sun.target.updateMatrixWorld();
  const S=sun.shadow.camera; S.left=S.bottom=-R; S.right=S.top=R; S.near=5; S.far=190; S.updateProjectionMatrix();
  hemi.color=C3('#cfe3ee'); hemi.groundColor=C3('#a08058'); hemi.intensity=.62;
  sky.material.uniforms.a.value=C3('#3f86d0'); sky.material.uniforms.b.value=C3('#cfe3ee'); sky.material.uniforms.d.value=d; sky.material.uniforms.g.value=C3('#fff6e2');
  scene.fog.color = C3('#cfe3ee').lerp(C3('#3f86d0'),.15);
}
daylight(CX, CZ, 16);

// ---------- characters: reuse already-built JAY + computer squad ----------
ALL.forEach((p,i)=>{ p.visible = (i===11); });
TS.forEach((p,i)=>{ p.visible = (i===0); });
let jay = ALL[11], jayIdx = 11;
const botChar = TS[0];
UMP.visible = true;

// jersey name tag above the controlled player
function makeTag(text, color){
  const cv=document.createElement('canvas'); cv.width=256; cv.height=64;
  const cx=cv.getContext('2d'); cx.fillStyle=color; cx.beginPath();
  cx.moveTo(10,0); cx.lineTo(246,0); cx.quadraticCurveTo(256,0,256,10); cx.lineTo(256,54); cx.quadraticCurveTo(256,64,246,64);
  cx.lineTo(10,64); cx.quadraticCurveTo(0,64,0,54); cx.lineTo(0,10); cx.quadraticCurveTo(0,0,10,0); cx.fill();
  cx.font='bold 30px Arial'; cx.fillStyle='#fff6df'; cx.textAlign='center'; cx.textBaseline='middle'; cx.fillText(text,128,34);
  const tex=new T.CanvasTexture(cv);
  const spr=new T.Sprite(new T.SpriteMaterial({map:tex, depthTest:false}));
  spr.scale.set(1.3,0.33,1); spr.renderOrder=999;
  return spr;
}
let jayTag = null;
function selectPlayer(idx){
  ALL.forEach((p,i)=>{ p.visible = (i===idx); });
  jay = ALL[idx]; jayIdx = idx;
  jay.scale.setScalar(1.14);
  if(jayTag && jayTag.parent) jayTag.parent.remove(jayTag);
  jayTag = makeTag(`${NAMES[idx][0].toUpperCase()} ${NAMES[idx][1]} YOU`, '#1f8a4c');
  jayTag.position.set(0,2.25,0); jay.add(jayTag);
}
selectPlayer(11);

// court geometry constants (from world.js: lines 19 wide x 10 deep, net at local x=0)
const HALF_X = 9.3, HALF_Z = 4.6, NET_H = 2.25;
// JAY occupies x<0 half, computer occupies x>0 half (CT-local space)
let jayP = {x:-5, z:0}, jayVel = {x:0, z:0};
let botP = {x:5, z:0}, botVel = {x:0, z:0};
const MAX_SPEED = 4.0, ACCEL = 14, FRICTION = 10;
let jayWalkPhase = 0, botWalkPhase = 0, idleBreathT = 0;
// jump-timed hits: t is pre-seeded to the apex so the character reads as already airborne at contact,
// then falls through the back half — a real spike jump, not a flat-footed poke.
let jayJump = {t:999, dur:0.46, h:0}, botJump = {t:999, dur:0.46, h:0};
function triggerJump(jump, height){ jump.t = jump.dur*0.5; jump.h = height; }
function jumpY(jump, dt){
  if(jump.t < jump.dur){ jump.t += dt; return Math.max(0, Math.sin(PI*Math.min(1,jump.t/jump.dur)))*jump.h; }
  return 0;
}
let camShakeT = 0, camShakeMag = 0;
function triggerShake(mag, dur){ camShakeT = dur; camShakeMag = mag; }
// procedural run/idle cycle so legs/arms actually swing while moving instead of gliding like a statue on rails
function cyclePose(basePose, phase, speedFrac, idleT){
  const a = basePose.slice();
  if(speedFrac > 0.02){
    const amt = 0.35 + speedFrac*0.55;
    const s = Math.sin(phase), s2 = Math.sin(phase+Math.PI);
    a[7]  += s*amt;      a[8]  += s2*amt;      // thighs swing opposite
    a[9]  += Math.max(0, -s*amt*0.8);          // knee bend on forward swing (L)
    a[10] += Math.max(0, -s2*amt*0.8);         // knee bend on forward swing (R)
    a[5]  += s2*amt*0.5; a[6]  += s*amt*0.5;   // arms counter-swing
    a[0]  += Math.sin(phase*2)*0.025;          // tiny torso bob
  } else {
    a[0] += Math.sin(idleT*1.6)*0.015;         // subtle idle breathing sway
  }
  return a;
}
const DIFF = { easy:{speed:2.2,reach:1.9,anticip:0.15,err:0.9}, normal:{speed:3.1,reach:1.7,anticip:0.55,err:0.45}, hard:{speed:4.0,reach:1.55,anticip:0.9,err:0.15} };
let botAimErr = 0, botAimErrT = 0;
let difficulty = 'normal';
let sensitivity = 1.0;
const CAM_DIST = { near:3.9, normal:5.4, far:7.4 };
let camDist = 'normal';

// ---------- ball: reuse the already-textured volleyball mesh from world.js ----------
let ballPos = V(-5, 1.3, 0), ballVel = V(0,0,0);
const GRAVITY = -15.5; // stronger-than-real gravity: snappy, readable arcs instead of a flat/floaty line
const ballHistory = [];
trail.forEach(s=>{ s.visible=false; s.scale.setScalar(0.22); });
function updateTrail(active){
  if(active){
    ballHistory.unshift({x:ballPos.x,y:ballPos.y,z:ballPos.z});
    if(ballHistory.length>trail.length) ballHistory.length = trail.length;
  } else if(ballHistory.length){ ballHistory.length = 0; }
  for(let i=0;i<trail.length;i++){
    const h = ballHistory[i];
    if(h){
      trail[i].visible=true; trail[i].position.set(h.x,h.y,h.z);
      const f = 1-i/trail.length;
      trail[i].material.opacity = f*0.55;
      trail[i].scale.setScalar(0.1+0.16*f);
    } else trail[i].visible=false;
  }
}
// projectile helper: given start/end points and a flight time, returns the initial
// velocity that lands exactly on target at that time under GRAVITY (real parabolic arc).
function ballisticVel(fromX,fromY,fromZ, toX,toY,toZ, t){
  const g = -GRAVITY;
  return {
    x: (toX-fromX)/t,
    y: (toY-fromY + 0.5*g*t*t)/t,
    z: (toZ-fromZ)/t
  };
}

// ---------- smooth pose blending + action-hold (so action poses actually show instead of
// being stomped by the per-frame idle pose call) ----------
const poseState = new Map();
function poseFor(char){
  let s = poseState.get(char);
  if(!s) s = { cur:P.ready.slice(), pitch:0, from:P.ready.slice(), fromPitch:0, target:P.ready, targetPitch:0, t:1, dur:0.12, holdUntil:0 };
  poseState.set(char, s);
  return s;
}
// nowMs: current animate() clock; holdMs: how long this pose should resist being overridden by idle state
function setPose(char, arr, pitch=0, nowMs=0, holdMs=0, dur=0.12){
  const s = poseFor(char);
  if(nowMs < s.holdUntil && arr!==P.ready) { /* let an in-progress emphatic pose finish naturally */ }
  s.from = s.cur.slice(); s.fromPitch = s.pitch;
  s.target = arr; s.targetPitch = pitch; s.dur = dur; s.t = 0;
  s.holdUntil = nowMs + holdMs;
}
function tickPose(char, dt){
  const s = poseState.get(char);
  if(!s) return;
  if(s.t < 1){
    s.t = Math.min(1, s.t + dt/s.dur);
    const e = s.t*s.t*(3-2*s.t);
    for(let i=0;i<13;i++) s.cur[i] = s.from[i] + (s.target[i]-s.from[i])*e;
    s.pitch = s.fromPitch + (s.targetPitch-s.fromPitch)*e;
  }
  char.pose(s.cur, s.pitch);
}

// ---------- synthesized sound effects (WebAudio, no asset files needed) ----------
const SFX = (()=>{
  let ctx = null;
  function get(){
    if(!ctx){ try{ ctx = new (window.AudioContext||window.webkitAudioContext)(); }catch(e){ ctx=null; } }
    return ctx;
  }
  function unlock(){ const c=get(); if(c && c.state==='suspended') c.resume(); }
  window.addEventListener('pointerdown', unlock, {once:false});
  function tone(freq, dur, type, vol, sweepTo){
    const c = get(); if(!c) return;
    const t0 = c.currentTime;
    const osc = c.createOscillator(), g = c.createGain();
    osc.type = type||'sine'; osc.frequency.setValueAtTime(freq, t0);
    if(sweepTo) osc.frequency.exponentialRampToValueAtTime(Math.max(20,sweepTo), t0+dur);
    g.gain.setValueAtTime(0.0001, t0);
    g.gain.exponentialRampToValueAtTime(vol||0.25, t0+0.012);
    g.gain.exponentialRampToValueAtTime(0.0001, t0+dur);
    osc.connect(g); g.connect(c.destination);
    osc.start(t0); osc.stop(t0+dur+0.02);
  }
  function noiseBurst(dur, vol, hp){
    const c = get(); if(!c) return;
    const t0 = c.currentTime;
    const n = Math.floor(c.sampleRate*dur);
    const buf = c.createBuffer(1, n, c.sampleRate);
    const d = buf.getChannelData(0);
    for(let i=0;i<n;i++) d[i] = (Math.random()*2-1) * (1-i/n);
    const src = c.createBufferSource(); src.buffer = buf;
    const filt = c.createBiquadFilter(); filt.type = hp?'highpass':'lowpass'; filt.frequency.value = hp||1800;
    const g = c.createGain(); g.gain.setValueAtTime(vol||0.2, t0); g.gain.exponentialRampToValueAtTime(0.0001, t0+dur);
    src.connect(filt); filt.connect(g); g.connect(c.destination);
    src.start(t0);
  }
  let ambientStarted = false, ambientGain = null;
  function startAmbient(){
    const c = get(); if(!c || ambientStarted) return;
    ambientStarted = true;
    const dur = 4; // loop buffer of soft crowd-murmur noise
    const n = Math.floor(c.sampleRate*dur);
    const buf = c.createBuffer(1, n, c.sampleRate);
    const d = buf.getChannelData(0);
    let v=0;
    for(let i=0;i<n;i++){ v += (Math.random()*2-1-v)*0.02; d[i]=v; } // brown-noise-ish murmur, not harsh static
    const src = c.createBufferSource(); src.buffer = buf; src.loop = true;
    const filt = c.createBiquadFilter(); filt.type='bandpass'; filt.frequency.value=900; filt.Q.value=0.6;
    ambientGain = c.createGain(); ambientGain.gain.value = 0.05;
    const lfo = c.createOscillator(); lfo.frequency.value = 0.13;
    const lfoGain = c.createGain(); lfoGain.gain.value = 0.018;
    lfo.connect(lfoGain); lfoGain.connect(ambientGain.gain);
    src.connect(filt); filt.connect(ambientGain); ambientGain.connect(c.destination);
    src.start(); lfo.start();
  }
  return {
    hit(kind){
      if(kind==='SMASH') { tone(180,0.09,'square',0.3,70); noiseBurst(0.07,0.18,2200); }
      else if(kind==='SET') { tone(520,0.1,'sine',0.16,620); }
      else { tone(300,0.1,'triangle',0.18,250); }
    },
    serve(){ tone(440,0.18,'sine',0.14,880); },
    bounce(){ noiseBurst(0.12,0.22,900); },
    net(){ tone(140,0.22,'sawtooth',0.2,90); },
    whistle(){ tone(1200,0.3,'sine',0.18,1500); },
    cheer(){
      noiseBurst(0.5,0.22,500);
      tone(300,0.4,'sine',0.12,500);
      if(ambientGain){ const c=get(), t0=c.currentTime; ambientGain.gain.setTargetAtTime(0.16,t0,0.05); ambientGain.gain.setTargetAtTime(0.05,t0+0.9,0.4); }
    },
    fanfare(){ [523,659,784,1046].forEach((f,i)=>setTimeout(()=>tone(f,0.3,'triangle',0.2),i*110)); },
    click(){ tone(700,0.05,'square',0.08); },
    startAmbient
  };
})();

// ---------- HUD refs ----------
const state = { phase:'serve-ready', charging:false, chargeStart:0, lastHitBy:null, score:{a:0,b:0}, sets:{a:0,b:0}, bannerT:0 };
const scoreA = document.querySelector('#scoreBar .a'), scoreB = document.querySelector('#scoreBar .b');
const setsLine = document.getElementById('setsLine');
const banner = document.getElementById('banner'), hint = document.getElementById('hint'), actionBtn = document.getElementById('actionBtn');
function setBanner(txt,dur){ state.bannerT=dur||1.6; banner.textContent=txt; banner.style.opacity='1'; }
function refreshSetsLine(){ setsLine.textContent = `Sets ${state.sets.a} - ${state.sets.b} (Best of 3)`; }
const overlay = document.getElementById('overlay');
const OPP_POOL = ['AMROLI WARRIORS','MOTA VARACHHA KINGS','UTRAN TIGERS','SURAT SMASHERS','RANDER RAIDERS','KATARGAM CHAMPIONS'];
let oppName = 'COMPUTER';
const oppNameBar = document.getElementById('oppNameBar'), oppNameLobby = document.getElementById('oppNameLobby');
function rollOpponent(){
  oppName = OPP_POOL[Math.floor(Math.random()*OPP_POOL.length)];
  oppNameBar.textContent = oppName; oppNameLobby.textContent = oppName;
}
rollOpponent();
function showResult(side){
  overlay.innerHTML = `<h1>${side==='a'?'GOVIND PARK WINS!':oppName+' WINS!'}</h1>
    <h2>Match Result</h2>
    <div class="big">Sets ${state.sets.a} - ${state.sets.b}</div>
    <div class="sub">Final set score: ${state.score.a} - ${state.score.b}</div>
    <button id="playAgainBtn">PLAY AGAIN</button>`;
  overlay.classList.remove('hidden');
  document.getElementById('playAgainBtn').addEventListener('pointerdown', e=>{
    e.preventDefault(); SFX.click(); overlay.classList.add('hidden'); restartMatch();
  });
}
const MATCH_POINTS = 15, SETS_TO_WIN = 2;
function awardPoint(side, label){
  state.score[side]++;
  scoreA.textContent=state.score.a; scoreB.textContent=state.score.b;
  const el = side==='a'?scoreA:scoreB;
  el.style.transition='none'; el.style.transform='scale(1.7)';
  requestAnimationFrame(()=>{ el.style.transition='transform .35s ease-out'; el.style.transform='scale(1)'; });
  SFX.cheer();
  if(state.score[side] >= MATCH_POINTS){
    state.sets[side]++; refreshSetsLine();
    if(state.sets[side] >= SETS_TO_WIN){
      state.phase='matchover';
      setBanner((side==='a'?'GOVIND PARK':oppName)+' WINS THE MATCH!', 9999);
      actionBtn.textContent='RESTART'; hint.style.opacity='0';
      SFX.fanfare();
      setTimeout(()=>showResult(side), 1300);
    } else {
      state.phase='point';
      setBanner((side==='a'?'GOVIND PARK':oppName)+' WINS THE SET!', 1.8);
      state.score.a=0; state.score.b=0;
      setTimeout(()=>{ scoreA.textContent='0'; scoreB.textContent='0'; resetServe(); }, 1900);
    }
    return;
  }
  setBanner(label, 1.8);
  state.phase='point';
  setTimeout(resetServe, 1700);
}
function startReplay(side, label){
  state.phase='replay'; state.replayT=0.85; state.replaySide=side; state.replayLabel=label;
  ballVel.y = Math.abs(ballVel.y)*0.4; ballVel.x*=0.25; ballVel.z*=0.25;
  setBanner('REPLAY', 1.0);
}
function restartMatch(){
  rollOpponent();
  state.score.a=0; state.score.b=0; state.sets.a=0; state.sets.b=0;
  scoreA.textContent='0'; scoreB.textContent='0'; refreshSetsLine();
  state.bannerT=0; banner.style.opacity='0';
  overlay.classList.add('hidden');
  resetServe();
}
refreshSetsLine();
document.getElementById('playBtn').addEventListener('pointerdown', e=>{
  e.preventDefault(); SFX.click(); showRosterSelect();
});
function showRosterSelect(){
  let pick = jayIdx;
  const cells = NAMES.map((n,i)=>`<button class="rosterBtn${i===pick?' sel':''}" data-i="${i}">${n[0]}<br>#${n[1]}</button>`).join('');
  overlay.innerHTML = `<h1>CHOOSE PLAYER</h1><h2>Pick your Govind Park player</h2>
    <div id="rosterGrid">${cells}</div>
    <button id="startBtn">PLAY</button>`;
  const grid = document.getElementById('rosterGrid');
  grid.querySelectorAll('.rosterBtn').forEach(b=>b.addEventListener('pointerdown', e=>{
    e.preventDefault(); SFX.click(); pick = parseInt(b.dataset.i,10);
    grid.querySelectorAll('.rosterBtn').forEach(x=>x.classList.remove('sel'));
    b.classList.add('sel');
  }));
  document.getElementById('startBtn').addEventListener('pointerdown', e=>{
    e.preventDefault(); SFX.click(); selectPlayer(pick); overlay.classList.add('hidden'); resetServe(); SFX.startAmbient();
  });
}

function resetServe(){
  state.phase='serve-ready';
  ballPos.set(jayP.x+0.4, 1.3, jayP.z); ballVel.set(0,0,0);
  state.jayTouches=0; state.botTouches=0;
  hint.textContent = 'Serve: MOVE button hold kari ne power banao, chhodo'; hint.style.opacity='1';
  actionBtn.textContent='SERVE';
}

// ---------- joystick ----------
const joyBase = document.getElementById('joyBase'), joyKnob = document.getElementById('joyKnob');
let joyActive=false, joyId=null, joyVec={x:0,y:0};
function setJoyFromEvent(clientX,clientY){
  const r=joyBase.getBoundingClientRect(); const cx=r.left+r.width/2, cy=r.top+r.height/2;
  let dx=clientX-cx, dy=clientY-cy; const R=r.width/2-14; const d=Math.hypot(dx,dy);
  if(d>R){ dx=dx/d*R; dy=dy/d*R; }
  joyKnob.style.left=(r.width/2-28+dx)+'px'; joyKnob.style.top=(r.height/2-28+dy)+'px';
  joyVec.x=dx/R; joyVec.y=dy/R;
}
function resetJoy(){ joyVec.x=0; joyVec.y=0; joyKnob.style.left='37px'; joyKnob.style.top='37px'; joyActive=false; joyId=null; }
joyBase.addEventListener('pointerdown', e=>{ joyActive=true; joyId=e.pointerId; joyBase.setPointerCapture(e.pointerId); setJoyFromEvent(e.clientX,e.clientY); });
joyBase.addEventListener('pointermove', e=>{ if(joyActive && e.pointerId===joyId) setJoyFromEvent(e.clientX,e.clientY); });
['pointerup','pointercancel','pointerleave'].forEach(ev=>joyBase.addEventListener(ev, e=>{ if(e.pointerId===joyId) resetJoy(); }));

// ---------- action / dive buttons ----------
actionBtn.addEventListener('pointerdown', e=>{
  e.preventDefault();
  if(state.phase==='matchover'){ restartMatch(); }
  else if(state.phase==='serve-ready'){ state.charging=true; state.chargeStart=performance.now(); }
  else if(state.phase==='rally'){ tryHit('jay'); }
});
actionBtn.addEventListener('pointerup', ()=>{ if(state.charging){ state.charging=false; doServe(); } });
actionBtn.addEventListener('pointerleave', ()=>{ if(state.charging){ state.charging=false; doServe(); } });

const diveBtn = document.getElementById('diveBtn');
let diveCooldown=0, diving=0;
diveBtn.addEventListener('pointerdown', e=>{
  e.preventDefault();
  if(diveCooldown>0 || state.phase!=='rally') return;
  diving=0.45; diveCooldown=1.6;
  let lx=-joyVec.y*1.6, lz=joyVec.x*1.6;
  if(Math.hypot(lx,lz)<0.1){
    const dx=ballPos.x-jayP.x, dz=ballPos.z-jayP.z, d=Math.hypot(dx,dz)||1;
    lx = dx/d*1.6; lz = dz/d*1.6;
  }
  jayP.x = Math.max(-HALF_X+0.4, Math.min(-0.4, jayP.x+lx));
  jayP.z = Math.max(-HALF_Z+0.4, Math.min(HALF_Z-0.4, jayP.z+lz));
  setPose(jay, P.dive, 0, performance.now(), 350, 0.06);
  tryHit('jay', true);
});

// ---------- settings panel (difficulty) ----------
const gearBtn = document.getElementById('gear');
const settingsPanel = document.createElement('div');
settingsPanel.className = 'hud-el';
settingsPanel.style.cssText = 'right:20px;top:66px;background:rgba(20,10,8,.88);border-radius:10px;padding:10px;display:none;flex-direction:column;gap:6px;min-width:130px;';
settingsPanel.innerHTML = `<div style="color:#fff6df;font-size:12px;font-weight:bold;">AI Difficulty</div>
  <div style="display:flex;gap:4px;">
    <button data-d="easy" style="flex:1;padding:6px 2px;border-radius:6px;border:none;font-weight:bold;cursor:pointer;font-size:11px;">Easy</button>
    <button data-d="normal" style="flex:1;padding:6px 2px;border-radius:6px;border:none;font-weight:bold;cursor:pointer;font-size:11px;">Normal</button>
    <button data-d="hard" style="flex:1;padding:6px 2px;border-radius:6px;border:none;font-weight:bold;cursor:pointer;font-size:11px;">Hard</button>
  </div>
  <div style="color:#fff6df;font-size:12px;font-weight:bold;margin-top:6px;">Camera</div>
  <div style="display:flex;gap:4px;">
    <button data-c="near" style="flex:1;padding:6px 2px;border-radius:6px;border:none;font-weight:bold;cursor:pointer;font-size:11px;">Near</button>
    <button data-c="normal" style="flex:1;padding:6px 2px;border-radius:6px;border:none;font-weight:bold;cursor:pointer;font-size:11px;">Normal</button>
    <button data-c="far" style="flex:1;padding:6px 2px;border-radius:6px;border:none;font-weight:bold;cursor:pointer;font-size:11px;">Far</button>
  </div>
  <div style="color:#fff6df;font-size:12px;font-weight:bold;margin-top:6px;">Joystick Sensitivity</div>
  <input id="sensSlider" type="range" min="60" max="160" value="100" style="width:100%;">
  <label style="color:#fff6df;font-size:11px;display:flex;align-items:center;gap:6px;margin-top:4px;"><input id="diveToggle" type="checkbox" checked style="width:16px;height:16px;">Show DIVE button</label>`;
document.getElementById('hud').appendChild(settingsPanel);
function refreshDiffButtons(){
  settingsPanel.querySelectorAll('button[data-d]').forEach(b=>{
    b.style.background = (b.dataset.d===difficulty) ? '#f5a524' : '#4a3a2c';
    b.style.color = (b.dataset.d===difficulty) ? '#3a1410' : '#fff6df';
  });
}
function refreshCamButtons(){
  settingsPanel.querySelectorAll('button[data-c]').forEach(b=>{
    b.style.background = (b.dataset.c===camDist) ? '#f5a524' : '#4a3a2c';
    b.style.color = (b.dataset.c===camDist) ? '#3a1410' : '#fff6df';
  });
}
settingsPanel.querySelectorAll('button[data-d]').forEach(b=>b.addEventListener('pointerdown', e=>{
  e.preventDefault(); difficulty = b.dataset.d; refreshDiffButtons();
}));
settingsPanel.querySelectorAll('button[data-c]').forEach(b=>b.addEventListener('pointerdown', e=>{
  e.preventDefault(); camDist = b.dataset.c; refreshCamButtons();
}));
document.getElementById('sensSlider').addEventListener('input', e=>{ sensitivity = parseInt(e.target.value,10)/100; });
document.getElementById('diveToggle').addEventListener('change', e=>{ diveBtn.style.display = e.target.checked ? 'flex' : 'none'; });
refreshDiffButtons(); refreshCamButtons();
let settingsOpen=false;
gearBtn.addEventListener('pointerdown', e=>{ e.preventDefault(); SFX.click(); settingsOpen=!settingsOpen; settingsPanel.style.display = settingsOpen?'flex':'none'; });

function doServe(){
  const power = Math.min(1, (performance.now()-state.chargeStart)/900);
  const fromX=jayP.x+0.4, fromY=1.3, fromZ=jayP.z;
  const targetX = 3.0 + power*4.5 + Math.random()*1.5;
  const targetZ = jayP.z + joyVec.x*3.0 + (Math.random()*2-1)*0.8;
  const speed = 7.5 + power*5.5; // horizontal travel speed -> shorter/flatter at low power, deep/fast at full power
  const horiz = Math.hypot(targetX-fromX, targetZ-fromZ);
  const t = Math.max(0.35, horiz/speed);
  const v = ballisticVel(fromX,fromY,fromZ, targetX,0.15,targetZ, t);
  ballVel.set(v.x, v.y, v.z);
  ballPos.set(fromX, fromY, fromZ);
  state.phase='rally'; state.lastHitBy='jay';
  actionBtn.textContent='HIT'; hint.style.opacity='0';
  SFX.whistle(); SFX.serve();
  setPose(jay, P.wind, 0, performance.now(), 250, 0.05);
}

state.jayTouches = 0; state.botTouches = 0;
function touchLabel(n){ return n<=1?'BUMP':n===2?'SET':'SMASH'; }

function tryHit(who, extended){
  const p = who==='jay'?jayP:botP;
  const dist = Math.hypot(ballPos.x-p.x, ballPos.z-p.z);
  if(dist > (extended?2.6:1.6)) return false;
  const towardSign = who==='jay'? 1 : -1;
  if(who==='jay'){ state.jayTouches = Math.min(3, state.jayTouches+1); state.botTouches=0; }
  else { state.botTouches = Math.min(3, state.botTouches+1); state.jayTouches=0; }
  const touches = who==='jay'? state.jayTouches : state.botTouches;
  const kind = touchLabel(touches);
  const char = who==='jay'?jay:botChar;
  const fromX=p.x, fromY=1.6, fromZ=p.z + Math.sign(ballPos.z-p.z || 1)*0.25;
  let targetX,targetZ,targetY,speed,pose;
  if(kind==='BUMP'){
    // controlled pass, stays on own side, pops up for a SET
    targetX = p.x - towardSign*2.0; targetZ = p.z + (who==='jay'?joyVec.x*1.4:0);
    targetY = 2.4; speed = 4.6; pose=P.bump;
  } else if(kind==='SET'){
    // high floaty arc near the net, own side, ready for a SMASH
    targetX = towardSign*0.9; targetZ = p.z + (who==='jay'?joyVec.x*1.0:0);
    targetY = 2.0; speed = 3.6; pose=P.set;
  } else {
    // SMASH — driven hard and low into opponent court, resets touch count
    targetX = -towardSign * (3.5 + Math.random()*4.5);
    targetZ = (Math.random()*2-1)*3.6 + (who==='jay'?joyVec.x*2.0:0);
    targetY = 0.25; speed = 10.5; pose=P.hit;
    if(who==='jay') state.jayTouches=0; else state.botTouches=0;
  }
  const horiz = Math.max(0.6, Math.hypot(targetX-fromX, targetZ-fromZ));
  const t = Math.max(0.28, horiz/speed);
  const v = ballisticVel(fromX,fromY,fromZ, targetX,targetY,targetZ, t);
  ballVel.set(v.x, v.y, v.z);
  ballPos.set(fromX, fromY, fromZ);
  state.lastHitBy = who;
  if(who==='jay') setBanner(kind, 0.7);
  SFX.hit(kind);
  setPose(char, pose, 0, performance.now(), 280, 0.05);
  if(kind==='SMASH'){
    triggerJump(who==='jay'?jayJump:botJump, 0.62);
    triggerShake(0.08, 0.18);
  } else if(kind==='SET'){
    triggerJump(who==='jay'?jayJump:botJump, 0.22);
  }
  return true;
}

// ---------- camera ----------
let camSmooth = null;
const _jv = V(), _bv = V();
function updateCamera(dt){
  if(state.phase==='replay'){
    ball.getWorldPosition(_bv);
    const desired = V(_bv.x-2.0, _bv.y+1.3, _bv.z+2.4);
    if(!camSmooth){ camSmooth = desired.clone(); }
    camSmooth.lerp(desired, Math.min(1, dt*6));
    cam.position.copy(camSmooth);
    cam.lookAt(_bv.x, _bv.y+0.2, _bv.z);
    return;
  }
  jay.getWorldPosition(_jv);
  const desired = V(_jv.x-CAM_DIST[camDist], 2.9, _jv.z);
  if(!camSmooth){ camSmooth = desired.clone(); }
  camSmooth.lerp(desired, Math.min(1, dt*4));
  cam.position.copy(camSmooth);
  if(camShakeT>0){
    camShakeT -= dt;
    const f = camShakeT>0 ? camShakeMag*(camShakeT) : 0;
    cam.position.x += (Math.random()*2-1)*f;
    cam.position.y += (Math.random()*2-1)*f;
  }
  cam.lookAt(_jv.x+4, 1.3, _jv.z);
}

// ---------- main loop ----------
document.getElementById('loading').style.display='none';
resetServe();
state.phase='lobby'; hint.style.opacity='0';
let last = performance.now();
function animate(now){
  requestAnimationFrame(animate);
  const dt = Math.min(0.033, (now-last)/1000); last = now;

  const frozen = (state.phase==='point' || state.phase==='matchover' || state.phase==='replay' || state.phase==='lobby');

  // joystick -> jay velocity (momentum). joystick up (negative screen y) = move toward net (increase x)
  const ax = frozen?0:-joyVec.y*sensitivity, az = frozen?0:joyVec.x*sensitivity;
  const mag = Math.min(1, Math.hypot(ax,az));
  if(mag>0.05){
    jayVel.x += (ax*MAX_SPEED - jayVel.x) * Math.min(1, ACCEL*dt);
    jayVel.z += (az*MAX_SPEED - jayVel.z) * Math.min(1, ACCEL*dt);
  } else {
    const decel = Math.min(1, FRICTION*dt);
    jayVel.x *= (1-decel); jayVel.z *= (1-decel);
  }
  if(!frozen){
    jayP.x += jayVel.x*dt; jayP.z += jayVel.z*dt;
    jayP.x = Math.max(-HALF_X+0.4, Math.min(-0.4, jayP.x));
    jayP.z = Math.max(-HALF_Z+0.4, Math.min(HALF_Z-0.4, jayP.z));
  }
  jay.position.set(jayP.x, jumpY(jayJump, dt), jayP.z);
  const nowMs = performance.now();
  idleBreathT += dt;
  const jaySpeedFrac = Math.min(1, Math.hypot(jayVel.x,jayVel.z)/MAX_SPEED);
  if(mag>0.05) jay.rotation.y = Math.atan2(jayVel.z, jayVel.x) - PI/2;
  if(nowMs < poseFor(jay).holdUntil){
    tickPose(jay, dt); // an action (serve/hit/dive) is mid-blend — let it play out
  } else {
    jayWalkPhase += jaySpeedFrac*dt*9;
    const arr = cyclePose(P.ready, jayWalkPhase, jaySpeedFrac, idleBreathT);
    jay.pose(arr, mag>0.05?.18:0);
    const s = poseFor(jay); s.cur = arr; s.pitch = mag>0.05?.18:0; s.t = 1;
  }

  if(diving>0) diving-=dt;
  if(diveCooldown>0){ diveCooldown-=dt; diveBtn.style.opacity = diveCooldown>0?0.5:1; }

  // bot AI — anticipates where the ball will land instead of just chasing its current spot,
  // with a per-difficulty reaction/aim error so it doesn't feel like a perfect tracking robot
  const diffCfg = DIFF[difficulty];
  const botSpeed = diffCfg.speed;
  botAimErrT -= dt;
  if(botAimErrT<=0){ botAimErrT = 0.35+Math.random()*0.4; botAimErr = (Math.random()*2-1)*diffCfg.err*HALF_Z*0.6; }
  if(!frozen && ballPos.x > 0.5){
    let predictedZ = ballPos.z;
    if(ballVel.x > 0.1){
      const timeToLine = (botP.x - ballPos.x) / ballVel.x;
      if(timeToLine > 0 && timeToLine < 1.6) predictedZ = ballPos.z + ballVel.z*timeToLine;
    }
    const blendedZ = ballPos.z + (predictedZ-ballPos.z)*diffCfg.anticip + botAimErr*(1-diffCfg.anticip*0.6);
    const targetZ = Math.max(-HALF_Z+0.4, Math.min(HALF_Z-0.4, blendedZ));
    const dz = targetZ-botP.z;
    botVel.z += (Math.sign(dz)*botSpeed*Math.min(1,Math.abs(dz)) - botVel.z)*Math.min(1,10*dt);
    botP.z += botVel.z*dt; botP.z = Math.max(-HALF_Z+0.4, Math.min(HALF_Z-0.4, botP.z));
  } else { botVel.z *= (1-Math.min(1,8*dt)); if(!frozen) botP.z += botVel.z*dt; }
  botChar.position.set(botP.x, jumpY(botJump, dt), botP.z);
  botChar.rotation.y = -PI/2;
  const botSpeedFrac = Math.min(1, Math.abs(botVel.z)/botSpeed);
  if(nowMs < poseFor(botChar).holdUntil){
    tickPose(botChar, dt);
  } else {
    botWalkPhase += botSpeedFrac*dt*9;
    const arrB = cyclePose(P.ready, botWalkPhase, botSpeedFrac, idleBreathT+1.7);
    botChar.pose(arrB, 0);
    const sb = poseFor(botChar); sb.cur = arrB; sb.pitch = 0; sb.t = 1;
  }

  // ball physics
  if(state.phase==='rally'){
    ballVel.y += GRAVITY*dt;
    ballPos.x += ballVel.x*dt; ballPos.y += ballVel.y*dt; ballPos.z += ballVel.z*dt;

    if(state.lastHitBy!=='bot' && ballPos.x>0.5){
      const d = Math.hypot(ballPos.x-botP.x, ballPos.z-botP.z);
      if(d<DIFF[difficulty].reach && ballPos.y<2.4 && ballPos.y>0.3) tryHit('bot');
    }

    if(ballPos.y<=0.12){
      SFX.bounce();
      startReplay(ballPos.x<0?'b':'a', ballPos.x<0?('POINT! '+oppName):'POINT! GOVIND PARK');
    } else if(Math.abs(ballPos.x) < 0.15 && ballPos.y < NET_H){
      const wentToBotSide = ballVel.x>0;
      SFX.net();
      startReplay(wentToBotSide?'b':'a', wentToBotSide?('NET! POINT '+oppName):'NET! POINT GOVIND PARK');
    }
  } else if(state.phase==='replay'){
    const sdt = dt*0.3;
    ballVel.y += GRAVITY*sdt;
    ballPos.x += ballVel.x*sdt; ballPos.y += ballVel.y*sdt; ballPos.z += ballVel.z*sdt;
    if(ballPos.y<0.06){ ballPos.y=0.06; ballVel.set(0,0,0); }
    state.replayT -= dt;
    if(state.replayT<=0) awardPoint(state.replaySide, state.replayLabel);
  } else if(state.phase==='serve-ready'){
    ballPos.set(jayP.x+0.4, 1.3, jayP.z);
  }
  ball.position.copy(ballPos);
  const ballMoving = (state.phase==='rally' || state.phase==='replay');
  if(ballMoving){
    const spin = Math.hypot(ballVel.x,ballVel.z)*dt*2.2;
    ball.rotation.x += spin; ball.rotation.z -= ballVel.x*dt*1.6;
  }
  updateTrail(ballMoving);

  if(state.phase==='rally'){
    const dist = Math.hypot(ballPos.x-jayP.x, ballPos.z-jayP.z);
    actionBtn.textContent = dist<1.8 ? touchLabel(state.jayTouches+1) : 'MOVE';
  } else if(state.phase==='serve-ready'){
    actionBtn.textContent = state.charging ? 'HOLD...' : 'SERVE';
  }

  if(state.bannerT>0){ state.bannerT-=dt; if(state.bannerT<=0) banner.style.opacity='0'; }

  updateCamera(dt);
  RN.render(scene, cam);
}
function resize(){ RN.setSize(innerWidth, innerHeight); cam.aspect = innerWidth/innerHeight; cam.updateProjectionMatrix(); }
window.addEventListener('resize', resize); resize();
requestAnimationFrame(animate);
})();
