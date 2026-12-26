package com.jk.store;

import android.annotation.SuppressLint;
import android.content.Context;
import android.graphics.SurfaceTexture;
import android.media.AudioManager;
import android.media.MediaPlayer;
import android.view.Gravity;
import android.view.Surface;
import android.view.TextureView;
import android.widget.FrameLayout;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.util.Arrays;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Bina button ka chhota video: Reels, banner aur story me. Ek baar aaya video phone me rehta hai, dobara data nahi lagta. */
@SuppressLint("ViewConstructor")
final class Clip extends FrameLayout implements TextureView.SurfaceTextureListener {
    private final BaseActivity a;
    private final String url;
    private final boolean fill, loop;
    private final TextureView view;
    private final AudioManager.OnAudioFocusChangeListener ear = c -> { if (c < 0 && this.held) this.sound(false); };
    Runnable shown = () -> {}, ended = () -> {}, failed = () -> {};
    private MediaPlayer player;
    private Surface surface;
    private boolean want, ready, loud, held;

    /** fill: jagah poori bhare, kinare kat sakte hain. */
    Clip(BaseActivity a, String url, boolean fill, boolean loop) {
        super(a);
        this.a = a;
        this.url = url;
        this.fill = fill;
        this.loop = loop;
        view = new TextureView(a);
        view.setSurfaceTextureListener(this);
        view.setAlpha(0);
        addView(view, new LayoutParams(-1, -1, Gravity.CENTER));
    }

    @Override protected void onMeasure(int w, int h) {
        int x = MeasureSpec.getSize(w), y = MeasureSpec.getSize(h), vw = ready ? player.getVideoWidth() : 0, vh = ready ? player.getVideoHeight() : 0;
        if (vw > 0 && vh > 0 && x > 0 && y > 0) {
            float k = fill ? Math.max(x / (float) vw, y / (float) vh) : Math.min(x / (float) vw, y / (float) vh);
            LayoutParams p = (LayoutParams) view.getLayoutParams();
            p.width = Math.round(vw * k);
            p.height = Math.round(vh * k);
        }
        super.onMeasure(w, h);
    }

    void play(boolean sound) {
        want = true;
        loud = sound;
        if (player == null) load(); else go();
    }

    void pause() {
        want = false;
        if (ready && player.isPlaying()) player.pause();
        focus(false);
    }

    boolean wanted() { return want; }
    boolean loud() { return loud; }

    void sound(boolean on) {
        loud = on;
        if (ready) player.setVolume(on ? 1 : 0, on ? 1 : 0);
        focus(on && ready && want);
    }

    /** 0 se 1; abhi pata na ho to -1. */
    float part() { return ready && player.getDuration() > 0 ? player.getCurrentPosition() / (float) player.getDuration() : -1; }

    void free() {
        want = ready = false;
        focus(false);
        if (player != null) player.release();
        player = null;
    }

    private void go() {
        if (!ready || !want) return;
        player.setVolume(loud ? 1 : 0, loud ? 1 : 0);
        player.start();
        focus(loud);
        view.animate().alpha(1).setDuration(220).start();
        shown.run();
    }

    private void load() {
        if (surface == null) return; // surface aate hi
        MediaPlayer mine = player = new MediaPlayer();
        try {
            mine.setSurface(surface);
            mine.setLooping(loop);
            mine.setOnPreparedListener(p -> {
                if (player != mine) return;
                ready = true;
                requestLayout();
                go();
            });
            mine.setOnCompletionListener(p -> { if (player == mine) ended.run(); });
            mine.setOnErrorListener((p, x, y) -> { if (player == mine) { free(); failed.run(); } return true; });
            mine.setDataSource(source(a, url));
            mine.prepareAsync();
        } catch (IOException | RuntimeException e) {
            Diary.fail("clip", e);
            free();
            failed.run();
        }
    }

    private void focus(boolean on) {
        if (on == held) return;
        held = on;
        AudioManager m = (AudioManager) a.getSystemService(Context.AUDIO_SERVICE);
        if (on) m.requestAudioFocus(ear, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT); else m.abandonAudioFocus(ear);
    }

    @Override public void onSurfaceTextureAvailable(SurfaceTexture t, int w, int h) {
        surface = new Surface(t);
        if (player != null) { player.setSurface(surface); go(); } else if (want) load();
    }
    @Override public boolean onSurfaceTextureDestroyed(SurfaceTexture t) {
        if (player != null) { player.setSurface(null); if (ready && player.isPlaying()) player.pause(); }
        if (surface != null) surface.release();
        surface = null;
        return true;
    }
    @Override public void onSurfaceTextureSizeChanged(SurfaceTexture t, int w, int h) {}
    @Override public void onSurfaceTextureUpdated(SurfaceTexture t) {}

    /** View hat gayi to player bhi; warna memory aur awaaz peeche reh jaaye. */
    @Override protected void onDetachedFromWindow() { super.onDetachedFromWindow(); free(); }

    /** Kitna hua ki patli safed lakeer. Bas dobara rangti hai, isliye screen reader ko baar-baar khabar nahi jaati. */
    static final class Line extends android.view.View {
        private final android.graphics.Paint p = new android.graphics.Paint();
        private float part;
        Line(Context c) { super(c); p.setColor(0xFFFFFFFF); setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO); }
        void set(float x) { part = Math.max(0, Math.min(1, x)); invalidate(); }
        @Override protected void onDraw(android.graphics.Canvas c) { c.drawRect(0, 0, getWidth() * part, getHeight(), p); }
    }

    // ---------------------------------------------------------------- phone me rakha video

    private static final ExecutorService BG = Executors.newSingleThreadExecutor();
    private static final Set<String> COMING = java.util.Collections.newSetFromMap(new ConcurrentHashMap<String, Boolean>());
    private static final int KEEP = 6;
    private static final long BIG = 40L << 20;

    static File dir(Context c) { return new File(c.getCacheDir(), "clip"); }

    private static File file(Context c, String url) { return new File(dir(c), Integer.toHexString(url.hashCode()) + "-" + url.length() + ".mp4"); }

    static boolean here(Context c, String url) { return file(c, url).exists(); }

    /** Phone me ho to wahi file, warna seedha link. */
    static String source(Context c, String url) {
        File f = file(c, url);
        if (!f.exists()) return url;
        f.setLastModified(System.currentTimeMillis());
        return f.getPath();
    }

    static boolean video(App a) { return !a.video.isEmpty() && !a.video.contains("youtu"); }

    /** Bina pooche chala sakte hain? Wi-Fi ho aur Settings me on ho. */
    static boolean auto(Context c) {
        return UpdateJob.prefs(c).getBoolean("film", true) && !c.getSystemService(android.net.ConnectivityManager.class).isActiveNetworkMetered();
    }

    /** Peeche se poora video phone me; aate hi UI thread par done. */
    static void fetch(Context context, String url, Runnable done) {
        Context c = context.getApplicationContext();
        if (!COMING.add(url)) return;
        BG.execute(() -> {
            File f = file(c, url), t = new File(f.getPath() + ".part");
            try {
                if (!f.exists()) {
                    f.getParentFile().mkdirs();
                    HttpURLConnection h = Catalog.open(url);
                    try (InputStream in = h.getInputStream(); FileOutputStream out = new FileOutputStream(t)) {
                        byte[] b = new byte[32768];
                        long all = 0;
                        for (int n; (n = in.read(b)) > 0; ) {
                            out.write(b, 0, n);
                            if ((all += n) > BIG) throw new IOException("bahut bada video");
                        }
                        long say = h.getHeaderField("Content-Length") == null ? all : Long.parseLong(h.getHeaderField("Content-Length"));
                        if (say != all) throw new IOException("video adhoora");
                    } finally {
                        h.disconnect();
                    }
                    if (!t.renameTo(f)) throw new IOException("video nahi rakha");
                    sweep(c);
                }
                Catalog.UI.post(done);
            } catch (IOException | RuntimeException e) {
                t.delete();
                Diary.fail("clip", e);
            } finally {
                COMING.remove(url);
            }
        });
    }

    private static void sweep(Context c) {
        File[] all = dir(c).listFiles();
        if (all == null || all.length <= KEEP) return;
        Arrays.sort(all, (x, y) -> Long.compare(y.lastModified(), x.lastModified()));
        for (int i = KEEP; i < all.length; i++) all[i].delete();
    }
}
