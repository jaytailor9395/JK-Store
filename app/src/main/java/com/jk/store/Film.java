package com.jk.store;

import android.content.Context;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PixelFormat;
import android.graphics.Rect;
import android.graphics.SurfaceTexture;
import android.graphics.drawable.Drawable;
import android.media.AudioManager;
import android.media.MediaPlayer;
import android.view.Gravity;
import android.view.Surface;
import android.view.TextureView;
import android.view.View;
import android.view.ViewTreeObserver;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.SeekBar;
import android.widget.TextView;

/**
 * App ke page me hi chalta trailer. Wi-Fi par khud (bina awaaz), warna dabane par.
 * Screen se bahar gaya to rukta hai, wapas aaya to wahin se. Bada dekhna ho to poori screen.
 */
final class Film extends FrameLayout implements TextureView.SurfaceTextureListener, ViewTreeObserver.OnScrollChangedListener {
    private static final int PLAY = 0, PAUSE = 1, MUTE = 2, LOUD = 3, FULL = 4, AGAIN = 5;
    private static String keptUrl = "";   // screen ghoomne par wahin se
    private static int keptAt;

    private final BaseActivity a;
    private final App app;
    private final TextureView view;
    private final ImageView poster;
    private final View shade;
    private final LinearLayout idle, tools;
    private final TextView word, clock;
    private final Sign big, mid, voice;
    private final SeekBar line;
    private final Runnable hide = () -> controls(false), beat = this::beat;
    /** Call aaya ya doosra gaana chala to ruko. Alag cheez isliye ki Android ise naam se pehchaanta hai, aur View ka naam badalta rehta hai. */
    private final AudioManager.OnAudioFocusChangeListener ear = c -> { if (c < 0 && this.held) this.stop(); };
    private MediaPlayer player;
    private Surface surface;
    private boolean want, ready, loud, ended, front, dragging, opening, held;
    private int seek;
    private boolean mini;
    private final TextView shut;
    Runnable big1 = () -> {}, gone = () -> {}; // chhote player par dabav, aur band karna

    Film(BaseActivity a, App app) {
        super(a);
        this.a = a;
        this.app = app;
        setBackgroundColor(0xFF000000);
        a.round(this, 18);
        if (keptUrl.equals(app.video)) seek = keptAt;
        keptUrl = "";
        view = new TextureView(a);
        view.setSurfaceTextureListener(this);
        addView(view, new LayoutParams(-1, -1, Gravity.CENTER));
        poster = new ImageView(a);
        poster.setScaleType(ImageView.ScaleType.CENTER_CROP);
        addView(poster, -1, -1);
        if (!app.shots.isEmpty()) Images.into(poster, app.shots.get(0), 1080, null);
        shade = new View(a);
        shade.setBackgroundColor(0x59000000);
        addView(shade, -1, -1);

        idle = a.row();
        idle.setGravity(Gravity.CENTER);
        big = new Sign(PLAY);
        ImageView b = round(big, 56, 15, 0xFFFFFFFF);
        big.color = 0xFF1B1B1B;
        idle.addView(b, a.dp(56), a.dp(56));
        word = a.text("Trailer dekho", 18, R.color.on_brand, true);
        word.setTextColor(0xFFFFFFFF);
        word.setShadowLayer(8, 0, 1, 0x99000000);
        idle.addView(word, a.lp(-2, -2, 0, 14, 0, 0, 0));
        addView(idle, -1, -1);

        mid = new Sign(PAUSE);
        ImageView m = round(mid, 56, 15, 0x8C000000);
        m.setContentDescription(Lang.t("Roko"));
        m.setOnClickListener(v -> { a.buzz(v); if (want) stop(); else go(loud); controls(true); });
        FrameLayout top = new FrameLayout(a);
        top.addView(m, new LayoutParams(a.dp(56), a.dp(56), Gravity.CENTER));
        LinearLayout low = a.row();
        low.setGravity(Gravity.CENTER_VERTICAL);
        low.setBackgroundColor(0x8C000000);
        low.setPadding(a.dp(12), 0, a.dp(4), 0);
        clock = a.text("0:00", 12, R.color.on_brand, true);
        clock.setTextColor(0xFFFFFFFF);
        low.addView(clock);
        line = new SeekBar(a);
        line.setContentDescription(Lang.t("Trailer aage peeche karo"));
        line.setProgressTintList(android.content.res.ColorStateList.valueOf(0xFFFFFFFF));
        line.setThumbTintList(android.content.res.ColorStateList.valueOf(0xFFFFFFFF));
        line.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            @Override public void onProgressChanged(SeekBar s, int p, boolean mine) { if (mine) { seek = p; clock.setText(time(p)); } }
            @Override public void onStartTrackingTouch(SeekBar s) { dragging = true; removeCallbacks(hide); }
            @Override public void onStopTrackingTouch(SeekBar s) { dragging = false; if (ready) player.seekTo(seek); controls(true); }
        });
        low.addView(line, a.lp(0, a.dp(44), 1, 0, 0, 0, 0));
        voice = new Sign(MUTE);
        ImageView vo = round(voice, 44, 11, 0);
        vo.setContentDescription(Lang.t("Awaaz"));
        vo.setOnClickListener(v -> { a.buzz(v); sound(!loud); controls(true); });
        low.addView(vo, a.dp(44), a.dp(44));
        ImageView full = round(new Sign(FULL), 44, 12, 0);
        full.setContentDescription(Lang.t("Poori screen"));
        full.setOnClickListener(v -> { a.buzz(v); full(); });
        low.addView(full, a.dp(44), a.dp(44));
        tools = a.column();
        tools.addView(top, new LinearLayout.LayoutParams(-1, 0, 1));
        tools.addView(low, -1, -2);
        tools.setVisibility(GONE);
        addView(tools, -1, -1);

        shut = a.text("✕", 16, R.color.on_brand, true);
        shut.setTextColor(0xFFFFFFFF);
        shut.setGravity(Gravity.CENTER);
        shut.setBackground(a.circle(0x99000000));
        shut.setContentDescription(Lang.t("Chhota player band karo"));
        shut.setOnClickListener(v -> { a.buzz(v); stop(); gone.run(); });
        shut.setVisibility(GONE);
        LayoutParams sp = new LayoutParams(a.dp(36), a.dp(36), Gravity.TOP | Gravity.END);
        sp.setMargins(0, a.dp(4), a.dp(4), 0);
        addView(shut, sp);

        setOnClickListener(v -> {
            if (mini) { a.buzz(v); big1.run(); return; }
            if (!want && idle.getVisibility() == VISIBLE) {
                a.buzz(v);
                Runnable r = () -> go(true);
                if (metered() && (a.savingData() || Images.saving(a))) a.askData(r); else r.run();
            } else controls(tools.getVisibility() != VISIBLE);
        });
        tell();
        if (UpdateJob.prefs(a).getBoolean("film", true) && !metered()) postDelayed(() -> { // page khulne ka morph pehle poora ho
            if (!want && !ended && !loud && idle.getVisibility() == VISIBLE && opening) go(false);
        }, 900);
        opening = true;
    }

    /** 16:9 se shuru; asli naap video aate hi. */
    @Override protected void onMeasure(int w, int h) {
        int x = MeasureSpec.getSize(w), vw = ready ? player.getVideoWidth() : 0, vh = ready ? player.getVideoHeight() : 0;
        int y = vw > 0 && vh > 0 ? Math.min(x * vh / vw, a.dp(440)) : x * 9 / 16;
        if (vw > 0 && vh > 0) {
            LayoutParams p = (LayoutParams) view.getLayoutParams();
            p.width = Math.min(x, y * vw / vh);
            p.height = y;
        }
        super.onMeasure(MeasureSpec.makeMeasureSpec(x, MeasureSpec.EXACTLY), MeasureSpec.makeMeasureSpec(y, MeasureSpec.EXACTLY));
    }

    private boolean metered() { return a.getSystemService(android.net.ConnectivityManager.class).isActiveNetworkMetered(); }

    private void go(boolean sound) {
        opening = false;
        want = true;
        if (ended) { ended = false; seek = 0; if (ready) player.seekTo(0); }
        sound(sound);
        word.setText(Lang.t("Trailer aa raha hai…"));
        if (player == null) load();
        settle();
    }

    private void stop() {
        want = false;
        opening = false;
        settle();
    }

    private void load() {
        if (surface == null) return; // surface aate hi
        ready = false;
        player = new MediaPlayer();
        MediaPlayer mine = player;
        try {
            mine.setSurface(surface);
            mine.setOnPreparedListener(p -> {
                if (player != mine) return;
                ready = true;
                line.setMax(Math.max(1, p.getDuration()));
                sound(loud);
                if (seek > 0) p.seekTo(seek);
                requestLayout();
                settle();
            });
            mine.setOnCompletionListener(p -> {
                if (player != mine) return;
                ended = true;
                want = false;
                seek = 0;
                settle();
            });
            mine.setOnErrorListener((p, x, y) -> { if (player == mine) fail(); return true; });
            mine.setDataSource(Clip.source(a, app.video));
            mine.prepareAsync();
        } catch (java.io.IOException | RuntimeException e) {
            Diary.fail("film", e);
            fail();
        }
    }

    private void fail() {
        free();
        want = false;
        settle();
        word.setText(Lang.t("Trailer nahi chala. Internet check karo."));
    }

    /** Sab kuch ek jagah se: chalna chahiye ya nahi, aur kya dikhe. */
    private void settle() {
        boolean on = want && ready && front && seen();
        if (ready) {
            if (on && !player.isPlaying()) player.start();
            else if (!on && player.isPlaying()) { seek = player.getCurrentPosition(); player.pause(); }
        }
        setKeepScreenOn(on);
        focus(on && loud);
        boolean cover = !ready || ended || !want && seek == 0 && !player.isPlaying();
        poster.setVisibility(cover ? VISIBLE : GONE);
        shade.setVisibility(cover ? VISIBLE : GONE);
        idle.setVisibility(cover ? VISIBLE : GONE);
        if (cover) tools.setVisibility(GONE);
        if (!want) word.setText(Lang.t(ended ? "Phir se dekho" : "Trailer dekho"));
        big.set(ended ? AGAIN : PLAY);
        mid.set(want ? PAUSE : PLAY);
        ((View) mid.getCallback()).setContentDescription(Lang.t(want ? "Roko" : "Chalao"));
        tell();
        removeCallbacks(beat);
        if (on) post(beat);
    }

    private void tell() {
        setContentDescription(Lang.t(idle.getVisibility() == VISIBLE && !want ? "Trailer dekho" : !ready ? "Trailer aa raha hai…" : want ? "Trailer chal raha hai" : "Trailer ruka hai"));
    }

    private void beat() {
        if (!ready) return;
        if (!dragging) seek = player.getCurrentPosition();
        if (tools.getVisibility() == VISIBLE && !dragging) { line.setProgress(seek); clock.setText(time(seek)); }
        postDelayed(beat, 700);
    }

    private static String time(int ms) { return String.format(java.util.Locale.US, "%d:%02d", ms / 60000, ms / 1000 % 60); }

    private void controls(boolean on) {
        removeCallbacks(hide);
        if (on && idle.getVisibility() == VISIBLE) return;
        if (on) { line.setProgress(seek); clock.setText(time(seek)); }
        tools.setVisibility(on ? VISIBLE : GONE);
        if (on && want) postDelayed(hide, 4000);
    }

    private void sound(boolean on) {
        loud = on;
        if (player != null && ready) player.setVolume(on ? 1 : 0, on ? 1 : 0);
        voice.set(on ? LOUD : MUTE);
        focus(on && ready && player.isPlaying());
    }

    /** Doosri app ka gaana sirf tab ruke jab trailer awaaz ke saath sach me chal raha ho; rukte hi use wapas do. */
    private void focus(boolean on) {
        if (on == held) return;
        held = on;
        AudioManager m = (AudioManager) a.getSystemService(Context.AUDIO_SERVICE);
        if (on) m.requestAudioFocus(ear, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT); else m.abandonAudioFocus(ear);
    }

    private void full() {
        if (ready) seek = player.getCurrentPosition();
        ShotsActivity.left = -1;
        a.go(new Intent(a, ShotsActivity.class).putExtra("video", app.video).putExtra("name", app.name).putExtra("seek", seek), this, null, 18, 0xFF000000, 0);
    }

    // ---------------------------------------------------------------- page ke saath

    /** Aadha se zyada screen par hai? */
    private boolean seen() {
        Rect r = new Rect();
        return isAttachedToWindow() && getHeight() > 0 && getGlobalVisibleRect(r) && r.height() * 2 >= getHeight();
    }

    void front(boolean on) {
        front = on;
        if (on && ShotsActivity.left >= 0) { // poori screen se wapas: wahin se
            seek = ShotsActivity.left;
            ShotsActivity.left = -1;
            if (ready) player.seekTo(seek);
            line.setProgress(seek);
            clock.setText(time(seek));
        }
        settle();
    }

    boolean wanted() { return want; }

    /** Kone wala chhota roop: bas video aur band karne ka nishan. */
    void mini(boolean on) {
        mini = on;
        controls(false);
        shut.setVisibility(on ? VISIBLE : GONE);
        a.round(this, on ? 14 : 18);
        setElevation(on ? a.dp(10) : 0);
    }

    void close(boolean keep) {
        if (keep) { keptUrl = app.video; keptAt = ready ? player.getCurrentPosition() : seek; }
        focus(false);
        want = opening = false;
        free();
    }

    private void free() {
        removeCallbacks(beat);
        ready = false;
        if (player != null) player.release();
        player = null;
    }

    @Override public void onScrollChanged() { if (!mini && ready && want && seen() != player.isPlaying()) settle(); }
    @Override protected void onAttachedToWindow() { super.onAttachedToWindow(); getViewTreeObserver().addOnScrollChangedListener(this); }
    @Override protected void onDetachedFromWindow() { getViewTreeObserver().removeOnScrollChangedListener(this); super.onDetachedFromWindow(); }

    @Override public void onSurfaceTextureAvailable(SurfaceTexture t, int w, int h) {
        surface = new Surface(t);
        if (player != null) { player.setSurface(surface); if (ready && !want) player.seekTo(seek); } else if (want) load();
        settle();
    }
    @Override public boolean onSurfaceTextureDestroyed(SurfaceTexture t) {
        if (player != null) player.setSurface(null);
        if (surface != null) surface.release();
        surface = null;
        return true;
    }
    @Override public void onSurfaceTextureSizeChanged(SurfaceTexture t, int w, int h) {}
    @Override public void onSurfaceTextureUpdated(SurfaceTexture t) {}

    // ---------------------------------------------------------------- nishan

    private ImageView round(Sign s, int size, int pad, int back) {
        ImageView i = new ImageView(a);
        i.setImageDrawable(s);
        int p = a.dp(pad);
        i.setPadding(p, p, p, p);
        if (back != 0) i.setBackground(a.circle(back));
        return i;
    }

    /** Hath se bane chhote nishan, taaki har phone me ek jaise dikhein. */
    private static final class Sign extends Drawable {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private int kind;
        int color = 0xFFFFFFFF;
        Sign(int k) { kind = k; }
        void set(int k) { if (kind != k) { kind = k; invalidateSelf(); } }

        @Override public void draw(Canvas c) {
            Rect b = getBounds();
            c.save();
            c.translate(b.left, b.top);
            c.scale(b.width() / 24f, b.height() / 24f);
            p.setColor(color);
            p.setStyle(Paint.Style.FILL);
            p.setStrokeWidth(2.2f);
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setStrokeJoin(Paint.Join.ROUND);
            Path q = new Path();
            if (kind == PLAY) { q.moveTo(6, 3); q.lineTo(21, 12); q.lineTo(6, 21); q.close(); c.drawPath(q, p); }
            else if (kind == PAUSE) { c.drawRoundRect(5, 3, 10, 21, 1.4f, 1.4f, p); c.drawRoundRect(14, 3, 19, 21, 1.4f, 1.4f, p); }
            else if (kind == AGAIN) {
                p.setStyle(Paint.Style.STROKE);
                c.drawArc(3.5f, 3.5f, 20.5f, 20.5f, -50, 290, false, p);
                p.setStyle(Paint.Style.FILL);
                q.moveTo(18.8f, 1.2f); q.lineTo(19.6f, 8.6f); q.lineTo(12.6f, 6); q.close(); c.drawPath(q, p);
            } else if (kind == FULL) {
                p.setStyle(Paint.Style.STROKE);
                q.moveTo(3, 9); q.lineTo(3, 3); q.lineTo(9, 3); q.moveTo(15, 3); q.lineTo(21, 3); q.lineTo(21, 9);
                q.moveTo(21, 15); q.lineTo(21, 21); q.lineTo(15, 21); q.moveTo(9, 21); q.lineTo(3, 21); q.lineTo(3, 15);
                c.drawPath(q, p);
            } else {
                q.moveTo(2, 9); q.lineTo(6, 9); q.lineTo(12, 4); q.lineTo(12, 20); q.lineTo(6, 15); q.lineTo(2, 15); q.close(); c.drawPath(q, p);
                p.setStyle(Paint.Style.STROKE);
                if (kind == LOUD) { c.drawArc(11, 8, 18, 16, -55, 110, false, p); c.drawArc(9, 4, 22, 20, -50, 100, false, p); }
                else { c.drawLine(16, 9, 22, 15, p); c.drawLine(22, 9, 16, 15, p); }
            }
            c.restore();
        }
        @Override public void setAlpha(int x) {}
        @Override public void setColorFilter(ColorFilter f) {}
        @Override public int getOpacity() { return PixelFormat.TRANSLUCENT; }
    }
}
