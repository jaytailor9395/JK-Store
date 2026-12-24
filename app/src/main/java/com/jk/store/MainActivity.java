package com.jk.store;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.InputMethodManager;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.TreeSet;
import java.util.function.BooleanSupplier;
import java.util.function.Function;
import java.util.function.IntConsumer;

public final class MainActivity extends BaseActivity {
    private static final String ALL = "All";
    private LinearLayout list, chips;
    private HorizontalScrollView chipBar;
    private TextView tabHome, tabMine;
    private EditText search;
    private boolean mine, loading, online = true;
    private String category = ALL;
    private long lastRefresh;
    private final List<View> heroIcons = new ArrayList<>();
    private View logo, header, body, tabBar, firstButton;
    private Welcome welcome;
    private Tour tour;
    private boolean busy;         // animation ke dauraan list nahi badalti
    private boolean renderLater;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().setBackgroundDrawableResource(R.color.bg);
        LinearLayout root = column();
        root.setFocusableInTouchMode(true);

        TextView title = text("JK Store", 24, R.color.ink, true);
        LinearLayout header = row();
        Bag.Logo logo = new Bag.Logo(this);
        header.addView(logo, dp(40), dp(40));
        header.addView(title, lp(WRAP, WRAP, 0, 12, 0, 0, 0));

        search = new EditText(this);
        search.setHint("Search apps");
        search.setTextSize(16);
        search.setSingleLine(true);
        search.setTextColor(getColor(R.color.ink));
        search.setHintTextColor(getColor(R.color.muted));
        search.setBackground(box(R.color.surface, 14));
        search.setPadding(dp(16), 0, dp(16), 0);
        search.setImeOptions(android.view.inputmethod.EditorInfo.IME_ACTION_SEARCH);
        search.setOnEditorActionListener((v, id, e) -> {
            ((InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE)).hideSoftInputFromWindow(v.getWindowToken(), 0);
            return true;
        });
        search.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(Editable e) { render(); }
        });
        // Aada phone: height kam hai, isliye search header ke saath ek hi line me.
        boolean low = getResources().getConfiguration().screenHeightDp < 480;
        if (low) header.addView(search, lp(0, dp(50), 1, 24, 0, 0, 0));
        root.addView(header, lp(MATCH, WRAP, 0, 20, low ? 8 : 14, 20, 12));
        if (!low) root.addView(search, lp(MATCH, dp(50), 0, 20, 0, 20, 12));

        chipBar = new HorizontalScrollView(this);
        chipBar.setHorizontalScrollBarEnabled(false);
        chips = row();
        chips.setPadding(dp(20), 0, dp(12), 0);
        chipBar.addView(chips);
        root.addView(chipBar, lp(MATCH, WRAP, 0, 0, 0, 0, 4));

        ScrollView sc = new ScrollView(this);
        list = column();
        list.setPadding(0, 0, 0, dp(24));
        sc.addView(list);
        root.addView(sc, new LinearLayout.LayoutParams(MATCH, 0, 1));

        View line = new View(this);
        line.setBackgroundColor(getColor(R.color.line));
        root.addView(line, MATCH, 1);
        LinearLayout tabs = row();
        tabHome = tab("Home", false);
        tabMine = tab("My apps", true);
        tabs.addView(tabHome, new LinearLayout.LayoutParams(0, dp(56), 1));
        tabs.addView(tabMine, new LinearLayout.LayoutParams(0, dp(56), 1));
        root.addView(tabs, MATCH, WRAP);
        setContentView(root);
        edgeToEdge(root, () -> {
            root.setPadding(edge[0], edge[1], edge[2], 0);
            tabs.setPadding(0, 0, 0, edge[3]); // tab bar ka rang nav bar ke neeche tak
            if (welcome != null) welcome.place();
        });
        if (b != null) mine = b.getBoolean("mine");

        this.logo = logo;
        this.header = title;
        body = sc;
        tabBar = tabs;
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(this);
        boolean fresh = b == null && Compat.animationsOn();
        if (prefs().getInt("terms", 0) < Welcome.TERMS_VERSION) { showWelcome(fresh, b); return; }
        if (!fresh) { body.post(this::startTour); return; }
        render(); // apps ki jagah pehle se pata ho, tabhi udkar sahi baithengi
        busy = true;
        Intro in = new Intro(this);
        overlay(in);
        afterSplash(in::started, px -> play(in, px));
    }

    private SharedPreferences prefs() { return getSharedPreferences("jk", MODE_PRIVATE); }

    private void overlay(View v) { ((ViewGroup) getWindow().getDecorView()).addView(v, MATCH, MATCH); }
    /** Nayi view aur uske neeche ka home, dono ka size tay hone ke baad chalao. */
    private void overlay(View v, Runnable laidOut) {
        v.addOnLayoutChangeListener(new View.OnLayoutChangeListener() {
            @Override public void onLayoutChange(View x, int l, int t, int r, int b, int ol, int ot, int or, int ob) {
                x.removeOnLayoutChangeListener(this);
                x.post(laidOut);
            }
        });
        overlay(v);
    }

    private void drop(View v) { ((ViewGroup) getWindow().getDecorView()).removeView(v); }

    private void afterSplash(BooleanSupplier started, IntConsumer go) {
        Compat.onSplashGone(this, go);
        // Purane Android par, ya jab system splash na dikhe.
        body.postDelayed(() -> { if (!started.getAsBoolean()) go.accept(0); }, Build.VERSION.SDK_INT >= 31 ? 700 : 120);
    }

    private void play(Intro in, int iconPx) {
        in.start(iconPx, logo, heroIcons, Arrays.asList(header, search, chipBar, body, tabBar),
                () -> bars(false, false), () -> { drop(in); ready(); });
    }

    /** Pehli baar: onboarding aur terms. "Agree" ke baad kabhi dobara nahi. */
    private void showWelcome(boolean fresh, Bundle b) {
        welcome = new Welcome(this, new Welcome.Host() {
            @Override public void bars(boolean top, boolean bottom) { MainActivity.this.bars(top, bottom); }
            @Override public void agreed(int iconPx) {
                prefs().edit().putInt("terms", Welcome.TERMS_VERSION).apply();
                Welcome w = welcome;
                welcome = null;
                if (!Compat.animationsOn()) { drop(w); MainActivity.this.bars(false, false); ready(); return; }
                render(); // onboarding ke dauraan list aa chuki hoti hai
                busy = true;
                Intro in = new Intro(MainActivity.this); // isi laal screen aur bag se aage
                overlay(in, () -> { play(in, iconPx); drop(w); });
            }
        });
        overlay(welcome);
        Welcome w = welcome;
        if (fresh) afterSplash(w::entered, w::enter);
        else w.jump(b == null ? 1 : Math.max(1, b.getFloat("page", 1)));
    }

    @Override protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        out.putBoolean("mine", mine);
        if (welcome != null) out.putFloat("page", welcome.position());
    }

    private void ready() {
        busy = false;
        if (renderLater) render();
        body.post(this::startTour);
    }

    private void startTour() {
        if (busy || tour != null || isDestroyed()) return;
        UpdateJob.schedule(getApplicationContext()); // terms maanne ke baad hi
        if (prefs().getBoolean("tour", false)) { askNotifications(); return; }
        busy = true;
        Tour t = new Tour(this, () -> {
            prefs().edit().putBoolean("tour", true).apply();
            Tour old = tour;
            tour = null;
            busy = false;
            body.post(() -> drop(old));
            if (renderLater) render();
            askNotifications();
        });
        tour = t;
        overlay(t, () -> {
            t.add(search, "App dhoondho", "Naam ya category likho, app turant saamne aa jayegi.");
            t.add(heroIcons.isEmpty() ? null : heroIcons.get(0), "App ki poori jaankari", "Icon dabao: screenshots, size aur kya naya hai, sab dikhega.");
            t.add(firstButton, "Ek button, sab kaam", "Yahi button Install, Update aur Open karta hai.");
            t.add(tabMine, "Tumhari apps", "Installed apps aur unki updates yahan milengi.");
            t.start();
        });
    }

    private void askNotifications() {
        if (prefs().getBoolean("asked", false)) return;
        prefs().edit().putBoolean("asked", true).apply();
        Compat.askNotifications(this);
    }

    @Override protected void onResume() {
        super.onResume();
        if (System.currentTimeMillis() - lastRefresh > 60000) refresh();
    }

    @Override public void onBackPressed() {
        if (welcome != null) { if (!welcome.back()) super.onBackPressed(); }
        else if (tour != null) tour.end();
        else if (search.length() > 0) search.setText("");
        else if (mine) { mine = false; render(); }
        else super.onBackPressed();
    }

    private void refresh() {
        loading = true;
        lastRefresh = System.currentTimeMillis();
        render();
        Catalog.refresh(this, ok -> {
            loading = false;
            online = ok;
            if (!ok) lastRefresh = 0;
            if (!isDestroyed()) render();
        });
    }

    private TextView tab(String s, boolean isMine) {
        TextView t = text(s, 14, R.color.muted, true);
        t.setGravity(Gravity.CENTER);
        t.setBackground(box(R.color.bg, 0));
        t.setOnClickListener(v -> { mine = isMine; render(); });
        return t;
    }

    @Override void render() {
        if (busy) { renderLater = true; return; } // udti apps ke neeche se list na badle
        renderLater = false;
        heroIcons.clear();
        firstButton = null;
        clearButtons();
        list.removeAllViews();
        int updates = 0;
        for (App a : Catalog.apps) if (a.hasUpdate(this)) updates++;
        tabHome.setTextColor(getColor(mine ? R.color.muted : R.color.accent));
        tabMine.setTextColor(getColor(mine ? R.color.accent : R.color.muted));
        tabMine.setText(updates > 0 ? "My apps (" + updates + ")" : "My apps");
        tabHome.setSelected(!mine);
        tabMine.setSelected(mine);

        if (!online && !loading) notice("Internet nahi hai. Pichli list dikh rahi hai.", "Retry");
        String q = search.getText().toString().trim().toLowerCase(Locale.ROOT);
        renderChips(q);
        if (mine) renderMine(q); else renderHome(q);
    }

    private void renderChips(String q) {
        TreeSet<String> cats = new TreeSet<>();
        for (App a : Catalog.apps) cats.add(a.category);
        if (!cats.contains(category)) category = ALL;
        chips.removeAllViews();
        chipBar.setVisibility(mine || cats.size() < 2 || !q.isEmpty() ? View.GONE : View.VISIBLE);
        List<String> names = new ArrayList<>(cats);
        names.add(0, ALL);
        for (String n : names) {
            boolean on = n.equals(category);
            TextView c = text(n, 14, on ? R.color.accent : R.color.muted, true);
            c.setGravity(Gravity.CENTER);
            c.setPadding(dp(16), 0, dp(16), 0);
            c.setBackground(box(on ? R.color.accent_soft : R.color.surface, 10));
            c.setOnClickListener(v -> { category = n; render(); });
            chips.addView(c, lp(WRAP, dp(40), 0, 0, 0, 8, 0));
        }
    }

    private boolean matches(App a, String q) {
        return q.isEmpty() || (a.name + " " + a.summary + " " + a.category + " " + a.developer).toLowerCase(Locale.ROOT).contains(q);
    }

    private void renderHome(String q) {
        List<App> show = new ArrayList<>();
        for (App a : Catalog.apps)
            if (matches(a, q) && (!q.isEmpty() || category.equals(ALL) || a.category.equals(category))) show.add(a);
        if (show.isEmpty()) {
            empty(!q.isEmpty() ? "\"" + q + "\" naam ki koi app nahi mili."
                    : loading ? "Apps aa rahi hain…" : "Abhi store me koi app nahi hai.");
            return;
        }
        if (q.isEmpty() && category.equals(ALL)) {
            List<App> fresh = new ArrayList<>(show);
            Collections.sort(fresh, (x, y) -> y.updated.compareTo(x.updated));
            banner(fresh.get(0));
            heading("New and updated");
            HorizontalScrollView hs = new HorizontalScrollView(this);
            hs.setHorizontalScrollBarEnabled(false);
            LinearLayout r = row();
            r.setGravity(Gravity.TOP);
            r.setPadding(dp(20), 0, dp(4), 0);
            for (App a : fresh.subList(0, Math.min(8, fresh.size()))) {
                LinearLayout c = column();
                View ic = icon(a, 104);
                heroIcons.add(ic);
                c.addView(ic, dp(104), dp(104));
                TextView n = text(a.name, 14, R.color.ink, false);
                n.setMaxLines(2);
                c.addView(n, lp(dp(104), WRAP, 0, 0, 8, 0, 0));
                c.addView(text(a.sizeText(), 12, R.color.muted, false));
                c.setOnClickListener(v -> openDetail(a));
                r.addView(c, lp(WRAP, WRAP, 0, 0, 0, 16, 0));
            }
            hs.addView(r);
            list.addView(hs);
        }
        heading(!q.isEmpty() ? "Results" : category.equals(ALL) ? "All apps" : category);
        grid(show, a -> a.summary.isEmpty() ? a.category : a.summary);
    }

    private void autoRow() {
        Switch s = new Switch(this);
        s.setText("Auto update (sirf Wi-Fi par)");
        s.setTextSize(15);
        s.setTextColor(getColor(R.color.ink));
        s.setMinHeight(dp(56));
        s.setPadding(dp(16), 0, dp(12), 0);
        s.setBackground(box(R.color.surface, 14));
        s.setChecked(UpdateJob.autoOn(this));
        s.setOnCheckedChangeListener((v, on) -> prefs().edit().putBoolean("auto", on).apply());
        list.addView(s, lp(MATCH, WRAP, 0, 20, 12, 20, 0));
    }

    private void renderMine(String q) {
        if (q.isEmpty()) autoRow();
        List<App> upd = new ArrayList<>(), have = new ArrayList<>();
        for (App a : Catalog.apps) {
            if (!matches(a, q) || a.installed(this) < 0) continue;
            (a.hasUpdate(this) ? upd : have).add(a);
        }
        if (upd.isEmpty() && have.isEmpty()) {
            empty("JK Store ki koi app is phone me nahi mili.");
            return;
        }
        if (!upd.isEmpty()) {
            LinearLayout r = row();
            r.addView(text("Updates", 18, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
            TextView all = text("Update all", 14, R.color.accent, true);
            all.setGravity(Gravity.CENTER);
            all.setPadding(dp(12), 0, dp(12), 0);
            all.setMinHeight(dp(48));
            all.setOnClickListener(v -> {
                if (!Compat.canInstall(this)) tapInstall(upd.get(0));
                else for (App a : upd) if (a.supported()) Installer.start(this, a);
            });
            r.addView(all);
            list.addView(r, lp(MATCH, WRAP, 0, 20, 12, 8, 0));
            grid(upd, a -> "Version " + a.versionName);
        }
        if (!have.isEmpty()) {
            heading("Installed");
            grid(have, a -> "Version " + a.versionName);
        }
    }

    private void heading(String s) {
        TextView t = text(s, 18, R.color.ink, true);
        list.addView(t, lp(MATCH, WRAP, 0, 20, 20, 20, 12));
    }

    /** store/banners.json khali ho to sabse nayi app apne aap banner ban jaati hai. */
    private void banner(App newest) {
        List<Banner.Item> items = Catalog.banners;
        if (items.isEmpty()) {
            Banner.Item b = new Banner.Item();
            b.pkg = newest.pkg;
            b.title = newest.name;
            b.text = newest.summary.isEmpty() ? "Version " + newest.versionName : newest.summary;
            b.image = "";
            items = Collections.singletonList(b);
        }
        int room = getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(40);
        list.addView(new Banner(this, items, Math.min(room, dp(560)), this::openDetail), lp(MATCH, WRAP, 0, 0, 12, 0, 0));
    }

    /** Phone par 1 line, chaudi screen / tablet par 2 ya 3 saath-saath. */
    private void grid(List<App> apps, Function<App, String> sub) {
        int cols = Math.max(1, Math.min(3, getResources().getConfiguration().screenWidthDp / 340));
        for (int i = 0; i < apps.size(); i += cols) {
            LinearLayout line = row();
            for (int k = i; k < i + cols; k++)
                line.addView(k < apps.size() ? appRow(apps.get(k), sub.apply(apps.get(k))) : new View(this),
                        new LinearLayout.LayoutParams(0, WRAP, 1));
            list.addView(line);
        }
    }

    private View appRow(App a, String sub) {
        LinearLayout r = row();
        r.setPadding(dp(20), dp(10), dp(20), dp(10));
        r.setBackground(box(R.color.bg, 0));
        r.addView(icon(a, 56), dp(56), dp(56));
        LinearLayout m = column();
        m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
        m.addView(oneLine(text(sub, 13, R.color.muted, false)));
        m.addView(oneLine(text((a.ratings > 0 ? App.stars(a.rating) + "  ·  " : "") + a.sizeText(), 13, R.color.muted, false)));
        r.addView(m, lp(0, WRAP, 1, 14, 0, 12, 0));
        TextView action = actionButton(a, false);
        if (firstButton == null) firstButton = action;
        r.addView(action);
        r.setOnClickListener(v -> openDetail(a));
        return r;
    }

    private void openDetail(App a) {
        startActivity(new Intent(this, DetailActivity.class).putExtra("pkg", a.pkg));
    }

    private void empty(String s) {
        TextView t = text(s, 16, R.color.muted, false);
        t.setGravity(Gravity.CENTER);
        list.addView(t, lp(MATCH, WRAP, 0, 32, 96, 32, 0));
    }

    private void notice(String s, String action) {
        LinearLayout r = row();
        r.setBackground(box(R.color.surface, 12));
        r.setPadding(dp(16), dp(4), dp(4), dp(4));
        r.addView(text(s, 14, R.color.ink, false), new LinearLayout.LayoutParams(0, WRAP, 1));
        TextView b = text(action, 14, R.color.accent, true);
        b.setGravity(Gravity.CENTER);
        b.setMinHeight(dp(48));
        b.setPadding(dp(12), 0, dp(12), 0);
        b.setOnClickListener(v -> refresh());
        r.addView(b);
        list.addView(r, lp(MATCH, WRAP, 0, 20, 12, 20, 0));
    }
}
