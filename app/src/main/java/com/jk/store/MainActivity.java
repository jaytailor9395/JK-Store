package com.jk.store;

import android.animation.ObjectAnimator;
import android.content.Context;
import android.content.Intent;
import android.content.res.ColorStateList;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.os.Build;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.animation.OvershootInterpolator;
import android.view.inputmethod.InputMethodManager;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.lang.ref.WeakReference;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.function.BooleanSupplier;
import java.util.function.IntConsumer;

public final class MainActivity extends BaseActivity {
    private static final String ALL = "All";
    static final int HOME = 0, CATS = 1, SEARCH = 2, MINE = 3, SETTINGS = 4;
    private LinearLayout list, chips;
    private HorizontalScrollView chipBar;
    private NavBar nav;
    private FrameLayout bell, face;
    private int unread, tab = HOME;
    private EditText search;
    private LinearLayout searchRow;
    private Dock pill;
    private View dock;
    static String jump; // widget, shortcut ya link se kahan jaana hai
    private boolean loading, online = true;
    private String category = ALL;
    private long lastRefresh;
    private final List<View> heroIcons = new ArrayList<>();
    private View logo;
    private Pull body;
    private List<View> heads;
    private Intro intro;
    private boolean launched, guide;
    private Tour tour;
    private boolean busy;         // animation ke dauraan list nahi badalti
    private boolean renderLater;
    private boolean picking;      // My apps: kaunsi update karni hai, chun rahe hain
    private final Set<String> picked = new HashSet<>();
    private int working;
    private static WeakReference<MainActivity> live = new WeakReference<>(null);
    static boolean wantTour, wantSplash;
    private Festive.Air air;
    private Tilt tilt;
    private int taps;
    private final int patch = Patch.now.n; // jis patch ke saath ye page bana
    private boolean waiting;

    @Override protected void onPause() { super.onPause(); tilt.off(); }

    @Override LinearLayout sheet() { return list; }

    /** Settings me rang, bhasha ya theme badli to peeche wala home bhi turant badle. */
    static void relook() {
        MainActivity m = live.get();
        if (m != null && !m.isDestroyed()) m.recreate();
    }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        live = new WeakReference<>(this);
        getWindow().setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(col(R.color.bg)));
        LinearLayout roof = column(); // header, toran aur search: sheeshe ke peeche se list guzarti hai
        FrameLayout root = new FrameLayout(this) {
            @Override protected void onMeasure(int w, int h) {
                super.onMeasure(w, h);
                int t = roof.getMeasuredHeight(), b = nav.getVisibility() == GONE ? 0 : nav.getMeasuredHeight();
                if (body.getPaddingTop() == t && body.getPaddingBottom() == b) return;
                body.setPadding(0, t, 0, b);
                super.onMeasure(w, h);
            }
        };
        root.setFocusableInTouchMode(true);
        Compat.noShade(root);

        TextView title = oneLine(text("JK Store", 24, R.color.ink, true));
        LinearLayout header = row();
        header.setClipChildren(false); // tahevar ki topi logo se thodi bahar, header ke andar hi
        header.setClipToPadding(false);
        Bag.Logo logo = new Bag.Logo(this);
        header.addView(logo, dp(40), dp(40));
        header.addView(title, lp(0, WRAP, 1, 12, 0, 0, 0));
        LinearLayout corner = row();
        dock = new View(this); // scroll karte hi search patti yahan aakar gol button ban jaati hai
        corner.addView(dock, dp(44), dp(44));
        bell = new FrameLayout(this);
        bell.setOnClickListener(v -> go(new Intent(this, NotificationsActivity.class), v, null, 24, col(R.color.bg), 0));
        corner.addView(bell, dp(48), dp(48));
        face = new FrameLayout(this);
        face.setPadding(dp(6), dp(6), dp(6), dp(6));
        face.setContentDescription(Lang.t("Profile"));
        face.setOnClickListener(v -> Kids.ask(this, () -> openProfile(face.getChildAt(0), face.getChildAt(0), 18)));
        corner.addView(face, dp(48), dp(48));
        header.addView(corner);

        search = new EditText(this);
        search.setHint(Lang.t("Search apps"));
        search.setTextSize(16);
        search.setSingleLine(true);
        search.setTextColor(col(R.color.ink));
        search.setHintTextColor(col(R.color.muted));
        search.setBackground(null);
        search.setPadding(dp(16), 0, dp(4), 0);
        search.setImeOptions(android.view.inputmethod.EditorInfo.IME_ACTION_SEARCH);
        search.setOnEditorActionListener((v, id, e) -> {
            ((InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE)).hideSoftInputFromWindow(v.getWindowToken(), 0);
            Shelf.searched(this, search.getText().toString());
            return true;
        });
        search.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(Editable e) { render(); }
        });
        boolean low = getResources().getConfiguration().screenHeightDp < 480; // aada phone
        header.setPadding(dp(20), dp(low ? 4 : 10), dp(14), dp(low ? 4 : 10));
        roof.addView(header, MATCH, WRAP);
        if (fest >= 0) roof.addView(new Festive.Toran(this, fest), lp(MATCH, dp(low ? 22 : 32), 0, 0, 0, 0, low ? 0 : 4));
        searchRow = row();
        searchRow.setBackground(box(R.color.surface, 25));
        searchRow.addView(search, lp(0, dp(50), 1, 0, 0, 0, 0));
        ImageView mic = new ImageView(this);
        mic.setImageResource(R.drawable.ic_mic);
        mic.setImageTintList(ColorStateList.valueOf(col(R.color.accent)));
        mic.setPadding(dp(13), dp(13), dp(13), dp(13));
        mic.setContentDescription(Lang.t("Bol kar dhoondho"));
        mic.setOnClickListener(v -> voice());
        searchRow.addView(mic, dp(50), dp(50));
        roof.addView(searchRow, lp(MATCH, WRAP, 0, 20, 0, 20, 8));

        chipBar = new HorizontalScrollView(this);
        chipBar.setHorizontalScrollBarEnabled(false);
        chips = row();
        chips.setPadding(dp(20), 0, dp(12), 0);
        chipBar.addView(chips);

        Pull sc = new Pull(this);
        sc.refresh = this::refresh;
        list = column();
        list.setPadding(0, 0, 0, dp(24));
        sc.addView(list);
        body = sc;
        sc.setClipToPadding(false);
        root.addView(sc, MATCH, MATCH);
        roof.setClipChildren(false);
        roof.setClickable(true); // sheeshe ke peeche ki app galti se na dabe
        root.addView(roof, new FrameLayout.LayoutParams(MATCH, WRAP, Gravity.TOP));
        nav = new NavBar(this, new String[] {"Home", "Category", "Search", "My apps", "Settings"},
                new int[] {R.drawable.ic_home, R.drawable.ic_cats, R.drawable.ic_search, R.drawable.ic_apps, R.drawable.ic_settings}, low, this::pick);
        nav.setClickable(true);
        root.addView(nav, new FrameLayout.LayoutParams(MATCH, WRAP, Gravity.BOTTOM));
        Glass g1 = new Glass(this, roof, list, true), g2 = new Glass(this, nav, list, false);
        roof.setBackground(g1);
        nav.setBackground(g2);
        sc.moved = () -> {
            if (pill != null) pill.place();
            g1.invalidateSelf();
            g2.invalidateSelf();
        };
        tilt = new Tilt(this);
        FrameLayout stage = new FrameLayout(this) {
            @Override protected void onLayout(boolean c, int l, int t, int x, int y) {
                super.onLayout(c, l, t, x, y);
                pill.place();
            }
        };
        stage.addView(root, MATCH, MATCH);
        stage.addView(pill = new Dock(this, dock, sc, () -> { buzz(pill); pick(SEARCH); }, this::voice), dp(10), dp(10));
        if (fest >= 0) stage.addView(air = new Festive.Air(this, fest), MATCH, MATCH);
        setContentView(stage);
        edgeToEdge(root, () -> {
            root.setPadding(edge[0], 0, edge[2], 0);
            header.setPadding(dp(20), dp(low ? 4 : 10) + edge[1], dp(14), dp(low ? 4 : 10));
            boolean keyboard = edge[3] > dp(150);
            nav.setVisibility(keyboard ? View.GONE : View.VISIBLE); // keyboard ke waqt results ko jagah
            if (keyboard) root.setPadding(edge[0], 0, edge[2], edge[3]);
            nav.setPadding(0, 0, 0, edge[3]); // tab bar ka rang nav bar ke neeche tak
        });
        if (b != null) {
            tab = b.getInt("tab");
            sc.post(() -> sc.scrollTo(0, b.getInt("scroll")));
        }

        this.logo = logo;
        logo.setOnClickListener(v -> { if (++taps % 7 == 0) go(new Intent(this, GameActivity.class), v, null, 12, col(R.color.brand), 0); }); // chhupa hua khel
        heads = Arrays.asList(title, corner);
        body = sc;
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(this);
        boolean fresh = b == null && !locked(this);
        boolean ask = prefs().getInt("terms", 0) < Legal.VERSION;
        if (ask || fresh) splash(ask, fresh); else body.post(this::startTour);
    }

    /** ask: terms par Continue chahiye; fresh: poora drishya, warna seedha ruka hua. Continue ke baad seedha home. */
    private void splash(boolean ask, boolean fresh) {
        render(); // neeche ka home pehle se taiyar
        busy = true;
        intro = new Intro(this, ask, new Intro.Host() {
            @Override public void agreed() { prefs().edit().putInt("terms", Legal.VERSION).putLong("terms_at", System.currentTimeMillis()).apply(); }
            @Override public void calm() { settle(); }
            @Override public void bars(boolean bottomDark) { MainActivity.this.bars(false, bottomDark); }
            @Override public void end() {
                Intro old = intro;
                intro = null;
                drop(old);
                ready();
            }
        });
        Intro in = intro;
        if (fresh && launched) { overlay(in, () -> in.start(0, false, logo, under())); return; } // "Splash dobara dekho"
        launched = true;
        if (fresh) { overlay(in); afterSplash(in::started, px -> in.start(px, false, logo, under())); }
        else overlay(in, () -> in.start(0, true, logo, under()));
    }

    private List<View> under() { return Arrays.asList(heads.get(0), heads.get(1), pill, body, nav); }

    /** Splash ruka hua hai, tabhi nayi list home par rakh do: morph ke beech me jhatka na lage. */
    private void settle() {
        if (!renderLater) return;
        busy = false;
        render();
        busy = true;
        for (View v : under()) v.setAlpha(0);
    }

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

    @Override protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        out.putInt("tab", tab);
        out.putInt("scroll", body.getScrollY());
    }

    @Override boolean covered() { return super.covered() || busy || tour != null || shut != null; }

    private void ready() {
        busy = false;
        testBar();
        if (renderLater) render();
        if (closed()) return;
        body.post(this::startTour);
    }

    private void startTour() {
        if (busy || tour != null || isDestroyed()) return;
        UpdateJob.schedule(getApplicationContext()); // terms maanne ke baad hi
        if (!guide) { // pehli baar bhi seedha home; tour sirf Settings > App ka tour se
            if (!prefs().getBoolean("tour", false)) prefs().edit().putBoolean("tour", true).apply();
            askNotifications();
            jump();
            popup();
            return;
        }
        guide = false;
        busy = true;
        testBar();
        Tour t = new Tour(this, () -> {
            Tour old = tour;
            tour = null;
            busy = false;
            testBar();
            body.post(() -> drop(old));
            if (renderLater) render();
            askNotifications();
        });
        tour = t;
        overlay(t, () -> {
            t.add(heroIcons.isEmpty() ? null : heroIcons.get(0), "App ki poori jaankari", "Icon dabao: screenshots, size aur kya naya hai, sab dikhega.");
            t.add(firstButton, "Ek button, sab kaam", "Yahi button Install, Update aur Open karta hai.");
            t.add(bell, "Nayi khabar", "Nayi app ya naya version aate hi ghanti par nishan aayega.");
            t.add(nav.tab(CATS), "Category", "Har tarah ki apps alag-alag dabbe me.");
            t.add(nav.tab(SEARCH), "App dhoondho", "Naam likho ya category chuno.");
            t.add(nav.tab(MINE), "Tumhari apps", "Installed apps aur unki updates yahan milengi.");
            t.add(nav.tab(SETTINGS), "Apni pasand", "Bhasha, rang, theme aur updates yahan se badlo.");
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
        if (Patch.on(this, "tilt", true) && Compat.animationsOn()) tilt.on();
        if (System.currentTimeMillis() - lastRefresh > 60000) refresh();
        if (intro != null) { intro.resume(); return; } // Terms ya Privacy padh kar wapas
        if (closed() || festMoved() || patched()) return;
        if (wantSplash) { wantSplash = false; body.post(this::replaySplash); }
        if (wantTour) { wantTour = false; replayTour(); }
        Compat.shortcuts(this);
        jump();
    }

    @Override public void onBackPressed() {
        if (shielded()) super.onBackPressed();
        else if (shut != null) moveTaskToBack(true);
        else if (tour != null) tour.end();
        else if (cover != null) cover.close();
        else if (tab == SEARCH && search.length() > 0) search.setText("");
        else if (picking) { picking = false; render(); }
        else if (tab != HOME) pick(HOME);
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
            if (isDestroyed()) return;
            if (!ok && Catalog.apps.isEmpty()) body.postDelayed(() -> { if (!isDestroyed() && visible() && !loading && Catalog.apps.isEmpty()) refresh(); }, 8000); // pehli baar internet der se aaya
            body.done();
            Ledger.visit(this);
            if (BuildConfig.DEBUG && prefs().getInt("test_crash", 0) > 0) { // sirf test build: patch ka crash wala bachav
                prefs().edit().putInt("test_crash", prefs().getInt("test_crash", 0) - 1).commit();
                throw new IllegalStateException("test crash");
            }
            if (closed() || festMoved() || patched()) return;
            render();
            jump();
            popup();
        });
    }

    /** Server se tareekh aayi aur tahevar shuru ya khatam hua: app naye roop me. Animation ke beech me nahi. */
    private boolean festMoved() {
        if (isDestroyed() || Fest.now(this) == fest) return false;
        if (busy || tour != null || cover != null) {
            body.postDelayed(this::festMoved, 1500);
            return false;
        }
        recreate();
        return true;
    }

    private Shut shut;

    /** Kaam chal raha ho to poori screen ka parda. Chalte download peeche poore hote hain; khatam hote hi khud hat jaata hai. */
    private boolean closed() {
        boolean on = Shut.on() && !busy && intro == null && tour == null;
        if (shut != null && (!on || !shut.same())) { drop(shut); shut = null; }
        if (on && shut == null) {
            if (cover != null) cover.close();
            overlay(shut = new Shut(this, this::refresh));
        }
        if (shut != null) shut.again.setText(Lang.t("Dobara dekho"));
        return on;
    }

    /** Naya patch aaya: home naye shabd aur rang me. Animation ya kisi khule page ke beech me nahi. */
    private boolean patched() {
        if (isDestroyed() || Patch.now.n == patch) return false;
        if (busy || tour != null || cover != null || !hasWindowFocus() || search.length() > 0) {
            if (!waiting) { waiting = true; body.postDelayed(() -> { waiting = false; if (visible()) patched(); }, 1500); }
            return false;
        }
        Installer.toast(getApplicationContext(), Lang.f("Patch %d lag gaya", Patch.now.n));
        recreate();
        return true;
    }

    /** Broadcast ka khaas popup, ek hi baar. */
    private void popup() {
        if (busy || tour != null || cover != null || jump != null || locked(this) || !hasWindowFocus() || !prefs().getBoolean("tour", false)) return;
        List<Cast> l = Cast.live(this, Cast.POPUP);
        if (!l.isEmpty()) CastView.popup(this, l.get(0), bell);
    }

    /** Settings > Festival > Splash dobara dekho. */
    private void replaySplash() {
        pick(HOME);
        testBar();
        splash(false, true);
    }

    /** Widget, icon ke shortcut ya QR link se aaye to seedha wahin. */
    private void jump() {
        if (jump == null || busy || tour != null || locked(this) || !prefs().getBoolean("tour", false)) return;
        String to = jump;
        if (to.startsWith("pack:") && Catalog.apps.isEmpty() && loading) return; // list aane do, phir
        if (to.startsWith("app:")) {
            App a = Catalog.find(to.substring(4));
            if (a == null && loading) return; // list aane do, phir
            jump = null;
            if (a != null) openDetail(a, null, null);
            else if (App.safe(to.substring(4)) && Origin.present(this, to.substring(4))) startActivity(new Intent(this, ReceiveActivity.class).putExtra("pkg", to.substring(4))); // internet nahi, list khaali
            else Installer.toast(getApplicationContext(), Lang.t("Ye app abhi store me nahi hai."));
            return;
        }
        jump = null;
        if (to.startsWith("pack:")) { PackActivity.show(this, to.substring(5)); return; }
        if (to.equals("file")) { startActivity(new Intent(this, ReceiveActivity.class)); return; }
        if (to.equals("home")) pick(HOME);
        if (to.equals("cats")) pick(CATS);
        if (to.equals("search")) pick(SEARCH);
        if (to.equals("mine") || to.equals("all")) pick(MINE);
        if (to.equals("all")) {
            List<App> upd = new ArrayList<>();
            for (App a : Catalog.apps) if (a.hasUpdate(this)) upd.add(a);
            if (upd.isEmpty()) Installer.toast(getApplicationContext(), Lang.t("Sab kuch naya hai"));
            else { Diary.note("UPDATE", "sab, shortcut se"); updateAll(upd); }
        }
    }

    // ---------------------------------------------------------------- bol kar search

    private void voice() {
        buzz(body);
        Intent i = new Intent(android.speech.RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(android.speech.RecognizerIntent.EXTRA_LANGUAGE_MODEL, android.speech.RecognizerIntent.LANGUAGE_MODEL_WEB_SEARCH)
                .putExtra(android.speech.RecognizerIntent.EXTRA_LANGUAGE, new String[] {"en-IN", "hi-IN", "gu-IN"}[Math.max(0, Math.min(2, prefs().getInt("voice", 0)))])
                .putExtra(android.speech.RecognizerIntent.EXTRA_PROMPT, Lang.t("App ka naam bolo"));
        try {
            startActivityForResult(i, 80);
        } catch (android.content.ActivityNotFoundException | SecurityException e) {
            Installer.toast(getApplicationContext(), Lang.t("Is phone me voice search nahi hai. Likh kar dhoondho."));
            pick(SEARCH);
        }
    }

    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        if (request != 80 || result != RESULT_OK || data == null) return;
        List<String> said = data.getStringArrayListExtra(android.speech.RecognizerIntent.EXTRA_RESULTS);
        if (said == null || said.isEmpty()) return;
        List<String> all = new ArrayList<>(said);
        for (String s : said) if (Translit.indian(s)) { // "क्रिकेट" se "kriket", phir sabse paas wali app
            if (!Translit.best(s).isEmpty()) all.add(0, Translit.best(s));
            all.add(Translit.latin(s));
        }
        String best = said.get(0);
        for (String s : all) if (!Shelf.search(s).isEmpty()) { best = s; break; }
        tab = SEARCH;
        type(best);
    }

    private void type(String s) {
        search.setText(s);
        search.setSelection(search.length());
        Shelf.searched(this, s);
    }

    private void pick(int t) {
        if (t == SETTINGS && tab != SETTINGS && Kids.on(this)) { Kids.ask(this, () -> show(t)); return; }
        show(t);
    }

    private void show(int t) {
        boolean again = t == tab;
        tab = t;
        picking = false;
        InputMethodManager keys = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
        if (t != SEARCH) {
            search.setText("");
            search.clearFocus();
            keys.hideSoftInputFromWindow(search.getWindowToken(), 0);
        }
        render();
        body.scrollTo(0, 0);
        if (!again && air != null) air.again();
        if (t == SEARCH) {
            search.requestFocus();
            search.post(() -> keys.showSoftInput(search, 0));
        }
        if (!again && Compat.animationsOn()) { // naya page halka sa upar uthta hai
            list.setAlpha(0);
            list.setTranslationY(dp(14));
            list.animate().alpha(1).translationY(0).setDuration(240).start();
        }
    }

    private void corner() {
        int n = History.unread(this);
        bell.removeAllViews();
        ImageView i = new ImageView(this);
        i.setImageResource(R.drawable.ic_bell);
        i.setImageTintList(ColorStateList.valueOf(col(R.color.ink)));
        i.setPadding(dp(12), dp(12), dp(12), dp(12));
        bell.addView(i, MATCH, MATCH);
        if (n > 0) {
            TextView b = text(n > 9 ? "9+" : String.valueOf(n), 10, R.color.on_accent, true);
            b.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, 10);
            b.setGravity(Gravity.CENTER);
            b.setBackground(circle(col(R.color.accent)));
            FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(dp(17), dp(17), Gravity.TOP | Gravity.END);
            p.setMargins(0, dp(6), dp(6), 0);
            bell.addView(b, p);
            if (n > unread && Compat.animationsOn()) { // nayi khabar par ghanti hilti hai
                i.setPivotX(dp(24));
                i.setPivotY(dp(14));
                ObjectAnimator.ofFloat(i, "rotation", 0, 16, -13, 9, -5, 0).setDuration(700).start();
            }
        }
        unread = n;
        bell.setContentDescription(n > 0 ? Lang.f("%d nayi notifications", n) : Lang.t("Notifications"));
        face.removeAllViews();
        View v = avatar(36);
        v.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);
        face.addView(v, MATCH, MATCH);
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
        nav.select(tab);
        nav.badge(MINE, updates);
        corner();
        searchRow.setVisibility(tab == SEARCH ? View.VISIBLE : View.GONE);
        dock.setVisibility(tab == HOME ? View.INVISIBLE : View.GONE);
        pill.setVisibility(tab == HOME ? View.VISIBLE : View.GONE);
        body.canPull = tab != SEARCH && tab != SETTINGS;

        if (tab == SETTINGS) { renderSettings(); return; }
        if (tab == HOME) list.addView(new View(this), MATCH, dp(62)); // yahan search patti baithti hai
        if (!online && !loading) notice("Internet nahi hai. Pichli list dikh rahi hai.", "Retry");
        if (tab == HOME || tab == MINE) loads();
        String q = search.getText().toString().trim().toLowerCase(Locale.ROOT);
        renderChips();
        if (tab == MINE) renderMine(); else if (tab == SEARCH) renderSearch(q); else if (tab == CATS) renderCats(); else renderHome();
    }

    private void renderChips() {
        TreeSet<String> cats = new TreeSet<>();
        for (App a : Catalog.apps) cats.add(a.category);
        if (!cats.contains(category)) category = ALL;
        chips.removeAllViews();
        chipBar.setVisibility(cats.size() < 2 ? View.GONE : View.VISIBLE);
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

    private void renderSearch(String q) {
        if (q.isEmpty()) {
            List<String> old = Shelf.recent(this), cats = Shelf.categories();
            if (cats.isEmpty()) { empty(loading ? "Apps aa rahi hain…" : "Abhi store me koi app nahi hai."); return; }
            if (!old.isEmpty()) {
                LinearLayout r = row();
                r.addView(text("Pichli search", 18, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
                TextView x = small("Hatao");
                x.setOnClickListener(v -> { Shelf.forgetSearch(this); render(); });
                r.addView(x);
                list.addView(r, lp(MATCH, WRAP, 0, 20, 8, 8, 0));
                hints(old);
            }
            heading("Categories");
            for (String c : cats) {
                int n = 0;
                for (App a : Catalog.apps) if (a.category.equals(c)) n++;
                setting(c, Lang.f(n == 1 ? "%d app" : "%d apps", n), text("›", 24, R.color.muted, false), v -> openCategory(c, v, null, col(R.color.surface)));
                gapLast();
            }
            return;
        }
        List<App> show = Shelf.search(q);
        if (show.isEmpty()) { empty(Lang.f("\"%s\" naam ki koi app nahi mili.", q)); return; }
        List<String> more = Shelf.hints(q);
        if (!more.isEmpty()) hints(more);
        heading(Shelf.match(show.get(0), q) >= 10 ? "Kya tum ye dhoondh rahe ho?" : "Results");
        grid(show, a -> a.summary.isEmpty() ? a.category : a.summary);
    }

    /** Dabate hi search me likh jaane wale sujhaav. */
    private void hints(List<String> words) {
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setPadding(dp(20), 0, dp(12), 0);
        for (String w : words) {
            TextView c = text(w, 14, R.color.ink, true);
            c.setGravity(Gravity.CENTER);
            c.setPadding(dp(16), 0, dp(16), 0);
            c.setBackground(box(R.color.surface, 20));
            c.setOnClickListener(v -> { buzz(v); type(w); });
            r.addView(c, lp(WRAP, dp(40), 0, 0, 4, 8, 4));
        }
        hs.addView(r);
        list.addView(hs);
    }

    @Override void openDetail(App a, View from, View icon) {
        if (tab == SEARCH && search.length() > 1) Shelf.searched(this, a.name);
        super.openDetail(a, from, icon);
    }

    @Override void saveChanged() { if (tab == MINE) render(); }

    /** Home par "2 update aaye hain" ki patti. */
    private void updateStrip() {
        List<App> upd = new ArrayList<>();
        for (App a : Catalog.apps) if (a.hasUpdate(this)) upd.add(a);
        if (upd.isEmpty()) return;
        LinearLayout r = row();
        r.setBackground(box(R.color.accent_soft, 20));
        r.setPadding(dp(12), dp(10), dp(6), dp(10));
        FrameLayout glow = new FrameLayout(this);
        glow.addView(new Lively.Halo(this, .26f), MATCH, MATCH);
        List<View> icons = new ArrayList<>();
        for (App a : upd) if (icons.size() < 5) icons.add(icon(a, 36));
        glow.addView(new Lively.Flip(this, icons, 0), new FrameLayout.LayoutParams(dp(36), dp(36), Gravity.CENTER));
        r.addView(glow, dp(46), dp(46));
        r.addView(text(Lang.f(upd.size() == 1 ? "%d update aaya hai" : "%d update aaye hain", upd.size()), 15, R.color.ink, true), lp(0, WRAP, 1, 12, 0, 8, 0));
        TextView all = small("Update all");
        all.setOnClickListener(v -> { buzz(v); Diary.note("UPDATE", "sab, home se"); updateAll(upd); pick(MINE); });
        r.addView(all);
        r.setOnClickListener(v -> pick(MINE));
        list.addView(r, lp(MATCH, WRAP, 0, 20, 2, 20, 12));
    }

    /** Sabse zyada download, bade number ke saath. */
    private void topTen() {
        List<App> top = Shelf.top(10);
        if (top.size() < 3) return;
        heading("Top 10");
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setGravity(Gravity.TOP);
        r.setPadding(dp(16), 0, dp(4), 0);
        for (int i = 0; i < top.size(); i++) {
            App a = top.get(i);
            Lively.Rank num = new Lively.Rank(this, i + 1);
            int w = num.wide(), over = dp(14);
            FrameLayout f = new FrameLayout(this);
            f.addView(num, new FrameLayout.LayoutParams(w, dp(96)));
            View ic = icon(a, 92);
            FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(dp(92), dp(92));
            p.leftMargin = w - over;
            f.addView(ic, p);
            LinearLayout c = column();
            c.addView(f, w - over + dp(92), dp(96));
            LinearLayout.LayoutParams q = lp(dp(92), WRAP, 0, 0, 6, 0, 0);
            q.leftMargin = w - over;
            c.addView(oneLine(text(a.name, 14, R.color.ink, false)), q);
            q = lp(dp(92), WRAP, 0, 0, 0, 0, 0);
            q.leftMargin = w - over;
            c.addView(oneLine(text(Lang.f("%s downloads", a.downloadsText()), 12, R.color.muted, false)), q);
            c.setContentDescription((i + 1) + ". " + a.name);
            c.setOnClickListener(v -> openDetail(a, ic, ic));
            hold(c, a, ic);
            r.addView(c, lp(WRAP, WRAP, 0, 0, 0, 14, 0));
        }
        hs.addView(r);
        list.addView(hs);
    }

    /** Download chal rahe hon to ek patti. */
    private void loads() {
        List<Installer.Job> l = Installer.jobs();
        if (l.size() < 2 && (l.isEmpty() || Installer.state(l.get(0).app.pkg) != Installer.PAUSED)) return;
        LinearLayout r = row();
        r.setBackground(box(R.color.surface, 20));
        r.setPadding(dp(18), dp(14), dp(18), dp(14));
        r.addView(text(Lang.f(l.size() == 1 ? "%d download baaki" : "%d download baaki hain", l.size()), 15, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
        r.addView(text("Dekho", 14, R.color.accent, true));
        r.setOnClickListener(v -> downloads(v));
        list.addView(r, lp(MATCH, WRAP, 0, 20, 2, 20, 12));
    }

    /** Aasan mode: bas badi list, ek ke neeche ek. */
    private void easyHome() {
        if (Catalog.apps.isEmpty()) { empty(loading ? "Apps aa rahi hain…" : "Abhi store me koi app nahi hai."); return; }
        updateStrip();
        for (App a : Catalog.apps) {
            LinearLayout c = column(), r = row();
            c.setBackground(box(R.color.surface, 24));
            c.setPadding(dp(18), dp(18), dp(18), dp(18));
            View ic = icon(a, 76);
            heroIcons.add(ic);
            r.addView(ic, dp(76), dp(76));
            LinearLayout m = column();
            TextView n = text(a.name, 19, R.color.ink, true);
            n.setMaxLines(2);
            m.addView(n);
            m.addView(text(a.sizeText(), 14, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 16, 0, 0, 0));
            c.addView(r);
            View act = actionButton(a, true);
            if (firstButton == null) firstButton = act;
            c.addView(act, lp(MATCH, WRAP, 0, 0, 14, 0, 0));
            c.setOnClickListener(v -> openDetail(a, c, ic));
            hold(c, a, ic);
            list.addView(c, lp(MATCH, WRAP, 0, 20, 0, 20, 14));
        }
    }

    private void forYou() {
        if (!Patch.on(this, "suggest", true)) return;
        List<App> l = Habit.forYou(this);
        if (l.isEmpty()) return;
        heading("Tumhare liye");
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setGravity(Gravity.TOP);
        r.setPadding(dp(20), 0, dp(4), 0);
        for (App a : l) {
            LinearLayout c = column();
            View ic = icon(a, 92);
            c.addView(ic, dp(92), dp(92));
            c.addView(oneLine(text(a.name, 14, R.color.ink, false)), lp(dp(92), WRAP, 0, 0, 8, 0, 0));
            c.addView(oneLine(text(a.category, 12, R.color.muted, false)), dp(92), WRAP);
            c.setOnClickListener(v -> openDetail(a, ic, ic));
            hold(c, a, ic);
            r.addView(c, lp(WRAP, WRAP, 0, 0, 0, 14, 0));
        }
        hs.addView(r);
        list.addView(hs);
    }

    /** Home ke upar ke hisse shuru me band: Settings > Dikhawat > Home par kya dikhe. */
    private boolean shows(String key) { return Patch.on(this, key, false); }

    /** Reels, Game Zone, mood… ek line me. */
    private void zones() {
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setPadding(dp(20), 0, dp(10), 0);
        if (shows("z_reels") && !ReelsActivity.list(this).isEmpty()) zone(r, "Reels", R.drawable.ic_reels, 0, ReelsActivity.class);
        if (shows("z_game") && !Play.games(this, false).isEmpty()) zone(r, "Game Zone", R.drawable.ic_c_game, 3, GameZoneActivity.class);
        if (shows("z_mood")) zone(r, "Mood", R.drawable.ic_mood, 1, MoodActivity.class);
        if (soonOn() && ComingActivity.list().isEmpty() && ComingActivity.voting()) zone(r, "Aane wali", R.drawable.ic_soon, 4, ComingActivity.class);
        if (shows("z_pack")) zone(r, "App pack", R.drawable.ic_pack, 2, PackActivity.class);
        if (shows("z_top")) zone(r, "Meri top 5", R.drawable.ic_poster, 5, PosterActivity.class);
        if (r.getChildCount() == 0) return;
        hs.addView(r);
        list.addView(hs, lp(MATCH, WRAP, 0, 0, 0, 0, 12));
    }

    private void zone(LinearLayout r, String name, int icon, int tone, Class<?> page) {
        LinearLayout c = row();
        c.setBackground(box(R.color.surface, 24));
        c.setPadding(dp(6), dp(6), dp(16), dp(6));
        c.addView(bubble(icon, tone, 36), dp(36), dp(36));
        c.addView(text(name, 14, R.color.ink, true), lp(WRAP, WRAP, 0, 9, 0, 0, 0));
        c.setOnClickListener(v -> { buzz(v); go(new Intent(this, page), c, null, 24, page == ReelsActivity.class ? 0xFF000000 : col(R.color.surface), 0); });
        r.addView(c, lp(WRAP, WRAP, 0, 0, 0, 8, 0));
    }

    private boolean soonOn() { return Patch.on(this, "z_soon", true) && !Kids.on(this); }

    /** Aane wali apps: poster, trailer ka button; card dabao to poora page. */
    private void soon() {
        List<ComingActivity.Soon> l = ComingActivity.list();
        if (l.isEmpty()) return;
        heading("Aane wali");
        int wide = getResources().getConfiguration().screenWidthDp, w = Math.min(460, wide - 40);
        for (ComingActivity.Soon s : l.subList(0, Math.min(3, l.size()))) {
            LinearLayout c = column();
            c.setBackground(box(R.color.surface, 26));
            round(c, 26);
            if (!s.image.isEmpty() || !s.video.isEmpty()) c.addView(ComingActivity.poster(this, s), MATCH, dp(w * 9 / 16));
            LinearLayout m = column();
            m.setPadding(dp(18), dp(14), dp(18), dp(16));
            m.addView(text("Coming soon", 13, R.color.accent, true));
            m.addView(text(s.name, 20, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 2, 0, 0));
            if (!s.text.isEmpty()) m.addView(text(s.text, 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 3, 0, 0));
            c.addView(m);
            c.setOnClickListener(v -> { buzz(v); go(new Intent(this, ComingActivity.class), v, null, 26, col(R.color.surface), 0); });
            list.addView(c, lp(wide > 500 ? dp(w) : MATCH, WRAP, 0, 20, 0, 20, 12));
        }
    }

    /** "APK check" ka card: Home aur My apps par, baaki sabse alag rang me. */
    private void checkCard(int top, int below) {
        LinearLayout r = row(), m = column();
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(0xFF0E7C86);
        g.setCornerRadius(dp(24));
        r.setBackground(new android.graphics.drawable.RippleDrawable(ColorStateList.valueOf(0x33FFFFFF), g, g));
        r.setPadding(dp(16), dp(15), dp(16), dp(15));
        ImageView i = new ImageView(this);
        i.setImageResource(R.drawable.ic_shield);
        i.setImageTintList(ColorStateList.valueOf(0xFF0E7C86));
        i.setPadding(dp(9), dp(9), dp(9), dp(9));
        i.setBackground(circle(0xFFFFFFFF));
        r.addView(i, dp(46), dp(46));
        TextView a = text("APK check", 18, R.color.ink, true), b = text("File ya link asli hai? Install se pehle jaancho", 14, R.color.ink, false), c = text("›", 26, R.color.ink, false);
        for (TextView t : new TextView[] {a, b, c}) t.setTextColor(0xFFFFFFFF);
        m.addView(a);
        m.addView(b);
        r.addView(m, lp(0, WRAP, 1, 14, 0, 8, 0));
        r.addView(c);
        r.setOnClickListener(v -> { buzz(v); go(new Intent(this, ReceiveActivity.class), v, null, 24, 0xFF0E7C86, 0); });
        list.addView(r, lp(MATCH, WRAP, 0, 20, top, 20, below));
    }

    private void renderHome() {
        if (prefs().getBoolean("easy", false)) { easyHome(); return; }
        if (shows("mood")) {
            Sky s = new Sky(this);
            s.setOnClickListener(v -> { buzz(v); go(new Intent(this, PrizeActivity.class), v, null, 22, col(R.color.accent_soft), 0); });
            list.addView(s, lp(MATCH, WRAP, 0, 20, 2, 20, 12));
        }
        List<Story> news = Kids.on(this) || !shows("z_story") ? Collections.<Story>emptyList() : Story.live(this);
        if (!news.isEmpty()) list.addView(Story.row(this, news), lp(MATCH, WRAP, 0, 0, 0, 0, 12));
        for (Cast x : Cast.live(this, Cast.PATTI)) { list.addView(new CastView.Patti(this, x.text.isEmpty() ? x.title : x.title.isEmpty() ? x.text : x.title + "  •  " + x.text), lp(MATCH, WRAP, 0, 20, 2, 20, 12)); break; }
        updateStrip();
        for (Cast x : Cast.live(this, Cast.CARD)) { list.addView(CastView.card(this, x, this::render), lp(MATCH, WRAP, 0, 20, 2, 20, 12)); break; }
        if (!Catalog.apps.isEmpty()) zones();
        if (chipBar.getParent() != null) ((ViewGroup) chipBar.getParent()).removeView(chipBar);
        list.addView(chipBar);
        List<App> show = new ArrayList<>();
        for (App a : Catalog.apps) if (category.equals(ALL) || a.category.equals(category)) show.add(a);
        if (show.isEmpty()) { empty(loading ? "Apps aa rahi hain…" : "Abhi store me koi app nahi hai."); return; }
        if (category.equals(ALL)) {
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
                c.setPadding(dp(14), dp(16), dp(14), dp(14));
                View ic = icon(a, 84);
                heroIcons.add(ic);
                c.addView(ic, lp(dp(84), dp(84), 0, 0, 0, 0, 14));
                c.addView(oneLine(text(a.name, 15, R.color.ink, true)));
                c.addView(oneLine(text(a.sizeText(), 13, R.color.muted, false)));
                toned(c, a);
                c.setOnClickListener(v -> openDetail(a, ic, ic));
                hold(c, a, ic);
                r.addView(c, lp(dp(148), WRAP, 0, 0, 0, 12, 0));
            }
            hs.addView(r);
            list.addView(hs);
            if (Patch.on(this, "z_check", true)) checkCard(22, 0);
            if (soonOn()) soon();
            App day = Shelf.today();
            if (day != null) list.addView(spotlight(day, "Aaj ki app", Shelf.tone(day.category)), lp(MATCH, WRAP, 0, 20, 24, 20, 0));
            topTen();
            forYou();
        }
        heading(category.equals(ALL) ? "All apps" : category);
        grid(show, a -> a.summary.isEmpty() ? a.category : a.summary);
    }

    /** Card ka rang app ke icon se; ek baar mila to list dobara banne par turant wahi. */
    private void toned(View c, App a) {
        Integer t = TONES.get(a.icon);
        paint(c, t == null ? 0 : t);
        if (t == null && Patch.on(this, "tone", true)) Images.tone(this, a.icon, x -> { TONES.put(a.icon, x); if (!isDestroyed()) paint(c, x); });
    }

    private void paint(View c, int t) {
        if (t == 0 || !Patch.on(this, "tone", true)) c.setBackground(box(R.color.surface, 26));
        else c.setBackground(Skin.back(this, ActionButton.blend(col(R.color.bg), t, night() ? .3f : .16f), t, 26, 118));
    }

    private static final Map<String, Integer> TONES = new HashMap<>();

    // ---------------------------------------------------------------- settings

    void replayTour() {
        guide = true;
        category = ALL;
        pick(HOME);
        body.postDelayed(this::startTour, 320);
    }

    private void openProfile(View from, View icon, int corner) {
        go(new Intent(this, ProfileActivity.class), from, icon, corner, col(R.color.surface), .5f);
    }

    private void openCategory(String c, View from, View icon, int tone) {
        go(new Intent(this, CategoryActivity.class).putExtra("category", c), from, icon, 24, tone, .5f);
    }

    /** Card jaisi line ko dono taraf jagah. */
    private void gapLast() {
        ((LinearLayout.LayoutParams) list.getChildAt(list.getChildCount() - 1).getLayoutParams()).setMargins(dp(20), 0, dp(20), dp(10));
    }

    private void renderSettings() {
        IdCard me = new IdCard(this, false, false);
        me.setOnClickListener(v -> { buzz(v); go(new Intent(this, ProfileActivity.class), me, me.face, 28, FACES[Math.max(0, Math.min(FACES.length - 1, prefs().getInt("face", 0)))], .5f); });
        list.addView(me, lp(MATCH, WRAP, 0, 20, 8, 20, 0));

        small14("Jaldi on / off", 20);
        boolean big = getResources().getConfiguration().screenWidthDp >= 600;
        LinearLayout q1 = row(), q2 = big ? q1 : row();
        quick(q1, R.drawable.ic_update, "Auto download", "auto", false);
        quick(q1, R.drawable.ic_wifi, "Sirf Wi-Fi", "wifi_only", false);
        quick(q2, R.drawable.ic_vibrate, "Vibration", "buzz", true);
        Skin.Quick dark = new Skin.Quick(this, R.drawable.ic_moon, "Dark", night());
        dark.setOnClickListener(v -> { buzz(v); dark.set(!dark.on); prefs().edit().putInt("theme", dark.on ? 2 : 1).apply(); Diary.note("SETTING", "theme = " + (dark.on ? 2 : 1)); v.postDelayed(MainActivity::relook, 260); });
        q2.addView(dark, lp(0, MATCH, 1, 5, 5, 5, 5));
        list.addView(q1, lp(MATCH, WRAP, 0, 15, 0, 15, 0));
        if (q2 != q1) list.addView(q2, lp(MATCH, WRAP, 0, 15, 0, 15, 0));

        small14("Baaki sab", 16);
        if (big) { // tablet: ek line me teen
            LinearLayout line = null;
            int n = 0;
            for (int i : SettingsActivity.ORDER) {
                if (n % 3 == 0) list.addView(line = row(), lp(MATCH, WRAP, 0, 15, 0, 15, 0));
                line.addView(part(i, false, 128), lp(0, MATCH, 1, 5, 5, 5, 5));
                n++;
            }
            for (; n % 3 != 0; n++) line.addView(new View(this), lp(0, MATCH, 1, 5, 0, 5, 0));
        } else {
            list.addView(part(0, true, 96), lp(MATCH, WRAP, 0, 20, 5, 20, 5));
            LinearLayout mix = row(), side = column();
            mix.addView(part(2, false, 230), lp(0, MATCH, 1, 5, 5, 5, 5));
            side.addView(part(3, false, 118), lp(MATCH, WRAP, 1, 5, 5, 5, 5));
            side.addView(part(1, false, 118), lp(MATCH, WRAP, 1, 5, 5, 5, 5));
            mix.addView(side, lp(0, WRAP, 1, 0, 0, 0, 0));
            list.addView(mix, lp(MATCH, WRAP, 0, 15, 0, 15, 0));
            LinearLayout line = null;
            int n = 0;
            for (int i : SettingsActivity.ORDER) {
                if (i <= 3) continue;
                if (n % 2 == 0) list.addView(line = row(), lp(MATCH, WRAP, 0, 15, 0, 15, 0));
                line.addView(part(i, false, 118), lp(0, MATCH, 1, 5, 5, 5, 5));
                n++;
            }
            if (n % 2 != 0) line.addView(new View(this), lp(0, MATCH, 1, 5, 0, 5, 0));
        }
        list.addView(new MadeInIndia.Strip(this), lp(MATCH, WRAP, 0, 0, 28, 0, 0));
    }

    private void small14(String t, int top) { list.addView(text(t, 14, R.color.accent, true), lp(MATCH, WRAP, 0, 22, top, 22, 5)); }

    private void quick(LinearLayout r, int icon, String name, String key, boolean normal) {
        Skin.Quick q = new Skin.Quick(this, icon, name, key.equals("buzz") ? Patch.on(this, key, normal) : prefs().getBoolean(key, normal));
        q.setOnClickListener(v -> { q.set(!q.on); prefs().edit().putBoolean(key, q.on).apply(); buzz(v); Diary.note("SETTING", key + " = " + q.on); });
        r.addView(q, lp(0, MATCH, 1, 5, 5, 5, 5));
    }

    /** Har vibhag ka rang; accent palette ke kram se, dark me khud badalta hai. */
    private static final int[] PART_TONE = {0, 1, 4, 5, 1, 0, 5, 3, 4, 3, 2};

    private View part(int n, boolean wide, int high) {
        LinearLayout c = Skin.card(this, SettingsActivity.ICONS[n], SettingsActivity.PARTS[n], SettingsActivity.about(this, n), PART_TONE[n], wide, high);
        View b = c.findViewWithTag("icon");
        if (n == 2 && !wide) { // chune ja sakne wale rang, ek jhalak
            LinearLayout r = row();
            for (int i = 0; i < 4; i++) {
                View dot = new View(this);
                GradientDrawable g = circle(getColor(BRANDS[i]));
                g.setStroke(dp(2), getColor(TINT[PART_TONE[n]]));
                dot.setBackground(g);
                LinearLayout.LayoutParams p = lp(dp(26), dp(26), 0, 0, 0, 0, 0);
                p.rightMargin = i < 3 ? -dp(7) : 0;
                r.addView(dot, p);
            }
            c.addView(r, c.getChildCount() - 1, lp(WRAP, WRAP, 0, 0, 12, 0, 0));
        }
        c.setOnClickListener(v -> go(n == 8 ? new Intent(this, TestActivity.class) : n == 9 ? new Intent(this, SoonActivity.class) : n == 10 ? new Intent(this, GuardActivity.class) : new Intent(this, SettingsActivity.class).putExtra("part", n), c, b, 26, getColor(TINT[PART_TONE[n]]), .33f));
        return c;
    }

    private void renderCats() {
        List<String> cats = Shelf.categories();
        if (cats.isEmpty()) { empty(loading ? "Apps aa rahi hain…" : "Abhi store me koi app nahi hai."); return; }
        heading("Categories");
        int cols = Math.max(2, Math.min(4, getResources().getConfiguration().screenWidthDp / 200)), i = 0;
        LinearLayout line = null;
        for (String c : cats) {
            int tone = Shelf.tone(c), tint = getColor(TINT[tone]);
            LinearLayout k = column();
            GradientDrawable g = new GradientDrawable();
            g.setColor(tint);
            g.setCornerRadius(dp(24));
            k.setBackground(new RippleDrawable(ColorStateList.valueOf(0x22808080), g, g));
            k.setPadding(dp(16), dp(16), dp(16), dp(16));
            List<View> icons = new ArrayList<>();
            int n = 0;
            for (App a : Catalog.apps) {
                if (!a.category.equals(c)) continue;
                if (n++ < 6) icons.add(icon(a, 52));
            }
            LinearLayout top = row();
            top.setGravity(Gravity.TOP);
            View b = bubble(Shelf.icon(c), tone, 44);
            top.addView(b, dp(44), dp(44));
            top.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 1));
            top.addView(new Lively.Flip(this, icons, i * 700), dp(52), dp(52)); // andar ki apps baari-baari
            k.addView(top, MATCH, dp(52));
            TextView t = oneLine(text(c, 18, R.color.ink, true));
            t.setTextColor(getColor(INK[tone]));
            k.addView(t, lp(MATCH, WRAP, 0, 0, 18, 0, 0));
            LinearLayout low = row();
            low.addView(text(Lang.f(n == 1 ? "%d app" : "%d apps", n), 13, R.color.muted, false), new LinearLayout.LayoutParams(0, WRAP, 1));
            if (Shelf.fresh(this, c)) {
                TextView badge = text("Naya", 12, R.color.on_brand, true);
                GradientDrawable q = new GradientDrawable();
                q.setColor(getColor(BRANDS[tone]));
                q.setCornerRadius(dp(10));
                badge.setBackground(q);
                badge.setPadding(dp(9), dp(2), dp(9), dp(3));
                low.addView(badge);
            }
            k.addView(low, MATCH, WRAP);
            k.setOnClickListener(v -> openCategory(c, k, b, tint));
            if (i % cols == 0) list.addView(line = row(), lp(MATCH, WRAP, 0, 14, 0, 14, 0));
            line.addView(k, lp(0, WRAP, 1, 6, 6, 6, 6));
            if (Compat.animationsOn() && !loading) { // dabbe ek ke baad ek
                k.setScaleX(.92f);
                k.setScaleY(.92f);
                k.animate().scaleX(1).scaleY(1).setStartDelay(i * 40L).setDuration(300).setInterpolator(new OvershootInterpolator(1.6f)).start();
            }
            i++;
        }
        while (line.getChildCount() < cols) line.addView(new View(this), lp(0, 1, 1, 6, 0, 6, 0));
    }

    // ---------------------------------------------------------------- my apps

    /** Koi install poora hua to thodi der baad (tick dikhne ke baad) app apni nayi jagah jaaye. */
    @Override void stateChanged() {
        int n = 0;
        for (App a : Catalog.apps) if (Installer.state(a.pkg) != Installer.IDLE) n++;
        if (n < working && (tab == MINE || tab == HOME)) body.postDelayed(() -> { if (!isDestroyed() && (tab == MINE || tab == HOME)) render(); }, 1500);
        working = n;
    }

    private void updateAll(List<App> which) {
        if (which.isEmpty()) return;
        Runnable go = () -> { for (App a : which) if (a.supported()) Installer.start(this, a); };
        gate(() -> updateAll2(which, go));
    }

    private void updateAll2(List<App> which, Runnable go) {
        if (!Compat.canInstall(this)) tapInstall(which.get(0));
        else if (savingData()) askData(go);
        else go.run();
    }

    private void renderMine() {
        List<App> upd = new ArrayList<>(), have = new ArrayList<>();
        for (App a : Catalog.apps) {
            if (a.installed(this) < 0) continue;
            (a.hasUpdate(this) ? upd : have).add(a);
        }
        if (upd.isEmpty() && have.isEmpty()) {
            empty("JK Store ki koi app is phone me nahi mili.");
            checkCard(12, 0);
            savedApps();
            extras();
            return;
        }
        Set<String> names = new HashSet<>();
        for (App a : upd) names.add(a.pkg);
        picked.retainAll(names);
        if (upd.isEmpty()) picking = false;

        LinearLayout sum = row();
        sum.setBackground(box(upd.isEmpty() ? R.color.surface : R.color.accent_soft, 20));
        sum.setPadding(dp(18), dp(16), dp(18), dp(16));
        FrameLayout ring = new FrameLayout(this);
        if (!upd.isEmpty()) ring.addView(new Lively.Halo(this, .5f), MATCH, MATCH);
        TextView num = text(upd.isEmpty() ? "✓" : String.valueOf(upd.size()), 22, R.color.accent, true);
        num.setGravity(Gravity.CENTER);
        ring.addView(num, MATCH, MATCH);
        sum.addView(ring, dp(56), dp(56));
        LinearLayout m = column();
        m.addView(text(upd.isEmpty() ? "Sab kuch naya hai" : Lang.f(upd.size() == 1 ? "%d update aaya hai" : "%d update aaye hain", upd.size()), 19, R.color.ink, true));
        int all = upd.size() + have.size();
        m.addView(text(Lang.f(all == 1 ? "%d app install hai" : "%d apps install hain", all), 14, R.color.muted, false));
        sum.addView(m, lp(0, WRAP, 1, 16, 0, 0, 0));
        list.addView(sum, lp(MATCH, WRAP, 0, 20, 8, 20, 0));
        checkCard(10, 0);

        if (!upd.isEmpty()) updates(upd);
        if (!have.isEmpty()) {
            heading("Installed");
            for (App a : have) list.addView(installed(a), lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
        savedApps();
        List<App> both = new ArrayList<>(upd);
        both.addAll(have);
        space(both);
        extras();
    }

    private void savedApps() {
        List<App> s = new ArrayList<>();
        for (App a : Catalog.apps) if (Shelf.saved(this, a.pkg) && a.installed(this) < 0) s.add(a);
        if (s.isEmpty()) return;
        heading("Save ki hui apps");
        grid(s, a -> a.summary.isEmpty() ? a.category : a.summary);
    }

    /** Kaunsi app kitni jagah. */
    private void space(List<App> all) {
        heading("Kitni jagah");
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 20));
        c.setPadding(dp(16), dp(16), dp(16), dp(16));
        final Map<App, Long> size = new HashMap<>();
        long sum = 0;
        for (App a : all) { long n = Shelf.bytes(this, a.pkg); size.put(a, n); sum += n; }
        List<App> s = new ArrayList<>(all);
        Collections.sort(s, (x, y) -> Long.compare(size.get(y), size.get(x)));
        int n = Math.min(6, s.size());
        long[] part = new long[s.size() > 6 ? 7 : n];
        int[] tone = new int[part.length];
        for (int i = 0; i < s.size(); i++) part[Math.min(i, 6)] += size.get(s.get(i));
        for (int i = 0; i < tone.length; i++) tone[i] = i < 6 ? getColor(INK[i]) : col(R.color.muted);
        c.addView(text(Shelf.size(sum), 24, R.color.ink, true));
        c.addView(text("App files ki kul jagah", 13, R.color.muted, false));
        c.addView(new Lively.Share(this, part, tone), lp(MATCH, dp(14), 0, 0, 14, 0, 12));
        for (int i = 0; i < part.length; i++) {
            LinearLayout r = row();
            View dot = new View(this);
            dot.setBackground(circle(tone[i]));
            r.addView(dot, dp(10), dp(10));
            r.addView(oneLine(text(i < 6 ? s.get(i).name : "Baaki apps", 14, R.color.ink, false)), lp(0, WRAP, 1, 10, 0, 8, 0));
            r.addView(text(Shelf.size(part[i]), 14, R.color.muted, true));
            c.addView(r, lp(MATCH, WRAP, 0, 0, 5, 0, 5));
        }
        list.addView(c, lp(MATCH, WRAP, 0, 20, 0, 20, 0));
    }

    private void extras() {
        heading("Aur bhi");
        String[] pages = {"Jagah khali karo", "Game Zone", "App pack", "Meri top 5", "Downloads", MineActivity.LISTS, "Meri report", "Inaam", MineActivity.HISTORY, MineActivity.BACKUP}, about = {"Kai apps ek saath hatao, cache saaf karo", "Khelne ka samay aur phone ki haalat", "Kai apps ek link me dost ko", "Status par lagane wala card", "Roko, aage badhao, kram badlo", "Apps ko apne hisaab se jodo", "Mahine ka hisaab aur JK Rewind", "Streak, points, scratch card aur khel", "Kaunsi app kab badli", "Naye phone me saari apps ek tap me"};
        Class<?>[] to = {CleanActivity.class, GameZoneActivity.class, PackActivity.class, PosterActivity.class, DownloadsActivity.class, MineActivity.class, ReportActivity.class, PrizeActivity.class, MineActivity.class, MineActivity.class};
        for (int i = 0; i < pages.length; i++) {
            Class<?> k = to[i];
            String p = pages[i];
            setting(p, about[i], text("›", 24, R.color.muted, false), v -> go(new Intent(this, k).putExtra("page", p), v, null, 18, col(R.color.surface), 0));
            gapLast();
        }
    }

    private void updates(List<App> upd) {
        LinearLayout r = row();
        r.addView(text("Updates", 18, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
        TextView one = small(picking ? "Cancel" : "Chuno"), two = small(picking ? "Sab chuno" : "Update all");
        r.addView(one);
        r.addView(two);
        list.addView(r, lp(MATCH, WRAP, 0, 20, 14, 8, 2));
        TextView go = button("", true);
        Runnable count = () -> {
            go.setText(picked.isEmpty() ? Lang.t("Jo update karni ho us par tick karo") : Lang.f("Chuni hui %d update karo", picked.size()));
            go.setAlpha(picked.isEmpty() ? .5f : 1);
        };
        Map<String, Lively.TickBox> ticks = new HashMap<>();
        for (App a : upd) list.addView(updateCard(a, ticks, count), lp(MATCH, WRAP, 0, 20, 0, 20, 12));
        if (picking) {
            count.run();
            go.setOnClickListener(v -> {
                if (picked.isEmpty()) return;
                List<App> which = new ArrayList<>();
                for (App a : upd) if (picked.contains(a.pkg)) which.add(a);
                picking = false;
                picked.clear();
                Diary.note("UPDATE", which.size() + " chuni hui");
                updateAll(which);
                render();
            });
            list.addView(go, list.indexOfChild(r) + 1, lp(MATCH, WRAP, 0, 20, 2, 20, 12));
            two.setOnClickListener(v -> {
                boolean every = picked.size() < upd.size();
                picked.clear();
                if (every) for (App a : upd) picked.add(a.pkg);
                for (Map.Entry<String, Lively.TickBox> e : ticks.entrySet()) e.getValue().set(every);
                count.run();
            });
        } else two.setOnClickListener(v -> { Diary.note("UPDATE", "sab"); updateAll(upd); });
        one.setOnClickListener(v -> { picking = !picking; picked.clear(); render(); });
    }

    private TextView small(String s) {
        TextView t = text(s, 14, R.color.accent, true);
        t.setGravity(Gravity.CENTER);
        t.setPadding(dp(12), 0, dp(12), 0);
        t.setMinHeight(dp(48));
        return t;
    }

    private View updateCard(App a, Map<String, Lively.TickBox> ticks, Runnable count) {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 20));
        c.setPadding(dp(14), dp(14), dp(14), dp(14));
        LinearLayout top = row();
        if (picking) {
            Lively.TickBox t = new Lively.TickBox(this, picked.contains(a.pkg));
            ticks.put(a.pkg, t);
            top.addView(t, lp(dp(32), dp(32), 0, 0, 0, 8, 0));
        }
        FrameLayout glow = new FrameLayout(this);
        glow.addView(new Lively.Halo(this, .24f), MATCH, MATCH);
        View ic = icon(a, 50);
        glow.addView(ic, new FrameLayout.LayoutParams(dp(50), dp(50), Gravity.CENTER));
        top.addView(glow, dp(62), dp(62));
        LinearLayout m = column();
        m.addView(oneLine(text(a.name, 17, R.color.ink, true)));
        m.addView(oneLine(text(a.whatsNew.isEmpty() ? a.sizeText() : a.whatsNew.split("\n")[0], 13, R.color.muted, false)));
        top.addView(m, lp(0, WRAP, 1, 12, 0, 10, 0));
        if (!picking) {
            View act = actionButton(a, false);
            if (firstButton == null) firstButton = act;
            top.addView(act);
        }
        c.addView(top);
        LinearLayout low = row();
        low.addView(new Lively.VersionFlow(this, a.installedName(this), a.versionName, false), WRAP, WRAP);
        TextView size = text(change(a), 13, R.color.muted, false);
        size.setGravity(Gravity.END);
        low.addView(size, new LinearLayout.LayoutParams(0, WRAP, 1));
        c.addView(low, lp(MATCH, WRAP, 0, 4, 12, 4, 0));
        if (!picking) {
            TextView n = text("Kya naya hai, photo me dekho  ›", 14, R.color.accent, true);
            n.setGravity(Gravity.CENTER_VERTICAL);
            n.setMinHeight(dp(44));
            n.setOnClickListener(v -> { buzz(v); Fresh.sheet(this, a); });
            c.addView(n, lp(MATCH, WRAP, 0, 4, 4, 4, 0));
        }
        c.setContentDescription(picking ? a.name : null);
        c.setOnClickListener(v -> {
            if (!picking) { openDetail(a, c, ic); return; }
            boolean on = !picked.remove(a.pkg);
            if (on) picked.add(a.pkg);
            buzz(c);
            ticks.get(a.pkg).set(on);
            count.run();
        });
        c.setOnLongClickListener(v -> {
            if (picking) return false;
            picking = true;
            picked.clear();
            picked.add(a.pkg);
            render();
            return true;
        });
        return c;
    }

    private View installed(App a) {
        LinearLayout c = row();
        c.setBackground(box(R.color.surface, 20));
        c.setPadding(dp(14), dp(14), dp(14), dp(14));
        View ic = icon(a, 52);
        c.addView(ic, dp(52), dp(52));
        LinearLayout m = column();
        m.addView(oneLine(text(a.name, 17, R.color.ink, true)));
        String[] was = prefs().getString("was_" + a.pkg, "").split("\n");
        boolean fresh = was.length == 3 && was[1].equals(a.installedName(this)) && System.currentTimeMillis() - Long.parseLong(was[2]) < 3 * 86400000L;
        if (fresh) m.addView(new Lively.VersionFlow(this, was[0], was[1], true), WRAP, WRAP);
        else m.addView(oneLine(text(Lang.f("Version %s install hai", a.installedName(this)), 13, R.color.muted, false)));
        String day = java.text.DateFormat.getDateInstance(java.text.DateFormat.MEDIUM).format(new java.util.Date(a.installedAt(this)));
        m.addView(oneLine(text(Lang.f(fresh ? "Update hui: %s" : "Tareekh: %s", day), 13, R.color.muted, false)));
        c.addView(m, lp(0, WRAP, 1, 14, 0, 10, 0));
        c.addView(actionButton(a, false));
        c.setOnClickListener(v -> openDetail(a, c, ic));
        hold(c, a, ic);
        return c;
    }

    /** store/banners.json khali ho to sabse nayi app apne aap banner ban jaati hai. */
    private void banner(App newest) {
        List<Banner.Item> items = Catalog.banners;
        if (items.isEmpty()) {
            Banner.Item b = new Banner.Item();
            b.pkg = newest.pkg;
            b.title = newest.name;
            b.text = newest.summary.isEmpty() ? Lang.f("Version %s", newest.versionName) : newest.summary;
            b.image = "";
            items = Collections.singletonList(b);
        }
        int room = getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(40);
        Banner bn = new Banner(this, items, Math.min(room, dp(560)), fest < 0 ? null : Festive.card(this, fest, "JK Store", Fest.WISH[fest], Fest.line(this, fest)), (a, v) -> go(new Intent(this, DetailActivity.class).putExtra("pkg", a.pkg), v, null, 24, col(R.color.brand), 0));
        tilt.cards(bn.cards());
        list.addView(bn, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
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
        TextView g = text("Khelo", 14, R.color.accent, true); // internet aane tak
        g.setGravity(Gravity.CENTER);
        g.setMinHeight(dp(48));
        g.setPadding(dp(12), 0, dp(12), 0);
        g.setOnClickListener(v -> go(new Intent(this, GameActivity.class), v, null, 12, col(R.color.surface), 0));
        r.addView(g);
        list.addView(r, lp(MATCH, WRAP, 0, 20, 4, 20, 12));
    }
}
