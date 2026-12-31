package com.jk.store;

import android.content.ClipData;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.net.Uri;
import android.os.Bundle;
import android.text.Editable;
import android.text.InputFilter;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;

/** Login nahi: naam aur rang sirf isi phone me rehte hain. Upar chamakta JK card, jo photo banakar bheja ja sakta hai. */
public final class ProfileActivity extends PageActivity {
    static final String FILE = "JK-Card.png";
    private static final int[] MARK = {R.drawable.ic_update, R.drawable.ic_star, R.drawable.ic_apps, R.drawable.ic_heart, R.drawable.ic_fire, R.drawable.ic_pack};
    private EditText name;
    private FrameLayout seat;
    private Tilt tilt;
    private boolean edit;

    @Override String title() { return "Profile"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        edit = b == null ? myName().isEmpty() : b.getBoolean("edit");
        tilt = new Tilt(this);
        ImageView pen = new ImageView(this);
        pen.setImageResource(R.drawable.ic_edit);
        pen.setImageTintList(android.content.res.ColorStateList.valueOf(col(R.color.ink)));
        pen.setPadding(dp(12), dp(12), dp(12), dp(12));
        pen.setBackground(box(R.color.bg, 24));
        pen.setContentDescription(Lang.t("Naam aur rang badlo"));
        pen.setOnClickListener(v -> { buzz(v); edit = !edit; render(); });
        head.addView(pen, dp(48), dp(48));
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putBoolean("edit", edit); }

    @Override protected void onResume() { super.onResume(); if (Patch.on(this, "tilt", true) && Compat.animationsOn()) tilt.on(); }
    @Override protected void onPause() { super.onPause(); tilt.off(); }

    @Override void render() {
        if (name != null) name.clearFocus();
        body.removeAllViews();
        body.setClipChildren(false);
        seat = new FrameLayout(this);
        seat.setClipChildren(false);
        body.addView(seat, lp(MATCH, WRAP, 0, 20, 10, 20, 0));
        showCard();
        if (edit) editor();
        TextView send = button("Card share karo", true);
        send.setBackground(box(R.color.accent, 26));
        send.setOnClickListener(v -> { buzz(v); send(); });
        body.addView(send, lp(MATCH, dp(52), 0, 20, 18, 20, 4));

        int have = 0, won = 0;
        for (App a : Catalog.apps) if (a.installed(this) >= 0) have++;
        int[] now = Shelf.progress(this);
        for (int i = 0; i < now.length; i++) if (now[i] >= Shelf.GOAL[i]) won++;
        LinearLayout r1 = row(), r2 = roomDp() >= 600 ? r1 : row();
        stat(r1, R.drawable.ic_star, Ledger.points(this), "Points", 4);
        stat(r1, R.drawable.ic_update, have, "JK apps", 0);
        stat(r2, R.drawable.ic_fire, Ledger.streak(this), "Din lagataar", 5);
        stat(r2, R.drawable.ic_trophy, won, "Badge", 1);
        body.addView(r1, lp(MATCH, WRAP, 0, 15, 8, 15, 0));
        if (r2 != r1) body.addView(r2, lp(MATCH, WRAP, 0, 15, 0, 15, 0));
        badges(now, won);
        pages();
        games();
    }

    private void showCard() {
        seat.removeAllViews();
        IdCard c = new IdCard(this, true, false);
        c.setContentDescription(null);
        c.setOnClickListener(v -> { if (!edit) { buzz(v); edit = true; render(); } });
        seat.addView(c, MATCH, WRAP);
        morphIcon(c.face);
        tilt.cards(c);
    }

    private void editor() {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 24));
        c.setPadding(dp(16), dp(14), dp(16), dp(14));
        c.addView(text("Tumhara naam", 13, R.color.muted, true), lp(MATCH, WRAP, 0, 2, 0, 0, 6));
        name = new EditText(this);
        name.setHint(Lang.t("Naam likho"));
        name.setText(myName());
        name.setSingleLine(true);
        name.setTextSize(16);
        name.setTextColor(col(R.color.ink));
        name.setHintTextColor(col(R.color.muted));
        name.setBackground(box(R.color.bg, 14));
        name.setPadding(dp(16), 0, dp(16), 0);
        name.setFilters(new InputFilter[] {new InputFilter.LengthFilter(Reviews.MAX_NAME)});
        name.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(Editable e) {
                prefs().edit().putString("name", e.toString().trim()).apply();
                showCard();
            }
        });
        c.addView(name, MATCH, dp(52));
        // keyboard khulte hi likhne ki jagah aur card ka naam dono dikhein
        name.setOnFocusChangeListener((v, on) -> { if (on) for (int wait : new int[] {350, 800}) body.postDelayed(() -> { if (!isDestroyed() && name.hasFocus()) scroll.smoothScrollTo(0, Math.max(0, c.getTop() - dp(130))); }, wait); });
        LinearLayout colors = row();
        for (int i = 0; i < FACES.length; i++) {
            int n = i;
            FrameLayout hit = new FrameLayout(this);
            View dot = new View(this);
            dot.setBackground(circle(FACES[i]));
            hit.addView(dot, new FrameLayout.LayoutParams(dp(30), dp(30), Gravity.CENTER));
            hit.setContentDescription("Rang " + (i + 1));
            hit.setOnClickListener(v -> { buzz(v); prefs().edit().putInt("face", n).apply(); showCard(); });
            colors.addView(hit, new LinearLayout.LayoutParams(0, dp(48), 1));
        }
        c.addView(colors, lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        c.addView(text("Login ki zaroorat nahi. Naam aur rang sirf isi phone me rehte hain. Review likhte waqt yahi naam pehle se bhara milega.",
                13, R.color.muted, false), lp(MATCH, WRAP, 0, 2, 6, 2, 0));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 18, 20, 0));
    }

    /** JK ki games khud batati hain: level, rank, pichhle match. Jawab dheere aaye to page ruke nahi. */
    private void games() {
        int at = body.getChildCount();
        GameCard.all(this, list -> {
            if (isDestroyed() || list.isEmpty() || body.getChildCount() < at) return;
            LinearLayout box = column();
            box.addView(text("Khel ka profile", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 20, 20, 4));
            int sum = 0;
            for (GameCard g : list) sum += g.level;
            box.addView(text(Lang.f("Saari games ka kul level: %d", sum), 13, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 10));
            for (GameCard g : list) {
                LinearLayout r = row(), m = column();
                r.setBackground(box(R.color.surface, 22));
                r.setPadding(dp(14), dp(12), dp(16), dp(12));
                View ic = g.face(this, 48);
                r.addView(ic, dp(48), dp(48));
                m.addView(oneLine(text(g.name, 16, R.color.ink, true)));
                m.addView(oneLine(text(g.line(), 13, R.color.muted, false)));
                r.addView(m, lp(0, WRAP, 1, 14, 0, 10, 0));
                r.addView(text("›", 24, R.color.muted, false));
                r.setOnClickListener(v -> go(new Intent(this, MatchesActivity.class).putExtra("who", g.who), r, ic, 22, col(R.color.surface), 0));
                box.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
            }
            body.addView(box, Math.min(at, body.getChildCount()), new LinearLayout.LayoutParams(MATCH, WRAP));
        });
    }

    private void pages() {
        for (String[] x : new String[][] {{"Inaam", Lang.f("%d points  ·  %d din lagataar", Ledger.points(this), Ledger.streak(this))}, {"Meri report", "Mahine ka hisaab aur JK Rewind"}}) {
            boolean prize = x[0].equals("Inaam");
            setting(x[0], x[1], text("›", 24, R.color.muted, false), v -> go(new Intent(this, prize ? PrizeActivity.class : ReportActivity.class), v, null, 18, col(R.color.surface), 0));
            ((LinearLayout.LayoutParams) body.getChildAt(body.getChildCount() - 1).getLayoutParams()).setMargins(dp(20), dp(prize ? 14 : 0), dp(20), dp(8));
        }
    }

    /** Mile hue rang me, baaki par taala; dabao to kaise milega. */
    private void badges(int[] now, int won) {
        LinearLayout c = column(), top = row();
        c.setBackground(box(R.color.surface, 26));
        c.setPadding(dp(16), dp(16), dp(16), dp(12));
        top.addView(text("Mere badge", 18, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
        top.addView(text(Lang.f("%d me se %d", now.length, won), 14, R.color.muted, false));
        c.addView(top);
        Skin.Wave w = new Skin.Wave(this, col(R.color.accent));
        c.addView(w, lp(MATCH, WRAP, 0, 0, 10, 0, 10));
        w.set(won / (float) now.length, false);
        int cols = roomDp() >= 600 ? 6 : 3;
        LinearLayout line = null;
        for (int i = 0; i < now.length; i++) {
            boolean got = now[i] >= Shelf.GOAL[i];
            int n = i;
            LinearLayout k = column();
            k.setGravity(Gravity.CENTER_HORIZONTAL);
            k.setPadding(dp(2), dp(8), dp(2), dp(8));
            k.addView(Skin.badge(this, got ? MARK[i] : R.drawable.ic_lock, got ? getColor(INK[i]) : col(R.color.line), got ? getColor(Skin.ON[i]) : col(R.color.muted), 56), dp(56), dp(56));
            TextView t = text(Shelf.BADGES[i], 13, got ? R.color.ink : R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            t.setMaxLines(2);
            k.addView(t, lp(MATCH, WRAP, 0, 0, 7, 0, 0));
            if (!got) { TextView q = text(now[i] + "/" + Shelf.GOAL[i], 12, R.color.muted, false); q.setGravity(Gravity.CENTER); k.addView(q, MATCH, WRAP); }
            k.setOnClickListener(v -> { buzz(v); Installer.toast(getApplicationContext(), Lang.t(Shelf.BADGES[n]) + ": " + Lang.t(got ? "Mil gaya!" : Shelf.HOW[n])); });
            if (i % cols == 0) { c.addView(line = row(), MATCH, WRAP); line.setGravity(Gravity.TOP); }
            line.addView(k, new LinearLayout.LayoutParams(0, WRAP, 1));
        }
        body.addView(c, lp(MATCH, WRAP, 0, 20, 7, 20, 0));
    }

    private void stat(LinearLayout r, int icon, int n, String label, int tone) {
        int tint = getColor(TINT[tone]), ink = getColor(INK[tone]);
        LinearLayout c = row(), m = column();
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(tint);
        g.setCornerRadius(dp(22));
        c.setBackground(g);
        c.setPadding(dp(13), dp(13), dp(10), dp(13));
        c.addView(Skin.badge(this, icon, ink, getColor(Skin.ON[tone]), 42), dp(42), dp(42));
        m.addView(text(String.valueOf(n), 21, R.color.ink, true));
        m.addView(text(label, 13, R.color.ink, false));
        c.addView(m, lp(0, WRAP, 1, 12, 0, 0, 0));
        r.addView(c, lp(0, MATCH, 1, 5, 5, 5, 5));
    }

    // ---------------------------------------------------------------- photo

    /** 1080 x 1080: beech me card, neeche JK Store. Naam, level aur points ke siwa kuch nahi jaata. */
    private void send() {
        int s = 1080, w = dp(340);
        IdCard c = new IdCard(this, true, true);
        c.measure(View.MeasureSpec.makeMeasureSpec(w, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED));
        c.layout(0, 0, w, c.getMeasuredHeight());
        Bitmap b = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888);
        Canvas k = new Canvas(b);
        int tone = FACES[Math.max(0, Math.min(FACES.length - 1, prefs().getInt("face", 0)))];
        k.drawColor(ActionButton.blend(tone, 0xFFFFFFFF, .86f));
        Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        p.setColor(ActionButton.blend(tone, 0xFFFFFFFF, .76f));
        Skin.shade(k, 560, 610, 640, p);
        float z = 940f / w, y = 470 - c.getMeasuredHeight() * z / 2;
        k.save();
        k.translate(70, y);
        k.scale(z, z);
        c.draw(k);
        k.restore();
        p.setStyle(Paint.Style.FILL);
        p.setTextAlign(Paint.Align.CENTER);
        p.setTypeface(BOLD);
        p.setTextSize(58);
        p.setColor(0xFF1D1917);
        k.drawText("JK Store", 540, 925, p);
        p.setTypeface(PLAIN);
        p.setTextSize(36);
        p.setColor(0xFF4A423D);
        k.drawText(Lang.t("JK ki saari apps, ek jagah"), 540, 985, p);
        try (FileOutputStream out = new FileOutputStream(new File(getCacheDir(), FILE))) {
            b.compress(Bitmap.CompressFormat.PNG, 100, out);
        } catch (IOException e) {
            Diary.fail("card", e);
            Installer.toast(getApplicationContext(), Lang.t("Nahi ho paya. Phone me jagah dekho."));
            return;
        }
        Uri u = ApkProvider.me(this);
        Intent i = new Intent(Intent.ACTION_SEND).setType("image/png").putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        i.setClipData(ClipData.newRawUri("JK Card", u));
        startActivity(Intent.createChooser(i, Lang.t("Share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
    }
}
