#!/usr/bin/env python3
"""Chhota update: purani APK + ye patch = nayi APK, byte-byte wahi. Padhne wala: Delta.java.

APK ek zip hai. Jo andar ki files badli nahi, unke byte purani APK se uthaye jaate hain; sirf baaki patch me jaata hai.
"""
import gzip, struct, sys, zipfile

MAGIC = 0x4A4B5031


def raw(path):
    """Har file ke dabe hue byte kahan hain: (start, size)."""
    out = []
    with zipfile.ZipFile(path) as z, open(path, "rb") as f:
        for i in z.infolist():
            f.seek(i.header_offset + 26)
            n, m = struct.unpack("<HH", f.read(4))
            out.append((i.header_offset + 30 + n + m, i.compress_size, (i.CRC, i.compress_size, i.compress_type)))
    return out


def make(old, new):
    a, b = open(old, "rb").read(), open(new, "rb").read()
    have = {}
    for at, size, key in raw(old):
        have.setdefault(key, at)
    ops, done = [], 0
    for at, size, key in sorted(raw(new)):
        src = have.get(key)
        if at + size <= done:  # pehle wale tukde me aa gaya; iske bina badi APK me ghanto lagte hain
            continue
        if size < 64 or src is None or a[src:src + size] != b[at:at + size]:
            continue
        end = at + size
        while at > done and src > 0 and a[src - 1] == b[at - 1]:  # header bhi aksar wahi hota hai
            at, src = at - 1, src - 1
        while end + 65536 <= len(b) and a[src + end - at:src + end - at + 65536] == b[end:end + 65536]:
            end += 65536
        while end < len(b) and src + end - at < len(a) and a[src + end - at] == b[end]:
            end += 1
        if end <= done:
            continue
        if at < done:
            src, at = src + done - at, done
        if at > done:
            ops.append((2, None, done, at))
        if ops and ops[-1][0] == 1 and ops[-1][1] + ops[-1][3] - ops[-1][2] == src:
            ops[-1] = (1, ops[-1][1], ops[-1][2], end)
        else:
            ops.append((1, src, at, end))
        done = end
    if done < len(b):
        ops.append((2, None, done, len(b)))
    out = bytearray(struct.pack(">I", MAGIC))
    for op, src, s, e in ops:
        out += struct.pack(">Bqq", 1, src, e - s) if op == 1 else struct.pack(">Bq", 2, e - s) + b[s:e]
    out += b"\0"
    return gzip.compress(bytes(out), 9, mtime=0)


def apply(old, patch):
    a, p, at, out = open(old, "rb").read(), gzip.decompress(patch), 4, bytearray()
    assert struct.unpack(">I", p[:4])[0] == MAGIC
    while p[at]:
        if p[at] == 1:
            src, n = struct.unpack(">qq", p[at + 1:at + 17])
            out += a[src:src + n]
            at += 17
        else:
            n, = struct.unpack(">q", p[at + 1:at + 9])
            out += p[at + 9:at + 9 + n]
            at += 9 + n
    return bytes(out)


if __name__ == "__main__":
    old, new, to = sys.argv[1:]
    d = make(old, new)
    assert apply(old, d) == open(new, "rb").read()
    open(to, "wb").write(d)
    print(len(d))
