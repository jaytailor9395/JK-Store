package com.jk.store;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Aage kya aayega: aane wali apps ka trailer, photo, countdown aur "agli kaunsi banau?" ka vote. Dono store/soon.json aur store/vote.json se. */
public final class ComingActivity extends PageActivity {
    static final class Soon { String id, name, text, image, pkg, video; final List<String> shots = new ArrayList<>(); long at; }
    static final class Vote { String id, ask; final List<String> choices = new ArrayList<>(); long to; }

    private static volatile List<Soon> soon = new ArrayList<>();
    private static volatile Vote vote;

    static void parse(JSONArray a, JSONObject v, String base) {
        List<Soon> l = new ArrayList<>();
        for (int i = 0; a != null && i < a.length(); i++) try {
            JSONObject o = a.getJSONObject(i);
            Soon s = new Soon();
            s.id = o.getString("id");
            s.name = o.getString("name");
            s.text = o.optString("text");
            s.pkg = o.optString("app");
            s.image = abs(o.optString("image"), base);
            s.video = abs(o.optString("video"), base);
            if (s.video.contains("youtu")) s.video = ""; // player sirf mp4 chalata hai
            JSONArray p = o.optJSONArray("screenshots");
            for (int k = 0; p != null && k < p.length(); k++) s.shots.add(abs(p.getString(k), base));
            s.at = o.optString("date").isEmpty() ? 0 : Clock.moment(o.getString("date"));
            l.add(s);
        } catch (JSONException | RuntimeException e) {
            Diary.fail("soon", e);
        }
        soon = l;
        Vote x = null;
        if (v != null && !v.optString("ask").isEmpty()) try {
            x = new Vote();
            x.id = v.getString("id");
            x.ask = v.getString("ask");
            JSONArray c = v.getJSONArray("choices");
            for (int i = 0; i < Math.min(8, c.length()); i++) x.choices.add(c.getString(i));
            x.to = v.optString("to").isEmpty() ? Long.MAX_VALUE : Clock.moment(v.getString("to"));
            if (x.choices.size() < 2) x = null;
        } catch (JSONException | RuntimeException e) {
            x = null;
            Diary.fail("vote", e);
        }
        vote = x;
    }

    private static String abs(String u, String base) { return u.isEmpty() || u.startsWith("https://") ? u : base + u; }

    /** Jo store me aa chuki wo hat jaati hai. */
    static List<Soon> list() {
        List<Soon> l = new ArrayList<>();
        for (Soon s : soon) if (s.pkg.isEmpty() || !stored(s.pkg)) l.add(s);
        return l;
    }

    private static boolean stored(String pkg) { for (App a : Catalog.all()) if (a.pkg.equals(pkg)) return true; return false; }
    static boolean voting() { return vote != null && Ledger.now() < vote.to; }
    static boolean any() { return !list().isEmpty() || voting(); }

    /** "Aaye tab batana" dabaya tha aur ab aa gayi: ek khabar. */
    static void tell(Context c) {
        for (Soon s : soon) {
            if (!UpdateJob.prefs(c).getBoolean("soon_" + s.id, false)) continue;
            App a = s.pkg.isEmpty() ? null : Catalog.find(s.pkg);
            if (a == null && (!s.pkg.isEmpty() || s.at == 0 || Ledger.now() < s.at)) continue;
            UpdateJob.prefs(c).edit().remove("soon_" + s.id).apply();
            Notify.plain(c, "soon", Lang.f("%s aa gayi!", s.name), Lang.t("Dekhne ke liye dabao."), a != null ? new Intent(c, DetailActivity.class).putExtra("pkg", a.pkg) : new Intent(c, MainActivity.class));
        }
    }

    private final List<Runnable> clocks = new ArrayList<>();
    private final Runnable tick = new Runnable() { @Override public void run() { for (Runnable r : clocks) r.run(); body.postDelayed(this, 1000); } };

    @Override String title() { return "Aage kya aayega"; }
    @Override protected void onResume() { super.onResume(); body.removeCallbacks(tick); body.post(tick); }
    @Override protected void onPause() { super.onPause(); body.removeCallbacks(tick); }

    @Override void render() {
        body.removeAllViews();
        clocks.clear();
        for (Soon s : list()) card(s);
        if (voting()) vote();
        if (!any()) {
            TextView t = text("Abhi kuch nahi. Nayi khabar yahin aayegi.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 90, 32, 0));
        }
    }

    private void card(Soon s) {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 26));
        round(c, 26);
        if (!s.image.isEmpty() || !s.video.isEmpty()) c.addView(poster(this, s), MATCH, dp(Math.min(300, (roomDp() - 40) * 9 / 16)));
        LinearLayout m = column();
        m.setPadding(dp(18), dp(16), dp(18), dp(18));
        m.setClipToPadding(false); // photo ki line card ke kinare tak
        m.addView(text(s.name, 22, R.color.ink, true));
        if (!s.text.isEmpty()) m.addView(text(s.text, 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 3, 0, 0));
        if (!s.shots.isEmpty()) m.addView(shots(s), lp(MATCH, WRAP, 0, -18, 14, -18, 0));
        if (s.at > 0) {
            LinearLayout r = row();
            TextView[] n = new TextView[4];
            String[] w = {"din", "ghante", "minute", "second"};
            for (int i = 0; i < 4; i++) {
                LinearLayout k = column();
                k.setBackground(box(R.color.bg, 14));
                k.setPadding(0, dp(9), 0, dp(9));
                n[i] = text("0", 22, R.color.accent, true);
                TextView l = oneLine(text(w[i], 11, R.color.muted, false));
                n[i].setGravity(Gravity.CENTER);
                l.setGravity(Gravity.CENTER);
                k.addView(n[i], MATCH, WRAP);
                k.addView(l, MATCH, WRAP);
                r.addView(k, lp(0, WRAP, 1, i == 0 ? 0 : 4, 0, i == 3 ? 0 : 4, 0));
            }
            m.addView(r, lp(MATCH, WRAP, 0, 0, 14, 0, 0));
            Runnable go = () -> {
                long l = Math.max(0, s.at - Ledger.now()) / 1000;
                long[] v = {l / 86400, l / 3600 % 24, l / 60 % 60, l % 60};
                for (int i = 0; i < 4; i++) { String x = String.valueOf(v[i]); if (!x.contentEquals(n[i].getText())) n[i].setText(x); }
            };
            go.run();
            clocks.add(go);
        }
        boolean on = prefs().getBoolean("soon_" + s.id, false);
        TextView b = button(on ? "✓ Aate hi batayenge" : "Aaye tab batana", !on);
        b.setOnClickListener(v -> {
            buzz(v);
            prefs().edit().putBoolean("soon_" + s.id, !on).apply();
            if (!on) Compat.askNotifications(this);
            render();
        });
        m.addView(b, lp(MATCH, WRAP, 0, 0, 14, 0, 0));
        c.addView(m);
        body.addView(c, lp(MATCH, WRAP, 0, 20, 8, 20, 10));
    }

    /** Poster, aur trailer ho to uske kone me button. Home ka card bhi yahi lagata hai. */
    static FrameLayout poster(BaseActivity a, Soon s) {
        FrameLayout f = new FrameLayout(a);
        f.setBackgroundColor(a.col(R.color.accent_soft));
        ImageView i = new ImageView(a);
        i.setScaleType(ImageView.ScaleType.CENTER_CROP);
        Images.into(i, s.image, 1080, null);
        f.addView(i, MATCH, MATCH);
        if (s.video.isEmpty()) return f;
        TextView t = a.text("Trailer dekho", 15, R.color.ink, true);
        t.setContentDescription(s.name + ": " + t.getText());
        t.setText("▶  " + t.getText());
        t.setTextColor(0xFFFFFFFF);
        t.setGravity(Gravity.CENTER);
        t.setMinHeight(a.dp(48));
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(0xD9000000);
        g.setCornerRadius(a.dp(24));
        t.setBackground(new android.graphics.drawable.InsetDrawable(g, 0, a.dp(4), 0, a.dp(4))); // dabne ki jagah 48dp, dikhe 40dp: poster ka naam na dhake
        t.setPadding(a.dp(16), 0, a.dp(18), 0); // background ke baad: InsetDrawable padding badal deta hai
        t.setOnClickListener(v -> {
            a.buzz(v);
            a.go(new Intent(a, ShotsActivity.class).putExtra("video", s.video).putExtra("name", s.name).putExtra("alone", true), v, null, 24, 0xFF000000, 0);
        });
        FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(WRAP, WRAP, Gravity.BOTTOM | Gravity.START);
        p.setMargins(a.dp(10), 0, 0, a.dp(4));
        f.addView(t, p);
        return f;
    }

    private View shots(Soon s) {
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setPadding(dp(18), 0, dp(6), 0);
        for (int i = 0; i < s.shots.size(); i++) {
            ImageView v = new ImageView(this);
            v.setAdjustViewBounds(true);
            v.setMinimumWidth(dp(130));
            v.setBackgroundColor(col(R.color.bg));
            v.setContentDescription(Lang.f("Screenshot %d", i + 1));
            round(v, 12);
            Images.into(v, s.shots.get(i), dp(480), null);
            int at = i;
            v.setOnClickListener(x -> go(new Intent(this, ShotsActivity.class).putExtra("shots", s.shots.toArray(new String[0])).putExtra("at", at), v, null, 12, 0xFF000000, 0));
            r.addView(v, lp(WRAP, dp(140), 0, 0, 0, 12, 0));
        }
        hs.addView(r);
        return hs;
    }

    private void vote() {
        Vote q = vote;
        String mine = prefs().getString("vote_" + q.id, "");
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 26));
        c.setPadding(dp(18), dp(18), dp(18), dp(18));
        c.addView(text(q.ask, 20, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 0, 0, 12));
        for (String s : q.choices) {
            boolean on = s.equals(mine);
            TextView t = text(on ? "✓  " + s : s, 16, on ? R.color.on_accent : R.color.ink, true);
            t.setGravity(Gravity.CENTER_VERTICAL);
            t.setMinHeight(dp(52));
            t.setPadding(dp(16), 0, dp(16), 0);
            t.setBackground(box(on ? R.color.accent : R.color.bg, 16));
            t.setSelected(on);
            t.setOnClickListener(v -> { buzz(v); prefs().edit().putString("vote_" + q.id, s).apply(); render(); });
            c.addView(t, lp(MATCH, WRAP, 0, 0, 0, 0, 8));
        }
        if (!mine.isEmpty() && !Catalog.whatsapp.isEmpty()) {
            TextView b = button("WhatsApp par vote bhejo", true);
            b.setOnClickListener(v -> {
                buzz(v);
                try {
                    startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://wa.me/" + Catalog.whatsapp + "?text=" + Uri.encode("JK Store vote\n" + q.ask + "\n→ " + mine))));
                } catch (android.content.ActivityNotFoundException e) {
                    Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili."));
                }
            });
            c.addView(b, lp(MATCH, WRAP, 0, 0, 6, 0, 0));
        }
        c.addView(text("Vote WhatsApp par jaata hai. Kul ginti server judne ke baad yahan dikhegi.", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 8, 20, 10));
    }
}
