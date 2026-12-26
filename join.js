// a second player joins the emulator's room through the real public servers (finds it by the host name EmuJay)
const mqtt=require('mqtt'),B=['wss://broker.emqx.io:8084/mqtt','wss://broker.hivemq.com:8884/mqtt'];let said={};
B.forEach(u=>{const c=mqtt.connect(u,{connectTimeout:9000,reconnectPeriod:0});let t;c.on('error',e=>console.log('SERVER',u,'error',e.message));c.on('connect',()=>{console.log('SERVER',u,'connected');c.subscribe('jkludo/v1/+/h')});
c.on('message',(tp,m)=>{const x=JSON.parse(m);if(!x.slots||x.slots[0].name!==process.argv[2])return;const names=x.slots.map(s=>s.type+':'+(s.name||'')).join(' ');if(said[u]!==names){said[u]=names;console.log('ROOM on',u,names)}
if(!t){t=setInterval(()=>c.publish(tp.replace('/h','/c'),JSON.stringify({id:'t'+u+Date.now(),f:'emutest',t:'join',name:'Mitesh'})),2000)}})});
setTimeout(()=>process.exit(),25000);
