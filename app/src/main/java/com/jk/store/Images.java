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

    /** Peeche ka dhundhla rang: photo bahut chhoti karke phaili hui. */
    static void mist(ImageView v, String url) {
        Context c = v.getContext().getApplicationContext();
        BG.execute(() -> {
            try {
                byte[] b = bytes(c, url);
                BitmapFactory.Options o = new BitmapFactory.Options();
                o.inSampleSize = 8;
                Bitmap raw = BitmapFactory.decodeByteArray(b, 0, b.length, o);
                if (raw == null) return;
                Bitmap tiny = Bitmap.createScaledBitmap(Bitmap.createScaledBitmap(raw, 12, 12, true), 96, 96, true);
                Catalog.UI.post(() -> v.setImageBitmap(tiny));
            } catch (IOException e) {
                Diary.fail("mist", e);
            }
        });
    }

    /** Gol kinare wali photo, kisi bhi drawing ke liye; UI thread par. */
    static void art(Context c, String url, int px, java.util.function.Consumer<Bitmap> got) {
        BG.execute(() -> {
            try {
                Bitmap b = load(c, url, px);
                Catalog.UI.post(() -> got.accept(b));
            } catch (IOException e) {
                Diary.fail("art", e);
            }
        });
    }

    /** Widget ke liye; background thread par hi. */
    static Bitmap load(Context c, String url, int px) throws IOException {
        byte[] b = bytes(c, url);
        Bitmap raw = BitmapFactory.decodeByteArray(b, 0, b.length);
        if (raw == null) throw new IOException("photo nahi khuli");
        return round(raw, px);
    }

    private static Bitmap round(Bitmap raw, int px) {
        if (raw == null) return null;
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

    /** Sirf phone me rakhi photo, internet nahi; na ho to null. Peeche wale thread par. */
    static Bitmap saved(Context c, String url, int px) {
        File f = file(c, url);
        if (!f.exists()) return null;
        try (FileInputStream in = new FileInputStream(f)) {
            byte[] b = Catalog.read(in);
            return round(BitmapFactory.decodeByteArray(b, 0, b.length), px);
        } catch (IOException e) {
            return null;
        }
    }

    static Bitmap packed(Context c, int id, int px) { return round(BitmapFactory.decodeResource(c.getResources(), id), px); }

    private static final long DAY = 24 * 60 * 60 * 1000L;

    private static File dir(Context c) { return new File(c.getCacheDir(), "img"); }

    /** Phone me rakhi photo; ek din purani ho to nayi laao, internet na ho to purani hi sahi. */
    static boolean loud; // data saver me "Photo dikhao" dabaya

    /** Data saver: mobile data par nayi photo nahi, jo phone me hai wahi. */
    static boolean saving(Context c) {
        return !loud && UpdateJob.prefs(c).getBoolean("saver", false) && c.getSystemService(android.net.ConnectivityManager.class).isActiveNetworkMetered();
    }

    /** Photo ka sabse khilta hua rang; UI thread par lautata hai. */
    static void tone(Context c, String url, java.util.function.IntConsumer got) {
        if (url.isEmpty()) return;
        Context app = c.getApplicationContext();
        BG.execute(() -> {
            try {
                Bitmap b = load(app, url, 48);
                int t = pick(b);
                if (t != 0) Catalog.UI.post(() -> got.accept(t));
            } catch (IOException e) {
                Diary.fail("tone", e);
            }
        });
    }

    private static int pick(Bitmap b) {
        float[] sum = new float[12], h = new float[3];
        long[][] rgb = new long[12][4];
        for (int y = 0; y < b.getHeight(); y += 2) for (int x = 0; x < b.getWidth(); x += 2) {
            int p = b.getPixel(x, y);
            if (p >>> 24 < 200) continue;
            android.graphics.Color.colorToHSV(p, h);
            int k = (int) (h[0] / 30) % 12;
            float w = h[1] * h[1] * h[2];
            if (h[1] < .18f || h[2] < .18f) continue;
            sum[k] += w;
            rgb[k][0] += p >> 16 & 255; rgb[k][1] += p >> 8 & 255; rgb[k][2] += p & 255; rgb[k][3]++;
        }
        int best = 0;
        for (int i = 1; i < 12; i++) if (sum[i] > sum[best]) best = i;
        long n = rgb[best][3];
        return n == 0 ? 0 : 0xFF000000 | (int) (rgb[best][0] / n) << 16 | (int) (rgb[best][1] / n) << 8 | (int) (rgb[best][2] / n);
    }

    private static File file(Context c, String url) { return new File(dir(c), Integer.toHexString(url.hashCode()) + "-" + url.length()); }

    private static byte[] bytes(Context c, String url) throws IOException {
        File f = file(c, url);
        boolean have = f.exists();
        if (!have && saving(c)) throw new IOException("data saver");
        if (!have || !saving(c) && System.currentTimeMillis() - f.lastModified() > DAY) {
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
        File[] clips = Clip.dir(c).listFiles();
        if (clips != null) for (File f : clips) n += f.length();
        return n < 1048576 ? (n + 1023) / 1024 + " KB" : String.format(java.util.Locale.US, "%.1f MB", n / 1048576.0);
    }

    /** Memory wali photo chhodo, phone wali rahe. */
    static void trim() { CACHE.trimToSize(CACHE.maxSize() / 4); }

    static void clear(Context c) {
        CACHE.evictAll();
        File[] all = dir(c).listFiles();
        if (all != null) for (File f : all) f.delete();
        File[] clips = Clip.dir(c).listFiles();
        if (clips != null) for (File f : clips) f.delete();
    }

    private static void show(ImageView v, Bitmap b, Runnable r) {
        v.setImageBitmap(b);
        if (r != null) r.run();
    }

    private Images() {}
}
