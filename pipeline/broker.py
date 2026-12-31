import asyncio,websockets,sys
subs={}  # topic -> set(ws)
async def h(ws):
    buf=b''
    try:
        async for m in ws:
            buf+=m
            while len(buf)>=2:
                n=0;s=0;k=1
                while True:
                    if k>=len(buf): break
                    n|=(buf[k]&127)<<s;s+=7;k+=1
                    if buf[k-1]<128: break
                if len(buf)<k+n: break
                t=buf[0]>>4;b=buf[k:k+n];buf=buf[k+n:]
                if t==1: await ws.send(b'\x20\x02\x00\x00')
                elif t==8:
                    L=b[2]<<8|b[3]; tp=b[4:4+L].decode(); subs.setdefault(tp,set()).add(ws); await ws.send(bytes([0x90,3,b[0],b[1],0]))
                elif t==3:
                    L=b[0]<<8|b[1]; tp=b[2:2+L].decode(); r=bytearray([0x30]); q=len(b)
                    while True:
                        d=q&127;q>>=7;r.append(d|128 if q else d)
                        if not q: break
                    for w in list(subs.get(tp,())):
                        try: await w.send(bytes(r)+b)
                        except Exception: subs[tp].discard(w)
                elif t==12: await ws.send(b'\xd0\x00')
    except Exception as e: pass
async def main():
    async with websockets.serve(h,'127.0.0.1',9001,subprotocols=['mqtt'],max_size=1<<20): await asyncio.Future()
asyncio.run(main())
