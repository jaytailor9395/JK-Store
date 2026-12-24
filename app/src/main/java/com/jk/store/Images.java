package com.jk.store;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.LruCache;
import android.widget.ImageView;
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
                byte[] b = Catalog.get(url);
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
                android.util.Log.w("JKStore", "image", e);
            }
        });
    }

    private static void show(ImageView v, Bitmap b, Runnable r) {
        v.setImageBitmap(b);
        if (r != null) r.run();
    }

    private Images() {}
}
