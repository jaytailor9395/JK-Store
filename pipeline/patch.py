#!/usr/bin/env python3
"""Makes one JK Volleyball patch ready for the store.
patch.py CODE N in.pck key.pem outdir notes.json   (notes: {"v":"0.5.0","gu":[..],"hi":[..],"en":[..]})
Writes outdir/CODE-N.pck, outdir/CODE.json (signed) and prints the line for history.json. A patch always holds everything since that version, so only the newest is needed."""
import base64, datetime, hashlib, json, os, shutil, subprocess, sys, zoneinfo
code, n, src, key, out, notes = sys.argv[1:7]
code, n = int(code), int(n)
notes = json.load(open(notes, encoding="utf-8"))
os.makedirs(out, exist_ok=True)
name = f"{code}-{n}.pck"
old = os.path.join(out, f"{code}.json")
if os.path.exists(old) and json.loads(json.load(open(old, encoding="utf-8"))["data"])["n"] >= n:
    sys.exit(f"patch {n} already there")
if os.path.getsize(src) > 40 << 20:
    sys.exit("too big for a patch (over 40 MB): make a new version")
shutil.copyfile(src, os.path.join(out, name))
day = datetime.datetime.now(zoneinfo.ZoneInfo("Asia/Kolkata")).strftime("%Y-%m-%d")
note = {k: notes.get(k, []) for k in ("gu", "hi", "en")}
data = json.dumps({"app": "com.jk.volleyball", "for": code, "n": n, "file": name, "size": os.path.getsize(src), "sha256": hashlib.sha256(open(src, "rb").read()).hexdigest(), "date": day, "note": note}, ensure_ascii=False, separators=(",", ":"))
sig = subprocess.run(["openssl", "dgst", "-sha256", "-sign", key], input=data.encode(), stdout=subprocess.PIPE, check=True).stdout
json.dump({"data": data, "sig": base64.b64encode(sig).decode()}, open(old, "w", encoding="utf-8"), ensure_ascii=False)
for f in os.listdir(out):  # the ones before are of no use any more
    if f.startswith(f"{code}-") and f.endswith(".pck") and f != name:
        os.remove(os.path.join(out, f))
print(json.dumps({"v": notes["v"], "code": code, "n": n, "date": day, **note}, ensure_ascii=False))
