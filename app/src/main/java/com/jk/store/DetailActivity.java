package com.jk.store;

import android.app.AlertDialog;
import android.os.Bundle;
import android.text.InputFilter;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

public final class DetailActivity extends BaseActivity {
    private LinearLayout body, foot; // foot = neeche tika Install
    private Reviews.Page page;
    private LinearLayout bar;
    private Lively.Heart heart;
    private boolean allPerms, removable, outside;
    private int tone;       // app ke icon ka rang
    private View page0;
    private Film film;
    private android.widget.FrameLayout seat; // page par trailer ki jagah
    private boolean mini;
    private ScrollView page1;
    private final android.view.ViewTreeObserver.OnScrollChangedListener slid = this::float_;

    /** Trailer screen se upar nikla aur chal raha hai: kone me chhota. Wapas aao to apni jagah. */
    private void float_() {
        if (film == null || seat == null || !seat.isAttachedToWindow() || seat.getHeight() == 0) return;
        android.graphics.Rect r = new android.graphics.Rect();
        boolean see = seat.getGlobalVisibleRect(r) && r.height() > 0;
        if (!mini && !see && film.wanted() && Patch.on(this, "mini", true)) dock(true);
        else if (mini && see && r.height() * 2 > seat.getHeight()) dock(false);
    }

    private void dock(boolean small) {
        if (mini == small) return;
        mini = small;
        seat.setMinimumHeight(seat.getHeight());
        ((ViewGroup) film.getParent()).removeView(film);
        film.mini(small);
        if (!small) { seat.addView(film, MATCH, WRAP); seat.setMinimumHeight(0); return; }
        android.widget.FrameLayout.LayoutParams p = new android.widget.FrameLayout.LayoutParams(dp(190), WRAP, Gravity.BOTTOM | Gravity.END);
        p.setMargins(0, 0, edge[2] + dp(14), Math.max(edge[3], foot.getHeight()) + dp(10));
        ((ViewGroup) findViewById(android.R.id.content)).addView(film, p);
        if (Compat.animationsOn()) { film.setScaleX(.6f); film.setScaleY(.6f); film.setAlpha(0); film.animate().scaleX(1).scaleY(1).alpha(1).setDuration(260).start(); }
    }


    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = column();
        TextView back = text("←", 24, R.color.ink, false);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription(Lang.t("Back"));
        back.setBackground(box(R.color.bg, 24));
        back.setOnClickListener(v -> finish());
        bar = row();
        bar.addView(back, dp(48), dp(48));
        root.addView(bar, lp(MATCH, WRAP, 0, 8, 8, 8, 0));
        ScrollView sc = new ScrollView(this);
        body = column();
        body.setPadding(0, dp(8), 0, dp(32));
        sc.addView(body);
        root.addView(sc, new LinearLayout.LayoutParams(MATCH, 0, 1));
        foot = column();
        foot.setPadding(dp(18), dp(8), dp(18), dp(12));
        root.addView(foot, MATCH, WRAP);
        page0 = root;
        page1 = sc;
        sc.getViewTreeObserver().addOnScrollChangedListener(slid);
        setMorph(root, b);
        sc.setClipToPadding(false);
        edgeToEdge(root, () -> {
            // Tablet par text bahut lamba na ho: beech me 720dp tak.
            int spare = Math.max(0, (getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(720)) / 2);
            root.setPadding(edge[0] + spare, edge[1], edge[2] + spare, 0);
            body.setPadding(0, dp(8), 0, dp(24));
            foot.setPadding(dp(18), dp(8), dp(18), dp(12) + edge[3]); // button hamesha saamne
        });
    }

    @Override LinearLayout sheet() { return body; }

    @Override protected void onResume() { super.onResume(); if (film != null) film.front(true); }
    @Override protected void onPause() { super.onPause(); if (film != null) film.front(false); }
    @Override protected void onDestroy() { super.onDestroy(); if (film != null) film.close(isChangingConfigurations()); Images.loud = false; }

    /** Page upar se app ke icon ke rang me halka rangeen. */
    private void paint(App a) {
        if (tone != 0 || !Patch.on(this, "tone", true)) return;
        Images.tone(this, a.icon, t -> {
            if (isDestroyed()) return;
            tone = t;
            int bg = col(R.color.bg);
            android.graphics.Paint k = new android.graphics.Paint();
            k.setShader(new android.graphics.LinearGradient(0, 0, 0, dp(420), new int[] {ActionButton.blend(bg, t, .34f), ActionButton.blend(bg, t, .12f), bg}, null, android.graphics.Shader.TileMode.CLAMP));
            android.graphics.drawable.ShapeDrawable g = new android.graphics.drawable.ShapeDrawable() {
                @Override public void draw(android.graphics.Canvas c) { c.drawRect(getBounds(), k); }
                @Override public void setAlpha(int a) { k.setAlpha(a); invalidateSelf(); }
            };
            for (int i = 0; i < bar.getChildCount(); i++) if (bar.getChildAt(i).getBackground() != null) bar.getChildAt(i).setBackground(new android.graphics.drawable.RippleDrawable(android.content.res.ColorStateList.valueOf(0x22808080), null, circle(-1)));
            page0.setBackground(g);
            if (Compat.animationsOn()) android.animation.ObjectAnimator.ofInt(g, "alpha", 0, 255).setDuration(420).start();
        });
    }

    /** Install, update ya uninstall ke baad Uninstall button sahi rahe; tick aur khushi pehle dikh jaaye. */
    @Override void stateChanged() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null || Installer.state(a.pkg) != Installer.IDLE) return;
        body.postDelayed(() -> {
            if (!isDestroyed() && cover == null && (removable != (a.installed(this) >= 0 && !a.pkg.equals(getPackageName())) || outside != Origin.needs(this, a))) render();
        }, 1400);
    }

    @Override void saveChanged() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a != null && heart != null) heart.set(Shelf.saved(this, a.pkg));
    }

    @Override void render() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null) { finish(); return; }
        clearButtons();
        Notify.clear(this, a.pkg);
        body.removeAllViews();
        foot.removeAllViews();
        tools(a);
        paint(a);

        LinearLayout top = row();
        View ic = icon(a, 100);
        ic.setElevation(dp(6));
        top.addView(ic, dp(100), dp(100));
        top.setClipChildren(false);
        body.setClipChildren(false);
        morphIcon(ic);
        LinearLayout m = column();
        m.addView(text(a.name, 25, R.color.ink, true));
        String by = a.developer.isEmpty() ? a.category : a.developer + "  ·  " + Lang.t(a.category);
        if (!by.isEmpty()) m.addView(text(by, 14, R.color.accent, true), lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        if (a.trial) {
            TextView t = text("Beta version", 12, R.color.on_accent, true);
            t.setBackground(box(R.color.accent, 8));
            t.setPadding(dp(8), dp(2), dp(8), dp(3));
            m.addView(t, lp(WRAP, WRAP, 0, 0, 5, 0, 0));
        }
        LinearLayout ok = row();
        ok.setGravity(Gravity.CENTER_VERTICAL);
        ok.setMinimumHeight(dp(36));
        ok.addView(new Lively.Seal(this), dp(20), dp(20));
        ok.addView(text("JK Verified", 13, R.color.muted, true), lp(WRAP, WRAP, 0, 6, 0, 0, 0));
        ok.setOnClickListener(v -> verified(a));
        m.addView(ok);
        top.addView(m, lp(0, WRAP, 1, 16, 0, 0, 0));
        body.addView(top, lp(MATCH, WRAP, 0, 20, 0, 20, 0));

        LinearLayout facts = row();
        if (a.ratings > 0) fact(facts, App.stars(a.rating), Lang.f("%d reviews", a.ratings));
        fact(facts, a.downloadsText(), "Downloads");
        fact(facts, a.sizeText(), "Size");
        fact(facts, a.versionName, "Version");
        body.addView(facts, lp(MATCH, WRAP, 0, 16, 20, 16, 0));

        LinearLayout acts = row();
        removable = a.installed(this) >= 0 && !a.pkg.equals(getPackageName());
        if (removable) {
            TextView u = text("Uninstall", 14, R.color.accent, true);
            u.setGravity(Gravity.CENTER);
            u.setBackground(box(R.color.surface, 26));
            u.setOnClickListener(v -> Kids.ask(this, () -> Installer.uninstall(this, a)));
            acts.addView(u, lp(0, dp(54), 1, 0, 0, 10, 0));
        }
        if (Origin.needs(this, a)) { // neeche verify wala button hai; do button ek saath na ghoomein
            TextView open = button("Open", false);
            open.setOnClickListener(v -> { buzz(v); Installer.open(this, a); });
            acts.addView(open, new LinearLayout.LayoutParams(0, dp(54), 1));
        } else {
            ActionButton b = (ActionButton) actionButton(a, true);
            b.extra = a.sizeText();
            acts.addView(b, new LinearLayout.LayoutParams(0, dp(54), 1));
        }
        TextView live = progressLine(a);
        live.setGravity(Gravity.CENTER);
        live.setPadding(0, 0, 0, dp(6));
        live.setOnClickListener(v -> downloads(null));
        Skin.Wave wave = new Skin.Wave(this, col(R.color.accent));
        live(() -> wave(wave, a));
        wave(wave, a);
        foot.addView(wave, lp(MATCH, WRAP, 0, 2, 0, 2, 2));
        foot.addView(live, MATCH, WRAP);
        foot.addView(acts, MATCH, WRAP);
        if (a.hasUpdate(this)) {
            TextView size = text(change(a), 13, R.color.muted, true);
            size.setGravity(Gravity.CENTER);
            body.addView(size, lp(MATCH, WRAP, 0, 20, 10, 20, 0));
        }
        if (a.hasUpdate(this)) line("Is update me kya naya hai", v -> Fresh.sheet(this, a));
        else if (a.installed(this) < 0) line((Fit.all(Fit.rows(this, a)) == Fit.YES ? "✓  " : "!  ") + Lang.t(Fit.say(Fit.all(Fit.rows(this, a)))), v -> Fit.sheet(this, a));
        outside = Origin.needs(this, a);
        if (outside) { // bahar se lagi hai: ek tap me JK Store ki ho jaaye
            LinearLayout c = column();
            c.setBackground(box(R.color.surface, 20));
            c.setPadding(dp(18), dp(16), dp(18), dp(16));
            c.addView(text("Ye app JK Store se nahi lagi hai", 17, R.color.ink, true));
            c.addView(text("Ek baar verify karo, tab app poori chalegi aur update bhi milte rahenge. App ka data nahi mitega.", 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 4, 0, 14));
            c.addView(verifyButton(a), lp(MATCH, dp(48), 0, 0, 0, 0, 0));
            body.addView(c, lp(MATCH, WRAP, 0, 20, 16, 20, 0));
        }
        if (!a.video.isEmpty()) trailer(a);
        if (Images.saving(this) && !a.shots.isEmpty()) {
            TextView see = button("Data saver on hai. Photo dikhao", false);
            see.setOnClickListener(v -> { Images.loud = true; render(); });
            body.addView(see, lp(MATCH, WRAP, 0, 20, 20, 20, 0));
        }

        if (!a.shots.isEmpty()) {
            HorizontalScrollView hs = new HorizontalScrollView(this);
            hs.setHorizontalScrollBarEnabled(false);
            LinearLayout r = row();
            r.setPadding(dp(20), 0, dp(8), 0);
            for (int i = 0; i < a.shots.size(); i++) {
                ImageView v = new ImageView(this);
                v.setAdjustViewBounds(true);
                v.setMinimumWidth(dp(130));
                v.setBackgroundColor(col(R.color.surface));
                v.setContentDescription("Screenshot " + (i + 1));
                round(v, 12);
                Images.into(v, a.shots.get(i), dp(480), null);
                int at = i;
                v.setOnClickListener(x -> go(new android.content.Intent(this, ShotsActivity.class).putExtra("shots", a.shots.toArray(new String[0])).putExtra("at", at), v, null, 12, 0xFF000000, 0));
                r.addView(v, lp(ViewGroup.LayoutParams.WRAP_CONTENT, dp(260), 0, 0, 0, 12, 0));
            }
            hs.addView(r);
            body.addView(hs, lp(MATCH, WRAP, 0, 0, 24, 0, 0));
        }
        if (!a.before.isEmpty() && !a.after.isEmpty()) {
            body.addView(text("Pehle aur baad me", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 24, 20, 10));
            body.addView(new Peek(this, a.before, a.after), lp(MATCH, dp(300), 0, 20, 0, 20, 0));
        }
        section("About this app", a.description.isEmpty() ? a.summary : a.description);
        section("What's new", a.whatsNew);
        versions(a);
        perms(a);
        options(a);
        section("Last updated", a.updated.length() >= 10 ? a.updated.substring(0, 10) : a.updated);
        if (Reviews.on()) {
            LinearLayout box = column();
            body.addView(box, lp(MATCH, WRAP, 0, 20, 24, 20, 0));
            reviews(box, a);
        }
        similar(a);
    }

    /** Lehrati line sirf download ke waqt; ruka ho to lehar thami rehti hai. */
    static void wave(Skin.Wave w, App a) {
        int s = Installer.state(a.pkg);
        Installer.Job j = Installer.job(a.pkg);
        boolean on = j != null && s != Installer.IDLE && s != Installer.INSTALLING;
        w.setVisibility(on ? View.VISIBLE : View.GONE);
        if (on) w.set(j.percent() / 100f, s >= 0 && s <= 100);
    }

    /** Upar daayein: save aur share. */
    private void tools(App a) {
        if (heart != null) return;
        bar.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 1));
        heart = new Lively.Heart(this, Shelf.saved(this, a.pkg));
        heart.setBackground(box(R.color.bg, 24));
        heart.setOnClickListener(v -> { buzz(v); save(a); });
        bar.addView(heart, dp(48), dp(48));
        ImageView s = new ImageView(this);
        s.setImageResource(R.drawable.ic_share);
        s.setImageTintList(android.content.res.ColorStateList.valueOf(col(R.color.ink)));
        s.setPadding(dp(12), dp(12), dp(12), dp(12));
        s.setBackground(box(R.color.bg, 24));
        s.setContentDescription(Lang.t("Share"));
        s.setOnClickListener(v -> { buzz(v); share(a); });
        bar.addView(s, dp(48), dp(48));
    }

    private void line(String s, View.OnClickListener go) {
        TextView t = text(Lang.t(s) + "  ›", 14, R.color.accent, true);
        t.setGravity(Gravity.CENTER);
        t.setMinHeight(dp(44));
        t.setOnClickListener(v -> { buzz(v); go.onClick(v); });
        body.addView(t, lp(MATCH, WRAP, 0, 20, 4, 20, -8));
    }

    private void trailer(App a) {
        if (!a.video.contains("youtu")) { // page dobara bane to bhi trailer beech me na toote
            if (film == null) { film = new Film(this, a); film.front(top == this); }
            film.big1 = () -> page1.smoothScrollTo(0, Math.max(0, seat.getTop() - dp(90)));
            film.gone = () -> dock(false);
            int tall = seat == null ? 0 : seat.getHeight();
            seat = new android.widget.FrameLayout(this);
            if (mini) seat.setMinimumHeight(tall);
            else { if (film.getParent() != null) ((ViewGroup) film.getParent()).removeView(film); seat.addView(film, MATCH, WRAP); }
            body.addView(seat, lp(MATCH, WRAP, 0, 20, 20, 20, 0));
            return;
        }
        android.widget.FrameLayout f = new android.widget.FrameLayout(this);
        int t = getColor(INK[Shelf.tone(a.category)]);
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable(android.graphics.drawable.GradientDrawable.Orientation.TL_BR, new int[] {t, ActionButton.blend(t, 0xFF000000, .55f)});
        f.setBackground(g);
        round(f, 18);
        LinearLayout r = row();
        r.setGravity(Gravity.CENTER);
        TextView p = text("▶", 22, R.color.ink, true);
        p.setTextColor(t);
        p.setGravity(Gravity.CENTER);
        p.setBackground(circle(0xFFFFFFFF));
        r.addView(p, dp(52), dp(52));
        TextView w = text("Trailer dekho", 18, R.color.on_brand, true);
        w.setTextColor(0xFFFFFFFF);
        r.addView(w, lp(WRAP, WRAP, 0, 14, 0, 0, 0));
        f.addView(r, MATCH, MATCH);
        f.setOnClickListener(v -> {
            buzz(v);
            try {
                startActivity(new android.content.Intent(android.content.Intent.ACTION_VIEW, android.net.Uri.parse(a.video)));
            } catch (android.content.ActivityNotFoundException e) {
                Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili."));
            }
        });
        body.addView(f, lp(MATCH, dp(120), 0, 20, 20, 20, 0));
    }

    /** Kya maangti hai, saaf shabdon me. */
    private void perms(App a) {
        int[] rest = new int[1];
        java.util.List<Perms.Line> l = Perms.of(this, a, rest);
        if (l == null) return;
        body.addView(text("Ye app kya maangti hai", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 24, 20, 8));
        if (l.isEmpty()) { body.addView(text("Koi khaas permission nahi.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 0)); return; }
        int n = allPerms ? l.size() : Math.min(4, l.size());
        for (Perms.Line x : l.subList(0, n)) {
            LinearLayout r = row(), m = column();
            r.setGravity(Gravity.TOP);
            View dot = new View(this);
            dot.setBackground(circle(col(x.care ? R.color.accent : R.color.line)));
            r.addView(dot, lp(dp(10), dp(10), 0, 2, 6, 12, 0));
            m.addView(text(x.name, 15, R.color.ink, true));
            m.addView(text(x.why, 13, R.color.muted, false));
            r.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
            body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
        if (n < l.size()) {
            TextView more = button("Saari dekho", false);
            more.setOnClickListener(v -> { buzz(v); allPerms = true; render(); });
            body.addView(more, lp(MATCH, WRAP, 0, 20, 2, 20, 0));
        } else if (rest[0] > 0) body.addView(text(Lang.f("Aur %d chhoti takneeki permission", rest[0]), 13, R.color.muted, false), lp(MATCH, WRAP, 0, 44, 0, 20, 0));
    }

    /** Sirf isi app ki pasand. */
    private void options(App a) {
        if (a.pkg.equals(getPackageName())) return;
        body.addView(text("Is app ke liye", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 24, 20, 8));
        long have = a.installed(this);
        if (have >= 0) {
            android.widget.Switch s = new android.widget.Switch(this);
            s.setChecked(!prefs().getBoolean("noauto_" + a.pkg, false));
            tint(s);
            s.setOnCheckedChangeListener((v, on) -> { prefs().edit().putBoolean("noauto_" + a.pkg, !on).apply(); Diary.note("SETTING", a.pkg + " auto update = " + on); });
            opt("Auto download", "Band karoge to sirf ye app pehle se download nahi hogi", s, null);
        }
        if (have >= 0 && have < a.versionCode) {
            boolean skip = a.skipped(this);
            opt(skip ? "Naya version wapas dikhao" : "Ye version mat dikhao", skip ? Lang.f("Version %s chhoda hua hai", a.versionName) : "Agla version aane par phir batayenge", arrow(), v -> {
                if (skip) prefs().edit().remove("skip_" + a.pkg).apply(); else prefs().edit().putLong("skip_" + a.pkg, a.versionCode).apply();
                Notify.clear(this, a.pkg);
                render();
            });
        }
        if (have < a.versionCode && !a.skipped(this) && a.supported() && Installer.state(a.pkg) == Installer.IDLE) {
            boolean on = UpdateJob.night(this).contains(a.pkg), here = Installer.ready(this, a);
            if (!here) opt(on ? "Raat ka download hatao" : "Raat ko download karo", on ? "Aaj raat 1 baje ke baad aayegi" : "Raat 1 baje ke baad aa jayegi, subah bas install", arrow(), v -> {
                UpdateJob.flipNight(getApplicationContext(), a.pkg);
                render();
            });
        }
        opt("Doosri app se tulna karo", "Size, permission aur rating aamne-saamne", arrow(), v -> go(new android.content.Intent(this, CompareActivity.class).putExtra("pkg", a.pkg), v, null, 18, col(R.color.surface), 0));
        opt("List me daalo", "Apni list banao", arrow(), v -> Lists.pick(this, a));
    }

    private TextView arrow() { return text("›", 24, R.color.muted, false); }

    private void opt(String title, String sub, View right, View.OnClickListener tap) {
        setting(title, sub, right, tap);
        ((LinearLayout.LayoutParams) body.getChildAt(body.getChildCount() - 1).getLayoutParams()).setMargins(dp(20), 0, dp(20), dp(8));
    }

    /** Purane version: yahan sirf ek patti, poori list apne page par. App ka page lamba nahi hota. */
    private void versions(App a) {
        if (a.history.isEmpty() || a.history.size() < 2 && a.patches.isEmpty()) return;
        String[] h = a.history.get(0);
        View[] card = new View[1];
        opt("Version history", Lang.f("%d update", a.history.size()) + "  ·  " + Lang.f("%d patch", a.patches.size()) + "  ·  " + Lang.f("Sabse naya %s", h[0]), arrow(),
                v -> go(new android.content.Intent(this, VersionsActivity.class).putExtra("pkg", a.pkg), card[0], null, 18, col(R.color.surface), 0));
        card[0] = body.getChildAt(body.getChildCount() - 1);
        ((LinearLayout.LayoutParams) card[0].getLayoutParams()).setMargins(dp(20), dp(24), dp(20), 0);
    }

    /** Usi category ki baaki apps. */
    private void similar(App a) {
        java.util.List<App> s = new java.util.ArrayList<>();
        for (App x : Catalog.apps) if (x != a && x.category.equals(a.category)) s.add(x);
        if (s.isEmpty()) return;
        java.util.Collections.sort(s, (x, y) -> Long.compare(y.downloads, x.downloads));
        body.addView(text("Aisi hi aur apps", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 28, 20, 12));
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setGravity(Gravity.TOP);
        r.setPadding(dp(20), 0, dp(4), 0);
        for (App x : s.subList(0, Math.min(8, s.size()))) {
            LinearLayout c = column();
            View ic = icon(x, 92);
            c.addView(ic, dp(92), dp(92));
            c.addView(oneLine(text(x.name, 14, R.color.ink, false)), lp(dp(92), WRAP, 0, 0, 8, 0, 0));
            c.addView(text(x.sizeText(), 12, R.color.muted, false));
            c.setOnClickListener(v -> openDetail(x, ic, ic));
            hold(c, x, ic);
            r.addView(c, lp(WRAP, WRAP, 0, 0, 0, 14, 0));
        }
        hs.addView(r);
        body.addView(hs);
    }

    // ---------------------------------------------------------------- rating aur review

    private void reviews(LinearLayout box, App a) {
        if (page == null) {
            box.addView(text("Rating aur reviews", 18, R.color.ink, true));
            box.addView(text("Load ho rahe hain…", 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        } else {
            showReviews(box, a);
        }
        Reviews.load(this, a.pkg, p -> {
            if (isDestroyed()) return;
            if (p != null) page = p;
            box.removeAllViews();
            if (page != null) {
                showReviews(box, a);
                if (getIntent().getBooleanExtra("rate", false)) { // Settings > Rate us
                    getIntent().removeExtra("rate");
                    writeReview(a, page.mine);
                }
                return;
            }
            box.addView(text("Rating aur reviews", 18, R.color.ink, true));
            box.addView(text("Reviews abhi load nahi hue. Internet check karke page dobara kholo.", 14, R.color.muted, false),
                    lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        });
    }

    private void showReviews(LinearLayout box, App a) {
        LinearLayout head = row();
        LinearLayout h = column();
        h.addView(text("Rating aur reviews", 18, R.color.ink, true));
        h.addView(text(page.count == 0 ? Lang.t("Abhi koi review nahi") : App.stars(page.avg) + "  ·  " + Lang.f("%d reviews", page.count),
                14, R.color.muted, false), lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        head.addView(h, new LinearLayout.LayoutParams(0, WRAP, 1));
        if (a.installed(this) >= 0) { // sirf jisne app li hai wahi review de
            TextView w = text(page.mine == null ? "Review likho" : "Badlo", 14, R.color.accent, true);
            w.setGravity(Gravity.CENTER);
            w.setMinHeight(dp(44));
            w.setPadding(dp(16), 0, dp(16), 0);
            w.setBackground(box(R.color.accent_soft, 10));
            w.setOnClickListener(v -> writeReview(a, page.mine));
            head.addView(w);
        }
        box.addView(head);
        if (page.mine != null) oneReview(box, page.mine, true);
        for (Reviews.Review r : page.latest) oneReview(box, r, false);
    }

    private void oneReview(LinearLayout box, Reviews.Review r, boolean mine) {
        LinearLayout c = column();
        c.setPadding(dp(16), dp(12), dp(16), dp(14));
        c.setBackground(box(R.color.surface, 14));
        LinearLayout top = row();
        String who = r.name.isEmpty() ? Lang.t("JK Store user") : r.name;
        top.addView(oneLine(text(mine ? Lang.f("%s (tum)", who) : who, 14, R.color.ink, true)), new LinearLayout.LayoutParams(0, WRAP, 1));
        top.addView(text(r.date, 12, R.color.muted, false));
        c.addView(top);
        TextView s = text("★★★★★".substring(0, r.stars) + "☆☆☆☆☆".substring(r.stars), 14, R.color.accent, false);
        s.setContentDescription(r.stars + " star");
        c.addView(s, lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        if (!r.text.isEmpty()) c.addView(text(r.text, 14, R.color.ink, false), lp(MATCH, WRAP, 0, 0, 4, 0, 0));
        box.addView(c, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
    }

    private void writeReview(App a, Reviews.Review old) {
        LinearLayout c = column();
        c.setPadding(dp(24), dp(8), dp(24), 0);
        LinearLayout stars = row();
        stars.setGravity(Gravity.CENTER);
        int[] pick = {old == null ? 0 : old.stars};
        TextView[] all = new TextView[5];
        Runnable paint = () -> { for (int i = 0; i < 5; i++) all[i].setText(i < pick[0] ? "★" : "☆"); };
        for (int i = 0; i < 5; i++) {
            int n = i + 1;
            all[i] = text("☆", 34, R.color.accent, false);
            all[i].setGravity(Gravity.CENTER);
            all[i].setContentDescription(n + " star");
            all[i].setOnClickListener(v -> { pick[0] = n; paint.run(); });
            stars.addView(all[i], dp(50), dp(56));
        }
        paint.run();
        c.addView(stars, MATCH, WRAP);
        EditText name = field("Naam (chaho to)", old == null ? myName() : old.name, Reviews.MAX_NAME);
        name.setSingleLine(true);
        EditText words = field("App kaisi lagi?", old == null ? "" : old.text, Reviews.MAX_TEXT);
        words.setMinLines(3);
        words.setGravity(Gravity.TOP);
        c.addView(name, lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        c.addView(words, lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        c.addView(text("Naam aur review sabko dikhenge.", 12, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        ScrollView sc = new ScrollView(this);
        sc.addView(c);
        AlertDialog.Builder b = new AlertDialog.Builder(this).setTitle(a.name).setView(sc)
                .setPositiveButton(Lang.t("Bhejo"), null).setNegativeButton(Lang.t("Cancel"), null);
        if (old != null) b.setNeutralButton(Lang.t("Hatao"), (d, w) -> Reviews.delete(this, a.pkg, ok -> sent(ok, "Review hat gaya")));
        AlertDialog d = b.show();
        d.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v -> {
            if (pick[0] == 0) { Installer.toast(getApplicationContext(), Lang.t("Pehle star chuno")); return; }
            d.dismiss();
            Reviews.save(this, a.pkg, pick[0], name.getText().toString().trim(), words.getText().toString().trim(),
                    ok -> sent(ok, "Review lag gaya, shukriya!"));
        });
    }

    private EditText field(String hint, String value, int max) {
        EditText e = new EditText(this);
        e.setHint(Lang.t(hint));
        e.setText(value);
        e.setTextSize(15);
        e.setTextColor(col(R.color.ink));
        e.setHintTextColor(col(R.color.muted));
        e.setFilters(new InputFilter[] {new InputFilter.LengthFilter(max)});
        return e;
    }

    private void sent(boolean ok, String done) {
        Installer.toast(getApplicationContext(), Lang.t(ok ? done : "Nahi ho paya. Internet check karke dobara try karo."));
        if (ok && !isDestroyed()) render();
    }

    private void fact(LinearLayout r, String value, String label) {
        LinearLayout c = column();
        int tone = new int[] {0, 4, 5, 1}[r.getChildCount() % 4];
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(getColor(TINT[tone]));
        g.setCornerRadius(dp(18));
        c.setBackground(g);
        c.setPadding(dp(4), dp(11), dp(4), dp(11));
        TextView v = oneLine(text(value, 16, R.color.ink, true)), l = oneLine(text(label, 12, R.color.ink, false));
        v.setTextColor(ActionButton.blend(getColor(INK[tone]), col(R.color.ink), .3f));
        v.setGravity(Gravity.CENTER);
        l.setGravity(Gravity.CENTER);
        c.addView(v, MATCH, WRAP);
        c.addView(l, MATCH, WRAP);
        r.addView(c, lp(0, WRAP, 1, 4, 0, 4, 0));
    }

    private void section(String title, String s) {
        if (s.isEmpty()) return;
        body.addView(text(title, 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 24, 20, 6));
        TextView t = text(s, 15, R.color.muted, false);
        t.setLineSpacing(0, 1.25f);
        t.setTextIsSelectable(true);
        body.addView(t, lp(MATCH, WRAP, 0, 20, 0, 20, 0));
    }
}
