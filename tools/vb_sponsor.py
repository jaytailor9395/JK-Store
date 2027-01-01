#!/usr/bin/env python3
"""JK Volleyball sponsors: add, remove, or set the contact link. Used by the workflow "JK Volleyball sponsor"; also runs by hand.
   vb_sponsor.py add --name X [--gu --hi --en --off --ph --look "phone rays wipe" --code JKAD|... --c1 --c2 --link --from --to --img --at "gate wall:2"] | remove --name X | contact --link https://..."""
import argparse, json, re, sys, datetime, pathlib
D = pathlib.Path(__file__).resolve().parent.parent / "store/com.jk.volleyball"; F = D / "sponsors.json"
def die(t): sys.exit("::error::" + t)
def day(s, name):  # 2027-01-31, ke samay sathe 2027-01-31T10:00 (India)
    if s == "": return ""
    try:
        if "T" in s: return datetime.datetime.strptime(s, "%Y-%m-%dT%H:%M").strftime("%Y-%m-%dT%H:%M")
        return datetime.date.fromisoformat(s).isoformat()
    except ValueError: die(f"{name}: taarikh 2027-01-31 ke 2027-01-31T10:00 jevi lakho")
PLACES = {"wall": 6, "ring": 15, "floor": 4, "led": 3, "hand": 4, "flag": 1, "ump": 1, "gate": 2, "start": 1, "break": 1, "replay": 1, "result": 1}  # game ni 12 jagya (src/ads.gd WHERE), ane darek ma ketla board
def places(s):  # "gate wall:2" -> ["wall:2", "gate"]; badhi 12 akhi hoy to None (list ma lakhvani jarur nathi)
    P = {}
    for w in re.split(r"[\s,]+", s.lower().strip()):
        if not w: continue
        if w in ("all", "badhi"): return None
        k, _, n = w.partition(":")
        if k not in PLACES or n and not n.isdigit() or n == "0": die(f"jagya ma '{w}' samjayu nahi. Jagya: {' '.join(PLACES)}, ke wall:2")
        P[k] = max(P.get(k, 0), min(int(n or 99), PLACES[k]))
    if not P: die("ochha ma ochhi ek jagya joie")
    L = [k if P[k] >= PLACES[k] else f"{k}:{P[k]}" for k in PLACES if k in P]
    return None if L == list(PLACES) else L
SIGNS = "star shop phone tower food tea shirt book plus cut wheel gem gym home party tool".split(); STYLES = "band rays card bold".split(); WAYS = "slide roll flip fade wipe open tiles".split()
def design(a):  # game na "Code copy" vala code mathi, ane "phone rays wipe" jeva shabdo mathi
    if a.code.strip():
        q = a.code.strip().split("|")
        if q[0] != "JKAD" or len(q) != 10: die("code adhuro che: game ma 'Code copy' dabavi ne akho code nakho")
        for k, v in zip("name gu off ph ic st c1 c2 tr".split(), q[1:]):
            if not getattr(a, k): setattr(a, k, v.strip())
    for w in a.look.lower().split():
        if w in SIGNS: a.ic = w
        elif w in STYLES: a.st = w
        elif w in WAYS: a.tr = w
        else: die(f"design ma '{w}' nathi. Nishan: {' '.join(SIGNS)} | design: {' '.join(STYLES)} | badlav: {' '.join(WAYS)}")
    for k, K in (("ic", SIGNS), ("st", STYLES), ("tr", WAYS)):
        if getattr(a, k) and getattr(a, k) not in K: die(f"code ma {getattr(a, k)} samjayu nahi")
def link(s):
    if s and not re.fullmatch(r"https://[^\s\"'<>]{4,300}", s): die("link https:// thi sharu thavi joie")
    return s
def color(s, d):
    s = (s or d).lstrip("#").lower()
    if not re.fullmatch(r"[0-9a-f]{6}", s): die("rang 0e7c86 jevo lakho (6 akshar)")
    return s
def main():
    p = argparse.ArgumentParser(); p.add_argument("do", choices=["add", "remove", "contact"])
    for k in "name gu hi en c1 c2 link from to img code look off ph ic st tr at".split(): p.add_argument("--" + k, default="", dest=k if k != "from" else "frm")
    a = p.parse_args(); J = json.loads(F.read_text("utf-8"))
    if a.do == "add": design(a)
    n = " ".join(a.name.split())[:28]
    if a.do == "contact": J["contact"] = {"link": link(a.link.strip())}
    else:
        if not n: die("sponsor nu naam lakho")
        old = next((x for x in J["list"] if x["name"].lower() == n.lower()), {})
        J["list"] = [x for x in J["list"] if x["name"].lower() != n.lower()]
        if a.do == "add":
            t = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=5, minutes=30)).strftime("%Y-%m-%dT%H:%M")
            while len(J["list"]) >= 6:  # jagya na hoy to pehla puro thayelo nikle
                q = next((x for x in J["list"] if x.get("to") and (x["to"] if "T" in x["to"] else x["to"] + "T23:59") < t), None)
                if q is None: die("ek sathe 6 sponsor sudhi. Pehla ek kadho")
                J["list"].remove(q)
            img = a.img.strip()
            if img:
                img = pathlib.Path(img).name
                q = D / "sponsors" / img
                if not re.fullmatch(r"[\w-]+\.(png|jpg|jpeg|webp)", img) or not q.exists(): die(f"photo store/com.jk.volleyball/sponsors/{img} malto nathi")
                if q.stat().st_size > 1_500_000: die("photo 1.5 MB thi nano rakho")
            f, t = day(a.frm.strip(), "from"), day(a.to.strip(), "to")
            if f and t and f[:10] > t[:10]: die("chhelli taarikh pehli thi vaheli che")
            e = {"name": n, "gu": a.gu.strip()[:44], "hi": a.hi.strip()[:44], "en": a.en.strip()[:44], "line": (a.gu or a.hi or a.en).strip()[:44], "c1": color(a.c1, "0e7c86"), "c2": color(a.c2, "f5a524"), "link": link(a.link.strip())}
            for k in ("gu", "hi", "en"): e[k] = e[k] or e["line"]
            for k, z in (("off", 14), ("ph", 14), ("ic", 9), ("st", 9), ("tr", 9)):
                if getattr(a, k).strip(): e[k] = getattr(a, k).strip()[:z]
            if img: e["img"] = img
            if f: e["from"] = f
            if t: e["to"] = t
            at = places(a.at) if a.at.strip() else old.get("at")  # kai na lakho to pehla jevi jagya, navo hoy to badhi
            if at: e["at"] = at
            J["list"].append(e)
    F.write_text(json.dumps(J, ensure_ascii=False, indent=1) + "\n", "utf-8"); print("sponsors:", [x["name"] for x in J["list"]], "| contact:", J["contact"].get("link", ""))
if __name__ == "__main__": main()
