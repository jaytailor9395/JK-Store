package com.jk.store;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.LruCache;
import android.widget.ImageView;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

final class Images {
    private static final ExecutorService BG = Executors.newFixedThreadPool(3);
    private static final LruCache<String, Bitmap> CACHE =
            new LruCache<String, Bitmap>((int) (Runtime.getRuntime().maxMemory() / 8)) {
                @Override protected int sizeOf(String k, Bitmap b) { return b.getByteCount(); }
            };

    /** maxPx: isse bada photo chhota karke load hota hai. */
    static void into(ImageView v, String url, int maxPx, Runnable onLoaded) {
        if (url.isEmpty()) return;
        v.setTag(url);
        Bitmap hit = CACHE.get(url);
        if (hit != null) { show(v, hit, onLoaded); return; }
        BG.execute(() -> {
            try {
                byte[] b = bytes(v.getContext(), url);
                BitmapFactory.Options o = new BitmapFactory.Options();
                o.inJustDecodeBounds = true;
                BitmapFactory.decodeByteArray(b, 0, b.length, o);
                o.inSampleSize = 1;
                while (Math.max(o.outWidth, o.outHeight) / (o.inSampleSize * 2) >= maxPx) o.inSampleSize *= 2;
                o.inJustDecodeBounds = false;
                Bitmap bmp = BitmapFactory.decodeByteArray(b, 0, b.length, o);
                if (bmp == null) return;
                CACHE.put(url, bmp);
                Catalog.UI.post(() -> { if (url.equals(v.getTag())) show(v, bmp, onLoaded); });
            } catch (Exception e) {
                Diary.fail("image", e);
            }
        });
    }

    /** Widget ke liye; background thread par hi. */
    static Bitmap load(Context c, String url, int px) throws IOException {
        byte[] b = bytes(c, url);
        Bitmap raw = BitmapFactory.decodeByteArray(b, 0, b.length);
        if (raw == null) throw new IOException("photo nahi khuli");
        Bitmap out = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888);
        android.graphics.Canvas k = new android.graphics.Canvas(out);
        android.graphics.Paint p = new android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG | android.graphics.Paint.FILTER_BITMAP_FLAG);
        android.graphics.BitmapShader s = new android.graphics.BitmapShader(raw, android.graphics.Shader.TileMode.CLAMP, android.graphics.Shader.TileMode.CLAMP);
        android.graphics.Matrix m = new android.graphics.Matrix();
        m.setScale(px / (float) raw.getWidth(), px / (float) raw.getHeight());
        s.setLocalMatrix(m);
        p.setShader(s);
        k.drawRoundRect(0, 0, px, px, px * .22f, px * .22f, p);
        return out;
    }

    private static final long DAY = 24 * 60 * 60 * 1000L;

    private static File dir(Context c) { return new File(c.getCacheDir(), "img"); }

    /** Phone me rakhi photo; ek din purani ho to nayi laao, internet na ho to purani hi sahi. */
    private static byte[] bytes(Context c, String url) throws IOException {
        File f = new File(dir(c), Integer.toHexString(url.hashCode()) + "-" + url.length());
        boolean have = f.exists();
        if (!have || System.currentTimeMillis() - f.lastModified() > DAY) {
            try {
                byte[] b = Catalog.get(url);
                f.getParentFile().mkdirs();
                File t = new File(f.getPath() + "." + Thread.currentThread().getId());
                try (FileOutputStream out = new FileOutputStream(t)) { out.write(b); }
                t.renameTo(f);
                return b;
            } catch (IOException e) {
                if (!have) throw e;
            }
        }
        try (FileInputStream in = new FileInputStream(f)) { return Catalog.read(in); }
    }

    static String size(Context c) {
        long n = 0;
        File[] all = dir(c).listFiles();
        if (all != null) for (File f : all) n += f.length();
        return n < 1048576 ? (n + 1023) / 1024 + " KB" : String.format(java.util.Locale.US, "%.1f MB", n / 1048576.0);
    }

    static void clear(Context c) {
        CACHE.evictAll();
        File[] all = dir(c).listFiles();
        if (all != null) for (File f : all) f.delete();
    }

    private static void show(ImageView v, Bitmap b, Runnable r) {
        v.setImageBitmap(b);
        if (r != null) r.run();
    }

    private Images() {}
}
