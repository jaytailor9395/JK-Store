#!/usr/bin/env python3
"""JK Volleyball sponsors: add, remove, or set the contact link. Used by the workflow "JK Volleyball sponsor"; also runs by hand.
   vb_sponsor.py add --name X [--gu --hi --en --c1 --c2 --link --from --to --img] | remove --name X | contact --link https://..."""
import argparse, json, re, sys, datetime, pathlib
D = pathlib.Path(__file__).resolve().parent.parent / "store/com.jk.volleyball"; F = D / "sponsors.json"
def die(t): sys.exit("::error::" + t)
def day(s, name):
    if s == "": return ""
    try: return datetime.date.fromisoformat(s).isoformat()
    except ValueError: die(f"{name}: taarikh 2027-01-31 jevi lakho")
def link(s):
    if s and not re.fullmatch(r"https://[^\s\"'<>]{4,300}", s): die("link https:// thi sharu thavi joie")
    return s
def color(s, d):
    s = (s or d).lstrip("#").lower()
    if not re.fullmatch(r"[0-9a-f]{6}", s): die("rang 0e7c86 jevo lakho (6 akshar)")
    return s
def main():
    p = argparse.ArgumentParser(); p.add_argument("do", choices=["add", "remove", "contact"])
    for k in "name gu hi en c1 c2 link from to img".split(): p.add_argument("--" + k, default="", dest=k if k != "from" else "frm")
    a = p.parse_args(); J = json.loads(F.read_text("utf-8"))
    n = " ".join(a.name.split())[:28]
    if a.do == "contact": J["contact"] = {"link": link(a.link.strip())}
    else:
        if not n: die("sponsor nu naam lakho")
        J["list"] = [x for x in J["list"] if x["name"].lower() != n.lower()]
        if a.do == "add":
            if len(J["list"]) >= 6: die("ek sathe 6 sponsor sudhi. Pehla ek kadho")
            img = a.img.strip()
            if img:
                img = pathlib.Path(img).name
                q = D / "sponsors" / img
                if not re.fullmatch(r"[\w-]+\.(png|jpg|jpeg|webp)", img) or not q.exists(): die(f"photo store/com.jk.volleyball/sponsors/{img} malto nathi")
                if q.stat().st_size > 1_500_000: die("photo 1.5 MB thi nano rakho")
            f, t = day(a.frm.strip(), "from"), day(a.to.strip(), "to")
            if f and t and f > t: die("chhelli taarikh pehli thi vaheli che")
            e = {"name": n, "gu": a.gu.strip()[:44], "hi": a.hi.strip()[:44], "en": a.en.strip()[:44], "line": (a.gu or a.hi or a.en).strip()[:44], "c1": color(a.c1, "0e7c86"), "c2": color(a.c2, "f5a524"), "link": link(a.link.strip())}
            for k in ("gu", "hi", "en"): e[k] = e[k] or e["line"]
            if img: e["img"] = img
            if f: e["from"] = f
            if t: e["to"] = t
            J["list"].append(e)
    F.write_text(json.dumps(J, ensure_ascii=False, indent=1) + "\n", "utf-8"); print("sponsors:", [x["name"] for x in J["list"]], "| contact:", J["contact"].get("link", ""))
main()
