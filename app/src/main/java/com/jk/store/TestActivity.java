package com.jk.store;

import android.content.Intent;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Settings > App test: A se Z tak sab kuch, pass ya fail ke nishan ke saath. */
public final class TestActivity extends PageActivity {
    private static final ExecutorService BG = Executors.newSingleThreadExecutor();
    private static final int[] TONE = {R.color.muted, R.color.brand_2, R.color.brand, R.color.muted};
    private static volatile String running = "";

    @Override String title() { return "App test"; }

    @Override protected void onResume() {
        String back = Tests.active;
        super.onResume();
        Tests.active = null;
        if (back != null) scroll.postDelayed(() -> scroll.smoothScrollTo(0, 0), 350); // agla test upar taiyar
    }

    @Override void render() {
        body.removeAllViews();
        int[] n = new int[4];
        for (Tests.Test t : Tests.ALL) n[Tests.state(this, t.id)]++;
        LinearLayout sum = column();
        sum.setBackground(box(R.color.surface, 24));
        sum.setPadding(dp(18), dp(16), dp(18), dp(18));
        LinearLayout r = row();
        count(r, n[Tests.PASS], "Pass", R.color.accent_2);
        count(r, n[Tests.FAIL], "Fail", R.color.accent);
        count(r, n[Tests.SKIP], "Chhoda", R.color.muted);
        count(r, n[Tests.NEW], "Baaki", R.color.muted);
        sum.addView(r);
        sum.addView(new Lively.Share(this, new long[] {n[1], n[2], n[3], n[0]}, new int[] {getColor(R.color.brand_2), getColor(R.color.brand), getColor(R.color.muted), getColor(R.color.line)}), lp(MATCH, dp(10), 0, 0, 14, 0, 16));
        TextView go = button(running.isEmpty() ? "Auto test chalao" : "Test chal rahe hain…", true);
        go.setEnabled(running.isEmpty());
        go.setOnClickListener(v -> { buzz(v); auto(); });
        sum.addView(go, MATCH, WRAP);
        Tests.Test next = null;
        for (Tests.Test t : Tests.ALL) if (t.check == null && Tests.state(this, t.id) == Tests.NEW) { next = t; break; }
        if (next != null) { // aankh se dekhne wala agla, seedha wahin
            Tests.Test t = next;
            TextView eye = button("Agla test: " + t.name, true);
            eye.setOnClickListener(v -> { buzz(v); see(t, v); });
            sum.addView(eye, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        }
        LinearLayout two = row();
        TextView share = button("Report bhejo", false), wipe = button("Naye sire se", false);
        share.setOnClickListener(v -> startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, Tests.report(this)), Lang.t("Share karo"))));
        wipe.setOnClickListener(v -> new android.app.AlertDialog.Builder(this).setMessage("Saare pass / fail nishan hata dein?").setNegativeButton("Cancel", null).setPositiveButton("Haan", (d, w) -> { Tests.clear(this); render(); }).show());
        two.addView(share, lp(0, WRAP, 1, 0, 0, 5, 0));
        two.addView(wipe, lp(0, WRAP, 1, 5, 0, 0, 0));
        sum.addView(two, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        body.addView(sum, lp(MATCH, WRAP, 0, 20, 4, 20, 0));

        String g = "";
        for (Tests.Test t : Tests.ALL) {
            if (!g.equals(t.group)) heading(g = t.group);
            View c = card(t);
            body.addView(c, lp(MATCH, WRAP, 0, 20, 0, 20, 8));
        }
    }

    private void count(LinearLayout r, int n, String name, int tone) {
        LinearLayout c = column();
        TextView a = text(String.valueOf(n), 26, R.color.ink, true), b = text(name, 13, R.color.muted, false);
        a.setTextColor(getColor(tone));
        a.setGravity(Gravity.CENTER);
        b.setGravity(Gravity.CENTER);
        c.addView(a, MATCH, WRAP);
        c.addView(b, MATCH, WRAP);
        r.addView(c, new LinearLayout.LayoutParams(0, WRAP, 1));
    }

    private View card(Tests.Test t) {
        int s = Tests.state(this, t.id);
        String note = Tests.note(this, t.id);
        LinearLayout c = column(), r = row(), m = column();
        c.setBackground(box(R.color.surface, 18));
        c.setPadding(dp(14), dp(12), dp(14), dp(12));
        TextView mark = text(t.id.equals(running) ? "…" : new String[] {"", "✓", "✕", "–"}[s], 17, R.color.on_brand, true);
        mark.setGravity(Gravity.CENTER);
        mark.setBackground(s == Tests.NEW ? circle(col(R.color.line)) : circle(getColor(TONE[s])));
        mark.setTextColor(s == Tests.NEW ? col(R.color.ink) : 0xFFFFFFFF);
        mark.setContentDescription(t.id + ":" + new String[] {"baaki", "pass", "fail", "chhoda"}[s]);
        r.addView(mark, dp(34), dp(34));
        m.addView(text(t.name, 16, R.color.ink, true));
        if (!note.isEmpty()) m.addView(text(note, 13, s == Tests.FAIL ? R.color.accent : R.color.muted, false));
        else if (!t.how.isEmpty()) m.addView(text(t.how, 13, R.color.muted, false));
        r.addView(m, lp(0, WRAP, 1, 12, 0, 8, 0));
        c.addView(r);
        if (t.check != null) {
            c.setOnClickListener(v -> { buzz(v); one(t); });
            return c;
        }
        LinearLayout b = row();
        TextView go = button("Dekho", false), yes = button("✓ Pass", false), no = button("✕ Fail", false);
        go.setOnClickListener(v -> { buzz(v); see(t, v); });
        yes.setOnClickListener(v -> { buzz(v); Tests.mark(this, t.id, Tests.PASS, ""); render(); });
        no.setOnClickListener(v -> { buzz(v); Tests.mark(this, t.id, Tests.FAIL, ""); render(); });
        b.addView(go, lp(0, WRAP, 1, 0, 0, 4, 0));
        b.addView(yes, lp(0, WRAP, 1, 4, 0, 4, 0));
        b.addView(no, lp(0, WRAP, 1, 4, 0, 0, 0));
        c.addView(b, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        return c;
    }

    private void one(Tests.Test t) {
        if (!running.isEmpty()) return;
        running = t.id;
        BG.execute(() -> { Tests.run(getApplicationContext(), t); running = ""; Catalog.UI.post(() -> { if (!isDestroyed()) render(); }); });
        render();
    }

    /** Ek ke baad ek, har nateeja turant dikhe. */
    private void auto() {
        running = "auto";
        BG.execute(() -> {
            for (Tests.Test t : Tests.ALL) {
                if (t.check == null) continue;
                running = t.id;
                Tests.run(getApplicationContext(), t);
                Catalog.UI.post(() -> { if (!isDestroyed()) render(); });
            }
            running = "";
            Catalog.UI.post(() -> { if (!isDestroyed()) { render(); Installer.toast(getApplicationContext(), Lang.t("Auto test poore hue")); } });
        });
        render();
    }

    /** Us feature par le jao. Wahan neeche Pass / Fail ki patti rahegi. */
    private void see(Tests.Test t, View v) {
        Tests.active = t.id;
        switch (t.id) {
            case "splash": MainActivity.wantSplash = true; home("home"); break;
            case "tour": MainActivity.wantTour = true; home("home"); break;
            case "card": Cast.demo = demo(); home("home"); break;
            case "cats": home("cats"); break;
            case "search": case "voice": home("search"); break;
            case "page": case "share": if (Catalog.apps.isEmpty()) home("home"); else openDetail(Catalog.apps.get(0), v, null); break;
            case "mine": case "update": home("mine"); break;
            case "restore": go(new Intent(this, MineActivity.class).putExtra("page", MineActivity.BACKUP), v, null, 18, col(R.color.surface), 0); break;
            case "ping": Notify.cast(this, demo()); testBar(); break;
            case "popup": CastView.popup(this, demo(), v); testBar(); break;
            case "channel": CastView.channel(this, v); break;
            case "festival": case "clock": part(7, v); break;
            case "theme": case "faces": case "pin": part(2, v); break;
            case "amoled": case "wall": case "font": case "mood": case "glass": case "tilt": case "tone": case "easy": part(2, v); break;
            case "sound": Sound.play(this, Sound.DONE); v.postDelayed(() -> Sound.play(this, Sound.BADGE), 700); testBar(); break;
            case "live": home("home"); break;
            case "zoom": case "trailer": case "perms": case "compare": case "peek": case "pause": case "night": case "skip": case "old": case "offshare": if (Catalog.apps.isEmpty()) home("home"); else openDetail(Catalog.apps.get(0), v, null); break;
            case "queue": downloads(v); break;
            case "lists": go(new Intent(this, MineActivity.class).putExtra("page", MineActivity.LISTS), v, null, 18, col(R.color.surface), 0); break;
            case "report": case "idle": go(new Intent(this, ReportActivity.class), v, null, 18, col(R.color.surface), 0); break;
            case "rewind": go(new Intent(this, RewindActivity.class), v, null, 18, col(R.color.surface), 0); break;
            case "prize": case "scratch": go(new Intent(this, PrizeActivity.class), v, null, 18, col(R.color.surface), 0); break;
            case "game": go(new Intent(this, GameActivity.class), v, null, 18, col(R.color.surface), 0); break;
            case "guard": case "guardpdf": go(new Intent(this, GuardActivity.class), v, null, 18, col(R.color.surface), 0); break;
            case "soon": go(new Intent(this, SoonActivity.class), v, null, 18, col(R.color.surface), 0); break;
            case "hindi": home("search"); break;
            case "saver": case "beta": part(0, v); break;
            case "finger": case "kids": case "hidden": part(3, v); break;
            case "lock": case "shots": part(3, v); break;
            case "buzz": buzz(v); v.postDelayed(() -> buzz(v), 250); v.postDelayed(() -> buzz(v), 500); testBar(); break;
            case "party": cheer(v); testBar(); break;
            case "turn": case "jump": testBar(); break;
            default: home("home");
        }
    }

    private void home(String to) { JumpActivity.go(this, to); }
    private void part(int n, View v) { go(new Intent(this, SettingsActivity.class).putExtra("part", n), v, null, 18, col(R.color.surface), 0); }

    /** Sirf isi phone me dikhne wala namoona message. */
    private static Cast demo() {
        Cast x = Cast.sample();
        x.countdown = Clock.now() + 3600000L * 26;
        return x;
    }
}
