#!/usr/bin/env python3
"""Kisi bhi trailer ke aakhir me neeche "JK Store | JK Verified" patti lagata hai (default 1280x720 landscape).
   python3 verified.py trailer.mp4 out.mp4 SECOND [WIDTH] [Y]
   SECOND: patti kab upar aaye; uske baad kam se kam 3 second bache hon.
   WIDTH/Y optional: portrait trailer (phone app) jaisa 720x1280 ho to patti ko WIDTH par scale kari Y par mukva mate (dono ho to j use thay, nahi to native 1280 ane y=520)."""
import os, subprocess, sys
import numpy as np
D = os.path.dirname(os.path.abspath(__file__)); src, out, at = sys.argv[1], sys.argv[2], float(sys.argv[3]); SR = 44100
strip_w = sys.argv[4] if len(sys.argv) > 4 else "iw"
y = sys.argv[5] if len(sys.argv) > 5 else "520"
def note(f, n, g):  # chhoti ghanti, code se bani
    t = np.arange(int(n * SR)) / SR
    return g * np.exp(-t * 5) * np.minimum(1, t / .004) * sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * d) for k, a, d in ((1, 1, 0), (2.01, .4, 4), (3.9, .18, 9)))
a = np.zeros(int(2.2 * SR)); r = np.random.default_rng(3).normal(size=int(.4 * SR)); w = np.convolve(r, np.ones(24) / 24, "same") * np.sin(np.pi * np.linspace(0, 1, len(r))) ** 2
a[:len(w)] += w * .5
for s, f, g in ((.52, 659.3, .16), (.88, 987.8, .2), (1.02, 1318.5, .24)):
    x = note(f, 1.1, g); i = int(s * SR); a[i:i + len(x)] += x
wav = out + ".f32"; np.repeat(a[:, None], 2, 1).astype("<f4").tofile(wav); ms = int(at * 1000); tmp = out + ".tmp.mp4"
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-itsoffset", str(at), "-i", D + "/strip.mov", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", wav, "-filter_complex",
    f"[1:v]scale={strip_w}:-1:out_color_matrix=bt709:out_range=tv,format=yuva420p[s];[0:v][s]overlay=0:{y}:enable='gte(t,{at})':eof_action=repeat,format=yuv420p[v];[2:a]adelay={ms}|{ms}[c];[0:a][c]amix=2:duration=first:normalize=0,alimiter=limit=.75:level=0[a]",
    "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", tmp], check=True)
os.remove(wav); os.replace(tmp, out)
