// a second player: joins the room shown on the emulator through the real public servers
const mqtt=require('mqtt'),code=process.argv[2],B=['wss://broker.emqx.io:8084/mqtt','wss://broker.hivemq.com:8884/mqtt'];let n=0;
B.forEach(u=>{const c=mqtt.connect(u,{connectTimeout:9000,reconnectPeriod:0});c.on('error',e=>console.log('SERVER',u,'error',e.message));c.on('connect',()=>{console.log('SERVER',u,'connected');
 const top='jkludo/v1/'+(code||'000001');c.subscribe(top+'/h',()=>{const say=()=>c.publish(top+'/c',JSON.stringify({id:'t'+Date.now()+Math.random(),f:'emutest',t:'join',name:'Mitesh'}));say();setInterval(say,2500)});
 c.on('message',(t,m)=>{const x=JSON.parse(m);if(!n++||x.slots&&x.slots.some(s=>s.name==='Mitesh')&&n<9){console.log('ROOM ANSWER via',u,JSON.stringify(x).slice(0,300));if(x.slots&&x.slots.some(s=>s.name==='Mitesh'))n=99}})})});
setTimeout(()=>process.exit(),20000);
