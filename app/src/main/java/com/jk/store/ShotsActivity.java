package com.jk.store;

import android.net.Uri;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.MediaController;
import android.widget.TextView;
import android.widget.VideoView;

/** Kaale parde par: screenshot poori screen me, ya app ka trailer. */
public final class ShotsActivity extends BaseActivity {
    private String[] all;
    private int at;
    private Zoom photo;
    private TextView count;
    private VideoView video;
    private int seek;
    static int left = -1;   // trailer kahan tak dekha: app ka page wahin se aage chalaye

    @Override LinearLayout sheet() { return null; }
    @Override void render() {}

    @Override int floorTone() { return 0; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        FrameLayout f = new FrameLayout(this);
        f.setBackgroundColor(0xFF000000);
        String film = getIntent().getStringExtra("video");
        LinearLayout bar = row();
        TextView back = text("←", 24, R.color.on_brand, false);
        back.setGravity(Gravity.CENTER);
        back.setBackground(circle(0x66000000));
        back.setContentDescription(Lang.t("Back"));
        back.setOnClickListener(v -> finish());
        bar.addView(back, dp(48), dp(48));
        count = text("", 16, R.color.on_brand, true);
        bar.addView(count, lp(0, WRAP, 1, 14, 0, 0, 0));
        if (film != null) {
            seek = b == null ? getIntent().getIntExtra("seek", 0) : b.getInt("seek");
            count.setText(Lang.t("Trailer aa raha hai…"));
            video = new VideoView(this);
            f.addView(video, new FrameLayout.LayoutParams(MATCH, MATCH, Gravity.CENTER));
            MediaController m = new MediaController(this);
            m.setAnchorView(video);
            video.setMediaController(m);
            video.setOnPreparedListener(p -> { count.setText(getIntent().getStringExtra("name")); video.seekTo(seek); video.start(); });
            video.setOnErrorListener((p, x, y) -> { count.setText(Lang.t("Trailer nahi chala. Internet check karo.")); return true; });
            video.setVideoURI(Uri.parse(film));
        } else {
            all = getIntent().getStringArrayExtra("shots");
            at = b == null ? getIntent().getIntExtra("at", 0) : b.getInt("at");
            photo = new Zoom(this, this::turn, () -> bar.setVisibility(bar.getVisibility() == View.VISIBLE ? View.INVISIBLE : View.VISIBLE));
            f.addView(photo, MATCH, MATCH);
            show();
        }
        f.addView(bar, new FrameLayout.LayoutParams(MATCH, WRAP));
        setMorph(f, b);
        edgeToEdge(f, () -> bar.setPadding(edge[0] + dp(8), edge[1] + dp(8), edge[2] + dp(16), 0));
        bars(true, true);
    }

    private void turn(int by) {
        int n = at + by;
        if (n < 0 || n >= all.length) return;
        at = n;
        if (!Compat.animationsOn()) { show(); return; }
        int w = photo.getWidth();
        photo.animate().translationX(-by * w * .4f).alpha(0).setDuration(130).withEndAction(() -> {
            show();
            photo.setTranslationX(by * w * .4f);
            photo.animate().translationX(0).alpha(1).setDuration(180).start();
        }).start();
    }

    private void show() {
        count.setText((at + 1) + " / " + all.length);
        photo.setContentDescription(Lang.f("Screenshot %d", at + 1));
        photo.reset();
        photo.setImageDrawable(null);
        Images.into(photo, all[at], 2400, null);
    }

    @Override protected void onPause() {
        super.onPause();
        if (video != null) { seek = video.getCurrentPosition(); video.pause(); if (!getIntent().getBooleanExtra("alone", false)) left = seek; }
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putInt("at", at);
        b.putInt("seek", seek);
    }
}
