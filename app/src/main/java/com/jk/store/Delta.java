package com.jk.store;

import java.io.BufferedInputStream;
import java.io.DataInputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.RandomAccessFile;
import java.util.zip.GZIPInputStream;

/** Chhota update: purani file ke hisse + naye hisse = nayi file. Banane wala: tools/delta.py. */
final class Delta {
    static void apply(File old, InputStream patch, File out, long limit) throws IOException {
        try (DataInputStream in = new DataInputStream(new BufferedInputStream(new GZIPInputStream(patch)));
             RandomAccessFile was = new RandomAccessFile(old, "r"); OutputStream to = new FileOutputStream(out)) {
            if (in.readInt() != 0x4A4B5031) throw new IOException("patch nahi"); // JKP1
            byte[] buf = new byte[65536];
            long made = 0;
            for (int op; (op = in.readUnsignedByte()) != 0; ) {
                if (op == 1) was.seek(in.readLong());
                else if (op != 2) throw new IOException("patch kharab");
                long left = in.readLong();
                if (left < 0 || (made += left) > limit) throw new IOException("patch bada hai");
                while (left > 0) {
                    int n = (int) Math.min(buf.length, left);
                    if (op == 1) was.readFully(buf, 0, n); else in.readFully(buf, 0, n);
                    to.write(buf, 0, n);
                    left -= n;
                }
            }
        }
    }

    private Delta() {}
}
