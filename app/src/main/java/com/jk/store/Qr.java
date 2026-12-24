package com.jk.store;

import java.nio.charset.StandardCharsets;

/** Chhota QR banane wala: byte mode, error level M, version 1 se 10. Link ke liye kaafi. */
final class Qr {
    private static final int[] TOTAL = {26, 44, 70, 100, 134, 172, 196, 242, 292, 346}, ECC = {10, 16, 26, 18, 24, 16, 18, 22, 22, 26},
            BLOCKS = {1, 1, 1, 2, 2, 4, 4, 4, 5, 5};
    private static final int[][] ALIGN = {{}, {6, 18}, {6, 22}, {6, 26}, {6, 30}, {6, 34}, {6, 22, 38}, {6, 24, 42}, {6, 26, 46}, {6, 28, 50}};

    private final int n, ver;
    private final boolean[][] on, fixed;

    private Qr(int ver) {
        this.ver = ver;
        n = ver * 4 + 17;
        on = new boolean[n][n];
        fixed = new boolean[n][n];
    }

    /** [y][x]: true = kaala khaana. Text bahut lamba ho to null. */
    static boolean[][] make(String s) {
        byte[] data = s.getBytes(StandardCharsets.UTF_8);
        for (int v = 1; v <= 10; v++) {
            int room = TOTAL[v - 1] - ECC[v - 1] * BLOCKS[v - 1];
            if ((4 + (v < 10 ? 8 : 16) + data.length * 8 + 7) / 8 > room) continue;
            byte[] all = weave(pack(data, v, room), v);
            Qr best = null;
            int low = Integer.MAX_VALUE;
            for (int m = 0; m < 8; m++) {
                Qr q = new Qr(v);
                q.frame();
                q.fill(all);
                q.mask(m);
                q.format(m);
                int p = q.penalty();
                if (p < low) { low = p; best = q; }
            }
            return best.on;
        }
        return null;
    }

    private static byte[] pack(byte[] d, int v, int room) {
        byte[] out = new byte[room];
        int[] at = {0};
        put(out, at, 4, 4);
        put(out, at, d.length, v < 10 ? 8 : 16);
        for (byte b : d) put(out, at, b & 255, 8);
        int end = Math.min(room * 8, at[0] + 4);
        at[0] = (end + 7) / 8 * 8;
        for (int pad = 0xEC; at[0] < room * 8; pad ^= 0xEC ^ 0x11) put(out, at, pad, 8);
        return out;
    }

    private static void put(byte[] out, int[] at, int value, int bits) {
        for (int i = bits - 1; i >= 0; i--, at[0]++) out[at[0] >>> 3] |= (value >>> i & 1) << (7 - (at[0] & 7));
    }

    /** Hisson me baanto, har hisse ka Reed-Solomon jodo, phir aapas me milao. */
    private static byte[] weave(byte[] data, int v) {
        int blocks = BLOCKS[v - 1], ecc = ECC[v - 1], total = TOTAL[v - 1], small = blocks - total % blocks, len = total / blocks - ecc;
        byte[] gen = generator(ecc), out = new byte[total];
        byte[][] d = new byte[blocks][], e = new byte[blocks][];
        for (int i = 0, k = 0; i < blocks; i++) {
            d[i] = java.util.Arrays.copyOfRange(data, k, k + len + (i < small ? 0 : 1));
            k += d[i].length;
            e[i] = remainder(d[i], gen);
        }
        int k = 0;
        for (int i = 0; i <= len; i++) for (int b = 0; b < blocks; b++) if (i < d[b].length) out[k++] = d[b][i];
        for (int i = 0; i < ecc; i++) for (int b = 0; b < blocks; b++) out[k++] = e[b][i];
        return out;
    }

    private static int times(int x, int y) {
        int z = 0;
        for (int i = 7; i >= 0; i--) {
            z = z << 1 ^ (z >>> 7) * 0x11D;
            z ^= (y >>> i & 1) * x;
        }
        return z;
    }

    private static byte[] generator(int degree) {
        byte[] r = new byte[degree];
        r[degree - 1] = 1;
        int root = 1;
        for (int i = 0; i < degree; i++) {
            for (int j = 0; j < degree; j++) {
                r[j] = (byte) times(r[j] & 255, root);
                if (j + 1 < degree) r[j] ^= r[j + 1];
            }
            root = times(root, 2);
        }
        return r;
    }

    private static byte[] remainder(byte[] d, byte[] gen) {
        byte[] r = new byte[gen.length];
        for (byte b : d) {
            int f = (b ^ r[0]) & 255;
            System.arraycopy(r, 1, r, 0, r.length - 1);
            r[r.length - 1] = 0;
            for (int i = 0; i < r.length; i++) r[i] ^= times(gen[i] & 255, f);
        }
        return r;
    }

    private void set(int x, int y, boolean v) { on[y][x] = v; fixed[y][x] = true; }

    private void frame() {
        for (int i = 0; i < n; i++) { set(6, i, i % 2 == 0); set(i, 6, i % 2 == 0); }
        finder(3, 3);
        finder(n - 4, 3);
        finder(3, n - 4);
        int[] a = ALIGN[ver - 1];
        for (int i = 0; i < a.length; i++) for (int j = 0; j < a.length; j++) {
            if (i == 0 && j == 0 || i == 0 && j == a.length - 1 || i == a.length - 1 && j == 0) continue;
            for (int dy = -2; dy <= 2; dy++) for (int dx = -2; dx <= 2; dx++) set(a[i] + dx, a[j] + dy, Math.max(Math.abs(dx), Math.abs(dy)) != 1);
        }
        format(0);
        if (ver < 7) return;
        int r = ver;
        for (int i = 0; i < 12; i++) r = r << 1 ^ (r >>> 11) * 0x1F25;
        int bits = ver << 12 | r;
        for (int i = 0; i < 18; i++) {
            boolean b = (bits >>> i & 1) != 0;
            set(n - 11 + i % 3, i / 3, b);
            set(i / 3, n - 11 + i % 3, b);
        }
    }

    private void finder(int cx, int cy) {
        for (int dy = -4; dy <= 4; dy++) for (int dx = -4; dx <= 4; dx++) {
            int k = Math.max(Math.abs(dx), Math.abs(dy)), x = cx + dx, y = cy + dy;
            if (x >= 0 && x < n && y >= 0 && y < n) set(x, y, k != 2 && k != 4);
        }
    }

    /** Level M ke format bits 0 hote hain. */
    private void format(int mask) {
        int r = mask;
        for (int i = 0; i < 10; i++) r = r << 1 ^ (r >>> 9) * 0x537;
        int b = (mask << 10 | r) ^ 0x5412;
        for (int i = 0; i <= 5; i++) set(8, i, bit(b, i));
        set(8, 7, bit(b, 6));
        set(8, 8, bit(b, 7));
        set(7, 8, bit(b, 8));
        for (int i = 9; i < 15; i++) set(14 - i, 8, bit(b, i));
        for (int i = 0; i < 8; i++) set(n - 1 - i, 8, bit(b, i));
        for (int i = 8; i < 15; i++) set(8, n - 15 + i, bit(b, i));
        set(8, n - 8, true);
    }

    private static boolean bit(int v, int i) { return (v >>> i & 1) != 0; }

    private void fill(byte[] d) {
        int i = 0;
        for (int right = n - 1; right >= 1; right -= 2) {
            if (right == 6) right = 5;
            for (int v = 0; v < n; v++) for (int j = 0; j < 2; j++) {
                int x = right - j, y = (right + 1 & 2) == 0 ? n - 1 - v : v;
                if (!fixed[y][x] && i < d.length * 8) { on[y][x] = bit(d[i >>> 3], 7 - (i & 7)); i++; }
            }
        }
    }

    private void mask(int m) {
        for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
            if (fixed[y][x]) continue;
            boolean f;
            switch (m) {
                case 0: f = (x + y) % 2 == 0; break;
                case 1: f = y % 2 == 0; break;
                case 2: f = x % 3 == 0; break;
                case 3: f = (x + y) % 3 == 0; break;
                case 4: f = (x / 3 + y / 2) % 2 == 0; break;
                case 5: f = x * y % 2 + x * y % 3 == 0; break;
                case 6: f = (x * y % 2 + x * y % 3) % 2 == 0; break;
                default: f = ((x + y) % 2 + x * y % 3) % 2 == 0;
            }
            on[y][x] ^= f;
        }
    }

    private int penalty() {
        int p = 0, dark = 0;
        for (int k = 0; k < 2; k++) for (int y = 0; y < n; y++) {
            int run = 0;
            boolean was = false;
            for (int x = 0; x < n; x++) {
                boolean c = k == 0 ? on[y][x] : on[x][y];
                if (x > 0 && c == was) { run++; if (run == 5) p += 3; else if (run > 5) p++; } else { run = 1; was = c; }
            }
        }
        for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
            if (on[y][x]) dark++;
            if (x + 1 < n && y + 1 < n && on[y][x] == on[y][x + 1] && on[y][x] == on[y + 1][x] && on[y][x] == on[y + 1][x + 1]) p += 3;
        }
        return p + Math.abs(dark * 20 - n * n * 10) / (n * n) * 10;
    }
}
