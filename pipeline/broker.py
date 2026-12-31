# Small MQTT broker for tests: WebSocket on 9001, plain TCP on 9002; keeps retained messages; understands '+'
import asyncio,websockets,re
subs=[]; keep={}
def pk(h,b):
    r=bytearray([h]); q=len(b)
    while True:
        d=q&127; q>>=7; r.append(d|128 if q else d)
        if not q: break
    return bytes(r)+b
def match(f,t): return re.fullmatch('/'.join('[^/]+' if x=='+' else re.escape(x) for x in f.split('/')),t) is not None
async def feed(st,data,send):
    st['b']+=data; buf=st['b']
    while len(buf)>=2:
        n=0;s=0;k=1;ok=False
        while k<len(buf):
            n|=(buf[k]&127)<<s;s+=7;k+=1
            if buf[k-1]<128: ok=True; break
        if not ok or len(buf)<k+n: break
        h=buf[0];t=h>>4;b=buf[k:k+n];buf=buf[k+n:]
        if t==1: await send(b'\x20\x02\x00\x00')
        elif t==8:
            q=2; fs=[]
            while q<len(b): L=b[q]<<8|b[q+1]; fs.append(b[q+2:q+2+L].decode()); q+=3+L
            subs.extend((f,send) for f in fs); await send(bytes([0x90,2+len(fs),b[0],b[1]]+[0]*len(fs)))
            for tp,m in list(keep.items()):
                if any(match(f,tp) for f in fs): await send(pk(0x31,m))
        elif t==10:
            L=b[2]<<8|b[3]; f=b[4:4+L].decode(); subs[:]=[x for x in subs if not (x[0]==f and x[1] is send)]
        elif t==3:
            L=b[0]<<8|b[1]; tp=b[2:2+L].decode()
            if h&1:
                if len(b)>2+L: keep[tp]=b
                else: keep.pop(tp,None)
            for x in list(subs):
                if match(x[0],tp):
                    try: await x[1](pk(0x30,b))
                    except Exception: subs.remove(x)
        elif t==12: await send(b'\xd0\x00')
    st['b']=buf
async def ws(w):
    st={'b':b''}
    async def send(d): await w.send(d)
    try:
        async for m in w: await feed(st,m,send)
    except Exception: pass
    subs[:]=[x for x in subs if x[1] is not send]
async def tcp(r,w):
    st={'b':b''}
    async def send(d): w.write(d); await w.drain()
    try:
        while True:
            m=await r.read(65536)
            if not m: break
            await feed(st,m,send)
    except Exception: pass
    subs[:]=[x for x in subs if x[1] is not send]
async def main():
    async with websockets.serve(ws,'127.0.0.1',9001,subprotocols=['mqtt'],max_size=1<<20): await asyncio.start_server(tcp,'127.0.0.1',9002); await asyncio.Future()
asyncio.run(main())
