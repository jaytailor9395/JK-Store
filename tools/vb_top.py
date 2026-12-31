#!/usr/bin/env python3
"""JK Volleyball ni duniya ni yaadi (worldwide leaderboard).

Phone potani sahi kareli chitthi (naam, rank, level, aa athvadiya na XP) mafat na public MQTT broker par rakhe che.
Aa file dar kalake badhi chitthi bhegi kare, tapase ane ek nani list banave: branch "live" par volleyball/top.json.
Potano server nathi. Naam sivay kai angat nathi: phone number, email ke jagya game moklati j nathi.

vb_top.py juni.json navi.json [host:port[:plain] ...]
"""
import base64, hashlib, json, os, re, socket, ssl, struct, sys, time

HOSTS = ["broker.hivemq.com:8883", "test.mosquitto.org:8886"]  # emqx chitthi rakhtu nathi, etle nathi
TOPIC = "jkvb1/top/+"
KEEP_DAYS, MAX, SHOW = 90, 3000, 200
IST = 19800
# naam ma aa shabdo hoy to e naam nathi dekhatu, "Player" dekhay che
BAD = "fuck|shit|bitch|dick|cock|pussy|porn|sex|nude|rape|nazi|hitler|cunt|slut|whore|chut|chod|lund|loda|lode|lavd|gandu|bhosd|madar|behen ?ch|randi|bhadv|bhadw|chinal|gaand|harami|kutti|ચુત|ચોદ|લંડ|લોડ|લવડ|ગાંડ|ભોસ|રંડી|ભડવ|चूत|चोद|लंड|लौड|लवड|गांड|भोस|रंडी|भड़व"


def packet(kind, body):
    n, out = len(body), bytearray([kind])
    while True:
        d, n = n & 127, n >> 7
        out.append(d | 128 if n else d)
        if not n:
            return bytes(out) + body


def text(s):
    b = s.encode()
    return struct.pack(">H", len(b)) + b


class Mqtt:
    def __init__(self, where, wait=15):
        host, port, *plain = where.split(":")
        s = socket.create_connection((host, int(port)), wait)
        self.s = s if plain else ssl.create_default_context().wrap_socket(s, server_hostname=host)
        self.buf = b""
        self.s.sendall(packet(0x10, text("MQTT") + bytes([4, 2, 0, 60]) + text("jkvbtop" + os.urandom(6).hex())))
        k, b = self.read(wait)
        if k >> 4 != 2 or b[1]:
            raise OSError("broker e na padi")

    def read(self, wait):
        """Ek packet; samay ma na ave to None."""
        end = time.time() + wait
        while True:
            n = shift = 0
            k = 1
            while k < len(self.buf):
                n |= (self.buf[k] & 127) << shift
                shift += 7
                k += 1
                if self.buf[k - 1] < 128:
                    if len(self.buf) >= k + n:
                        out = self.buf[0], self.buf[k:k + n]
                        self.buf = self.buf[k + n:]
                        return out
                    break
            left = end - time.time()
            if left <= 0:
                return None
            self.s.settimeout(left)
            try:
                d = self.s.recv(65536)
            except (TimeoutError, socket.timeout):
                return None
            if not d:
                raise OSError("connection band")
            self.buf += d

    def gather(self, topic, quiet=6, most=60, cap=20000):
        """Rakheli badhi chitthi: {topic: bytes}"""
        self.s.sendall(packet(0x82, b"\0\1" + text(topic) + b"\0"))
        out, end = {}, time.time() + most
        while time.time() < end and len(out) < cap:
            x = self.read(quiet)
            if x is None:
                break
            if x[0] >> 4 == 3:
                n = struct.unpack(">H", x[1][:2])[0]
                if len(x[1]) - n < 6000:
                    out[x[1][2:2 + n].decode("utf-8", "replace")] = x[1][2 + n:]
        return out

    def keep(self, topic, data):
        self.s.sendall(packet(0x31, text(topic) + data))

    def close(self):
        try:
            self.s.sendall(b"\xe0\x00")
            self.s.close()
        except OSError:
            pass


def clean(name):
    name = re.sub(r"[^\w\u0a80-\u0aff\u0900-\u097f .-]", "", str(name)).strip()[:14]
    flat = re.sub(r"[\s_.-]", "", name.lower()).translate(str.maketrans("013457@$", "oieasta" + "s"))
    if len(name) < 2 or re.search(BAD.replace(" ?", ""), flat) or re.search(r"\d{6,}", flat):
        return ""
    return name


def number(d, k, top):
    v = d.get(k, 0)
    if isinstance(v, bool) or not isinstance(v, (int, float)) or not 0 <= v <= top:
        raise ValueError(k)
    return int(v)


def check(uid, raw, now, was):
    """Ek chitthi sachi che? Potani chavi thi sahi, ane aankda game na niyam ma shakya. Khoti hoy to ValueError."""
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import padding
    o = json.loads(raw)
    if hashlib.sha256(o["k"].encode()).hexdigest()[:16] != uid:
        raise ValueError("naam ane chavi alag")
    key = serialization.load_pem_public_key(o["k"].encode())
    key.verify(base64.b64decode(o["s"]), o["d"].encode(), padding.PKCS1v15(), hashes.SHA256())
    d = json.loads(o["d"])
    at = number(d, "at", now + 7200)
    if d.get("del"):
        return {"del": at}
    if at < now - KEEP_DAYS * 86400:
        raise ValueError("juni")
    m, w = number(d, "m", 200000), number(d, "w", 200000)
    rp, xp, wx = number(d, "rp", 2_000_000), number(d, "xp", 50_000_000), number(d, "wx", 100_000)
    if w > m or rp > 40 * w + 2200 or xp > 2600 * m + 40000 or wx > xp + 1:
        raise ValueError("aankda shakya nathi")
    if was and at > was["at"]:  # ek match ochha ma ochhi be minute
        if m - was["m"] > (at - was["at"]) / 100 + 60:
            raise ValueError("etli match etla samay ma shakya nathi")
    if was and at < was["at"]:
        raise ValueError("juni nakal")
    tag = re.fullmatch(r"[0-9a-f]{12}", str(d.get("c", "")))
    return {"at": at, "n": clean(d.get("n")) or "Player", "rp": rp, "xp": xp, "m": m, "w": w, "wx": wx, "wk": str(d.get("wk", ""))[:6],
            "c": d["c"] if tag else "", "cn": clean(d.get("cn", "")) if tag else ""}


def level(xp):
    return int((1 + (1 + xp / 15) ** .5) / 2)


def merge(old, letters, now):
    """old = pichhlo top.json. Nava upar, kadhi nakhela bahar."""
    seen = {k: dict(zip(("at", "n", "rp", "xp", "m", "w", "wx", "wk", "c", "cn"), v)) for k, v in old.get("all", {}).items()}
    good = bad = 0
    for topic, raw in letters:
        uid = topic.rsplit("/", 1)[-1]
        if not re.fullmatch(r"[0-9a-f]{16}", uid) or not raw:
            continue
        try:
            x = check(uid, raw, now, seen.get(uid))
        except Exception as e:  # koi pan khoti chitthi baki ni na roke
            bad += 1
            if bad < 6:
                print("nathi lidhi:", uid, type(e).__name__, e)
            continue
        good += 1
        if "del" in x:
            if uid in seen and x["del"] >= seen[uid]["at"]:
                del seen[uid]
            continue
        seen[uid] = x
    seen = {k: v for k, v in seen.items() if v["at"] > now - KEEP_DAYS * 86400}
    try:  # malik koi ne kadhva mage to
        block = set(json.load(open(os.path.join(os.path.dirname(__file__), "..", "store", "com.jk.volleyball", "top-block.json"), encoding="utf-8")))
    except (OSError, ValueError):
        block = set()
    seen = {k: v for k, v in seen.items() if k not in block}
    rank = sorted(seen, key=lambda k: (-seen[k]["rp"], -seen[k]["xp"], k))[:MAX]
    wk = str(int(((now + IST) / 86400 + 3) / 7))
    week = sorted((k for k in rank if seen[k]["wk"] == wk and seen[k]["wx"] > 0), key=lambda k: (-seen[k]["wx"], k))
    clans = {}
    for k in week:
        v = seen[k]
        if v["c"]:
            c = clans.setdefault(v["c"], {"n": {}, "x": 0, "k": 0})
            c["n"][v["cn"] or "Clan"] = c["n"].get(v["cn"] or "Clan", 0) + 1
            c["x"] += v["wx"]
            c["k"] += 1
    row = lambda k, v: [k, v["n"], v["rp"], level(v["xp"]), v["wx"] if v["wk"] == wk else 0, v["cn"]]
    return {"at": int(now), "week": wk, "count": len(rank), "top": [row(k, seen[k]) for k in rank[:SHOW]], "best": [row(k, seen[k]) for k in week[:SHOW]],
            "clans": sorted(([c, max(v["n"], key=v["n"].get), v["x"], v["k"]] for c, v in clans.items()), key=lambda v: -v[2])[:100],
            "all": {k: [seen[k][f] for f in ("at", "n", "rp", "xp", "m", "w", "wx", "wk", "c", "cn")] for k in rank}}, good, bad


if __name__ == "__main__":
    src, dst, *hosts = sys.argv[1:]
    try:
        old = json.load(open(src, encoding="utf-8"))
    except (OSError, ValueError):
        old = {}
    letters, up = [], 0
    for h in hosts or HOSTS:
        try:
            q = Mqtt(h)
            got = q.gather(TOPIC)
            old_probe = q.gather("jkvb1/probe", 3, 5).get("jkvb1/probe", b"")  # broker chitthi ketlo samay rakhe che e mapva
            if old_probe.isdigit():
                print(f"  {h}: rakheli chitthi {(time.time() - int(old_probe)) / 3600:.1f} kalak juni")
            else:
                q.keep("jkvb1/probe", str(int(time.time())).encode())
                time.sleep(1)
            q.close()
            up += 1
            letters += got.items()
            print(h, len(got), "chitthi")
        except OSError as e:
            print(f"::warning::{h}: {e}")
    if not up:
        sys.exit("ek pan broker na malyu, juni yaadi rahese")
    new, good, bad = merge(old, letters, time.time())
    json.dump(new, open(dst, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print(f"{new['count']} khelaadi, {len(new['clans'])} clan; sachi {good}, khoti {bad}")
