import json,glob,os,sys
K=["wall","ring","floor","led","hand","flag","ump","gate","start","break","replay","result"]
o={}
for k in K:
    f=f'/tmp/cal/{k}.json'
    if os.path.exists(f): o[k]=[{a:b for a,b in c.items() if a!="n"} for c in json.load(open(f))]
json.dump(o,open(sys.argv[1]+'/places.json','w'),separators=(",",":")); print({k:len(v) for k,v in o.items()},os.path.getsize(sys.argv[1]+'/places.json'))
