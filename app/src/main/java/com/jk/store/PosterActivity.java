package com.jk.store;

import android.annotation.SuppressLint;
import android.content.ClipData;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Shader;
import android.net.Uri;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** "Meri top 5": status par lagane layak khada card. */
public final class PosterActivity extends PageActivity {
    static final String FILE = "JK-Top-5.png";
    private static final int[][] TONES = {{0xFFC8321A, 0xFF5B1230}, {0xFF1F6F5C, 0xFF0B2B3A}, {0xFF2F5DA8, 0xFF1B1650}, {0xFFB7791F, 0xFF4A1E0A}, {0xFF7A2E6B, 0xFF201038}, {0xFF2B2F36, 0xFF0C0D10}};
    private int tone;
    private Card card;

    @Override String title() { return "Meri top 5"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) tone = b.getInt("tone");
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putInt("tone", tone); }

    /** Sabse zyada chali; samay pata na ho to JK Store se kholi, phir save ki hui. */
    static List<App> top(android.content.Context c) {
        List<App> l = new ArrayList<>();
        Map<String, Play.Time> w = Play.week(c);
        org.json.JSONObject o = Ledger.of(c, Ledger.month(0)).optJSONObject("apps");
        final Map<App, Long> score = new HashMap<>();
        for (App a : Catalog.apps) {
            if (a.pkg.equals(c.getPackageName()) || a.pkg.equals("com.jk.store")) continue;
            boolean have = a.installed(c) >= 0, save = Shelf.saved(c, a.pkg);
            if (!have && !save) continue;
            score.put(a, (have ? 1000L : 0) + (save ? 500 : 0) + (o == null ? 0 : o.optInt(a.pkg) * 60000L) + (w.containsKey(a.pkg) ? w.get(a.pkg).sum() : 0));
            l.add(a);
        }
        Collections.sort(l, (x, y) -> Long.compare(score.get(y), score.get(x)));
        return l.size() > 5 ? new ArrayList<>(l.subList(0, 5)) : l;
    }

    @Override void render() {
        body.removeAllViews();
        List<App> l = top(this);
        if (l.isEmpty()) {
            TextView t = text("Pehle JK Store se kuch apps install karo ya save karo, phir yahan tumhara card banega.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 90, 32, 0));
            return;
        }
        card = new Card(l);
        round(card, 26);
        int w = Math.min(dp(300), getResources().getDisplayMetrics().widthPixels - dp(80));
        body.addView(card, lp(MATCH, WRAP, 0, 0, 8, 0, 16));
        LinearLayout.LayoutParams p = (LinearLayout.LayoutParams) card.getLayoutParams();
        p.width = w;
        p.height = w * 16 / 9;
        p.gravity = Gravity.CENTER_HORIZONTAL;
        LinearLayout r = row();
        r.setGravity(Gravity.CENTER);
        for (int i = 0; i < TONES.length; i++) {
            int n = i;
            android.widget.FrameLayout hit = new android.widget.FrameLayout(this);
            View dot = new View(this);
            dot.setBackground(circle(TONES[i][0]));
            int s = dp(i == tone ? 38 : 28);
            hit.addView(dot, new android.widget.FrameLayout.LayoutParams(s, s, Gravity.CENTER));
            hit.setContentDescription(Lang.f("Rang %d", i + 1));
            hit.setOnClickListener(v -> { buzz(v); tone = n; render(); });
            r.addView(hit, dp(48), dp(48));
        }
        body.addView(r, lp(MATCH, WRAP, 0, 0, 0, 0, 12));
        TextView go = button("Status par lagao ya bhejo", true);
        go.setOnClickListener(v -> { buzz(v); send(); });
        body.addView(go, lp(MATCH, WRAP, 0, 20, 0, 20, 0));
    }

    private void send() {
        Bitmap b = Bitmap.createBitmap(1080, 1920, Bitmap.Config.ARGB_8888);
        card.paint(new Canvas(b), 1080, 1920);
        File f = new File(getCacheDir(), FILE);
        try (FileOutputStream out = new FileOutputStream(f)) {
            b.compress(Bitmap.CompressFormat.PNG, 100, out);
        } catch (IOException e) {
            Diary.fail("poster", e);
            Installer.toast(getApplicationContext(), Lang.t("Nahi ho paya. Phone me jagah dekho."));
            return;
        }
        Uri u = ApkProvider.poster(this);
        Intent i = new Intent(Intent.ACTION_SEND).setType("image/png").putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        i.setClipData(ClipData.newRawUri("JK Top 5", u));
        Ledger.points(this, 5);
        startActivity(Intent.createChooser(i, Lang.t("Share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
    }

    @SuppressLint("ViewConstructor")
    private final class Card extends View {
        private final List<App> l;
        private final Bitmap[] icons;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);

        Card(List<App> l) {
            super(PosterActivity.this);
            this.l = l;
            icons = new Bitmap[l.size()];
            StringBuilder s = new StringBuilder();
            for (App a : l) s.append(a.name).append(", ");
            setContentDescription(Lang.t("Meri top 5") + ": " + s);
            android.content.Context c = getApplicationContext();
            for (int i = 0; i < l.size(); i++) { int n = i; if (!l.get(i).icon.isEmpty()) Images.art(c, l.get(i).icon, 300, b -> { icons[n] = b; invalidate(); }); }
        }

        @Override protected void onDraw(Canvas c) { paint(c, getWidth(), getHeight()); }

        private void say(Canvas c, String s, float x, float y, float size, float max, int color, boolean bold, Paint.Align al) {
            p.setTypeface(bold ? BOLD : PLAIN);
            p.setColor(color);
            p.setTextAlign(al);
            p.setTextSize(size);
            float w = p.measureText(s);
            if (w > max) p.setTextSize(size * max / w);
            c.drawText(s, x, y, p);
        }

        void paint(Canvas c, float w, float h) {
            float u = w / 1080f;
            p.setShader(new LinearGradient(0, 0, w * .4f, h, TONES[tone][0], TONES[tone][1], Shader.TileMode.CLAMP));
            c.drawRect(0, 0, w, h, p);
            p.setShader(null);
            p.setColor(0x14FFFFFF);
            c.drawCircle(w * .95f, h * .06f, 330 * u, p);
            c.drawCircle(w * .02f, h * .9f, 420 * u, p);
            String who = myName();
            say(c, who.isEmpty() ? Lang.t("Meri") : who, 90 * u, 250 * u, 62 * u, 900 * u, 0xCCFFFFFF, false, Paint.Align.LEFT);
            say(c, "Top " + l.size(), 84 * u, 405 * u, 170 * u, 900 * u, 0xFFFFFFFF, true, Paint.Align.LEFT);
            float y = 520 * u, step = 232 * u;
            for (int i = 0; i < l.size(); i++, y += step) {
                p.setColor(i == 0 ? 0x40FFFFFF : 0x1FFFFFFF);
                c.drawRoundRect(70 * u, y, w - 70 * u, y + 206 * u, 52 * u, 52 * u, p);
                say(c, String.valueOf(i + 1), 150 * u, y + 135 * u, 88 * u, 90 * u, 0xFFFFFFFF, true, Paint.Align.CENTER);
                float x = 220 * u, s = 146 * u, t = y + 30 * u;
                if (icons[i] != null) c.drawBitmap(icons[i], null, new android.graphics.RectF(x, t, x + s, t + s), p);
                else { p.setColor(0x55FFFFFF); c.drawRoundRect(x, t, x + s, t + s, 34 * u, 34 * u, p); say(c, l.get(i).name.substring(0, 1), x + s / 2, t + s * .67f, 80 * u, s, 0xFFFFFFFF, true, Paint.Align.CENTER); }
                say(c, l.get(i).name, 404 * u, y + 98 * u, 58 * u, 580 * u, 0xFFFFFFFF, true, Paint.Align.LEFT);
                say(c, Lang.t(l.get(i).category), 404 * u, y + 158 * u, 38 * u, 580 * u, 0xB3FFFFFF, false, Paint.Align.LEFT);
            }
            say(c, "JK Store", w / 2, h - 120 * u, 56 * u, 800 * u, 0xFFFFFFFF, true, Paint.Align.CENTER);
            say(c, Lang.t("JK ki saari apps, ek jagah"), w / 2, h - 66 * u, 34 * u, 900 * u, 0xB3FFFFFF, false, Paint.Align.CENTER);
        }
    }
}
