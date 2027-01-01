package com.jk.store;

import android.animation.ValueAnimator;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.text.InputFilter;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.animation.PathInterpolator;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.Switch;
import android.widget.TextView;

/** About, Help, Community, Kya naya hai, Problem batao: sab ek hi tarah ke page. */
public final class InfoActivity extends PageActivity {
    static final String TERMS = "Terms & Conditions", PRIVACY = "Privacy Policy";
    static final String ABOUT = "About JK Store", HELP = "Help aur documentation", COMMUNITY = "Community",
            NEWS = "Kya naya hai", REPORT = "Problem batao";

    private static final String[][] FAQ = {
        {"App kaise install karun?", "App ke saamne Install dabao. Download poora hote hi Android poochega, wahan Install dabao. Button Open ban jaye to app taiyar hai."},
        {"\"Allow\" kyun maangta hai?", "Android har store se pehli baar ye permission maangta hai. JK Store ke liye ek baar Allow karo, phir dobara nahi poochega."},
        {"Update kaise milega?", "Naya version aate hi notification aur ghanti par nishan aata hai. My apps me Update ya Update all dabao."},
        {"Auto update kab chalta hai?", "Wi-Fi milte hi naya version download hota hai, upar notification me dikhta hai. Android 12 ya naye phone me screen band hone par khud lag jaata hai. Baaki me notification dabakar install karo."},
        {"Download ruk jaye to?", "Internet check karo aur Install dobara dabao. Phir bhi na ho to Settings me Cache saaf karo."},
        {"\"Alag key\" wali galti kya hai?", "Phone me us app ki purani copy kisi aur jagah ki hai. Use uninstall karke JK Store se install karo. Uninstall se us app ka data hat jaata hai."},
        {"Notification nahi aa rahi?", "Settings me Notifications on karo aur Shaant samay dekho. Battery saver me khabar der se aa sakti hai."},
        {"Khelne ka samay kaise dikhega?", "Game Zone me Permission kholo dabao aur JK Store ko App usage ki permission do. Hisaab sirf phone me rehta hai."},
        {"App pack kya hai?", "Kai apps chuno aur ek link bhejo. Dost link khole ya message copy karke App pack me paste kare, phir Sab install karo dabaye."},
        {"APK asli hai ya nahi kaise dekhein?", "Home ya My apps par APK check dabao, phir file chuno ya link paste karo. File phone me hi jaanchi jaati hai, kahin bheji nahi jaati."},
        {"Kya JK Store surakshit hai?", "Har file download ke baad jaanchi jaati hai. File zara bhi badli ho to install nahi hoti."},
    };
    /** Naya version banao to sabse upar jodo: {version, line, line, ...}. */
    private static final String[][] CHANGES = {
        {"1.0.9", "Nayi design: Settings me rangin card aur ek tap wale button", "Profile me chamakta JK card, photo banakar share karo", "App ke page par Install button hamesha saamne, download me lehrati line", "Neeche khinchne par rickshaw, patang ya ball: Settings > Dikhawat", "Chhote sudhar ab patch se, bina install kiye", "Store ka icon badalne par app ab band nahi hoti"},
        {"1.0.8", "History ab do alag list: Updates aur Patches", "Profile me khel ka hisaab: level, rank aur pichhle match, JK Volleyball se shuru"},
        {"1.0.7", "APK check ab app ke andar: file asli hai ya nakli, turant pata", "Download link bhi paste karke jaancho, JK Store ka hai ya nahi", "Home aur My apps par alag card, icon dabaye rakhne par bhi"},
        {"1.0.6", "Pehli baar: Continue ke baad seedha home, koi onboarding ya tour nahi", "Neeche ke phone button aur app ke tab ab alag aur saaf", "Home saaf: Namaste, gol nishan, Reels, Game Zone, Mood sab Settings se on karo"},
        {"1.0.5", "Naya icon: safed tile par laal bag", "Naya splash: store ki apps bag me girti hain, bag home ka logo ban jaata hai", "Terms aur Privacy ke poore page, bina internet bhi", "Android 13+ par icon tumhare phone ke rang me"},
        {"1.0.4", "Install popup ab ek hi baar aata hai, 'parse package' ki gadbad theek", "Badi apps ka download ab ek saath 4 raaston se, zyada tez", "Install cancel karne par dobara download nahi"},
        {"1.0.3", "Reels: har app ka trailer poori screen par", "Home ke banner par trailer aur kone wala chhota player", "Update se pehle dekho kya naya hai, photo me", "Game Zone: hafte ka samay, phone ki haalat aur aaram ki yaad", "Mood se app dhoondho", "Pehle se pata: app tumhare phone par chalegi ya nahi", "Kai apps ek saath hatao, jagah khali karo", "App pack: kai apps ek link me dost ko", "Meri top 5 ka card, status ke liye", "Story, aane wali apps aur vote", "Bronze se Diamond tak level"},
        {"1.0.2", "Trailer app ke page par hi chalta hai, poori screen ka button bhi", "Trailer khud chale ya nahi: Settings me chuno"},
        {"1.0.1", "Version history ab apne alag page par", "Bina internet dost ko app bhejo, teen kadam me", "Dost se aayi app jaanch kar JK Store se lagao", "Bahar se lagi app ek tap me verify karo", "Purana version lagane ke baad bhi Update button", "Download upar notification me, app band hone par bhi chalta hai", "Wi-Fi milte hi naya version apne aap download"},
        {"1.0.0", "Apps install, update aur uninstall", "Search, categories aur bada banner", "Download ka naya morph animation", "Notifications aur auto update",
            "Hinglish, English, Hindi aur Gujarati", "Chhe rang, dark theme aur app lock", "Profile, Help aur Community", "Category page aur vibhag wali Settings", "My apps me version ka safar aur chuni hui update", "Poore app ka log",
            "Khinchti search patti, Aaj ki app aur Top 10", "Bol kar search, sujhaav aur galat spelling par bhi sahi app", "QR se share, save ki hui apps aur version history", "Widget, badge, backup aur tiranga icon",
            "Tahevar par app khud sajti hai, 2031 tak", "JK Channel, suchna card aur countdown",
            "Kaala theme, wallpaper ka rang, apna font aur sheeshe jaisa header", "Download roko, aage badhao aur raat ko lagao", "Streak, scratch card, khel aur saal ka JK Rewind", "Bachchon ka mode, aasan mode aur chhupi apps", "Security scan, App Health score aur PDF report"},
    };
    private static final String[] TROUBLE = {"App nahi khulti", "Download ruk jaata hai", "Install nahi hota", "Kuch aur"};
    static final String[] PLACES = {"WhatsApp", "Telegram", "Discord", "Instagram", "Facebook", "Twitter"};

    private int trouble = -1;
    private String words = "";
    private boolean phone = true;

    private String page() {
        String p = getIntent().getStringExtra("page");
        return p == null ? ABOUT : p;
    }

    @Override String title() { return page(); }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) {
            trouble = b.getInt("trouble", -1);
            words = b.getString("words", "");
        }
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putInt("trouble", trouble);
        b.putString("words", words);
    }

    @Override void render() {
        body.removeAllViews();
        switch (page()) {
            case HELP: hero(R.drawable.ic_help, HELP, "Sawal dabao, jawab khulega.", 0); break;
            case COMMUNITY: hero(R.drawable.ic_c_chat, COMMUNITY, "JK Store ke logon se judo. Naye page yahan khulte jayenge.", 2); break;
            case NEWS: hero(R.drawable.ic_star, NEWS, "Har version me kya badla", 5); break;
            case REPORT: hero(R.drawable.ic_log, REPORT, "Phone ki jaankari ke saath message taiyar hoga", 4); break;
            case TERMS: hero(R.drawable.ic_log, TERMS, null, 1); break;
            case PRIVACY: hero(R.drawable.ic_shield, PRIVACY, "Tumhara data kahan rehta hai", 3); break;
            default:
        }
        switch (page()) {
            case HELP: help(); break;
            case COMMUNITY: community(); break;
            case NEWS: news(); break;
            case REPORT: report(); break;
            case TERMS: legal(Legal.TERMS); break;
            case PRIVACY: legal(Legal.PRIVACY); break;
            default: about();
        }
    }

    private LinearLayout card() {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 26));
        c.setPadding(dp(20), dp(18), dp(20), dp(18));
        body.addView(c, lp(MATCH, WRAP, 0, 16, 8, 16, 0));
        return c;
    }

    private void head(LinearLayout c, String s) { c.addView(text(s, 17, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 0, 0, 6)); }

    private void pair(LinearLayout c, String name, String value) {
        LinearLayout r = row();
        r.addView(text(name, 14, R.color.muted, false), new LinearLayout.LayoutParams(0, WRAP, 2));
        TextView v = text(value, 14, R.color.ink, true);
        v.setGravity(Gravity.END);
        r.addView(v, new LinearLayout.LayoutParams(0, WRAP, 3));
        c.addView(r, lp(MATCH, WRAP, 0, 0, 7, 0, 0));
    }

    // ---------------------------------------------------------------- about

    private void about() {
        Bag.Logo logo = new Bag.Logo(this);
        LinearLayout top = column();
        top.setBackground(Skin.back(this, getColor(TINT[5]), getColor(INK[5]), 30, 168));
        top.setPadding(dp(20), dp(24), dp(20), dp(24));
        top.addView(logo, lp(dp(96), dp(96), 0, 0, 0, 0, 14));
        body.addView(top, lp(MATCH, WRAP, 0, 16, 2, 16, 4));
        ((LinearLayout.LayoutParams) logo.getLayoutParams()).gravity = Gravity.CENTER_HORIZONTAL;
        TextView n = text("JK Store", 26, R.color.ink, true), s = text("JK ki saari apps, ek jagah", 15, R.color.ink, false);
        n.setGravity(Gravity.CENTER);
        s.setGravity(Gravity.CENTER);
        top.addView(n, MATCH, WRAP);
        top.addView(s, MATCH, WRAP);

        LinearLayout dev = card();
        head(dev, "Developer");
        LinearLayout r = row();
        TextView face = text(Catalog.devName.substring(0, 1).toUpperCase(), 22, R.color.on_brand, true);
        face.setGravity(Gravity.CENTER);
        face.setBackground(circle(col(R.color.brand)));
        r.addView(face, dp(52), dp(52));
        LinearLayout m = column();
        m.addView(text(Catalog.devName, 17, R.color.ink, true));
        m.addView(text(Catalog.devAbout.isEmpty() ? "JK Store aur JK apps ke developer" : Catalog.devAbout, 14, R.color.muted, false));
        r.addView(m, lp(0, WRAP, 1, 14, 0, 0, 0));
        dev.addView(r, lp(MATCH, WRAP, 0, 0, 4, 0, 0));
        pair(dev, "Desh", "India");
        if (!Catalog.email.isEmpty()) pair(dev, "Email", Catalog.email);

        LinearLayout app = card();
        head(app, "App ki jaankari");
        pair(app, "Version", Patch.version());
        pair(app, "Build", String.valueOf(BuildConfig.VERSION_CODE));
        pair(app, "Package", getPackageName());
        pair(app, "Chalti hai", "Android 7+");
        pair(app, "Size", Math.max(1, new java.io.File(getApplicationInfo().sourceDir).length() / 1024) + " KB");
        pair(app, "Bhasha", "4");

        LinearLayout cr = card();
        head(cr, "Credits");
        pair(cr, "Idea aur store", Catalog.devName);
        pair(cr, "Code aur design", Lang.f("%s, Claude AI ki madad se", Catalog.devName));
        pair(cr, "Logo, icon aur animation", "JK Store ke liye khaas banaye");
        pair(cr, "Kolam ki lakeer", "Bharat ki paramparik rangoli");
        pair(cr, "Bahari library", "Koi nahi, sirf Android");

        LinearLayout law = row();
        TextView tc = button(TERMS, false), pp = button(PRIVACY, false);
        tc.setOnClickListener(v -> info(TERMS, v));
        pp.setOnClickListener(v -> info(PRIVACY, v));
        law.addView(tc, lp(0, WRAP, 1, 0, 0, 6, 0));
        law.addView(pp, lp(0, WRAP, 1, 6, 0, 0, 0));
        body.addView(law, lp(MATCH, WRAP, 0, 20, 16, 20, 0));

        LinearLayout go = row();
        TextView a = button("Community", false), b = button("Problem batao", false);
        a.setOnClickListener(v -> info(COMMUNITY, v));
        b.setOnClickListener(v -> info(REPORT, v));
        go.addView(a, lp(0, WRAP, 1, 0, 0, 6, 0));
        go.addView(b, lp(0, WRAP, 1, 6, 0, 0, 0));
        body.addView(go, lp(MATCH, WRAP, 0, 20, 16, 20, 0));
        body.addView(new MadeInIndia.Strip(this), lp(MATCH, WRAP, 0, 0, 28, 0, 8));
    }

    // ---------------------------------------------------------------- terms, privacy

    private void legal(String[][] parts) {
        LinearLayout top = card();
        pair(top, "Banane wala", Legal.DEVELOPER);
        pair(top, "Sampark", Catalog.email.isEmpty() ? Legal.EMAIL : Catalog.email);
        pair(top, "Aakhri badlav", Legal.UPDATED);
        for (String[] x : parts) {
            LinearLayout c = card();
            head(c, x[0]);
            TextView t = text(x[1], 15, R.color.muted, false);
            t.setLineSpacing(0, 1.3f);
            c.addView(t, MATCH, WRAP);
        }
        LinearLayout cr = card();
        head(cr, "Credits");
        pair(cr, "Idea aur store", Legal.DEVELOPER);
        pair(cr, "Code aur design", Lang.f("%s, Claude AI ki madad se", Legal.DEVELOPER));
        pair(cr, "Bahari library", "Koi nahi, sirf Android");
    }

    // ---------------------------------------------------------------- help

    private void help() {
        for (String[] q : FAQ) {
            LinearLayout c = card();
            LinearLayout top = row();
            top.addView(text(q[0], 16, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
            TextView plus = text("+", 24, R.color.accent, false);
            plus.setGravity(Gravity.CENTER);
            top.addView(plus, dp(32), dp(32));
            c.addView(top);
            TextView ans = text(q[1], 15, R.color.muted, false);
            ans.setLineSpacing(0, 1.25f);
            ans.setPadding(0, dp(8), 0, 0);
            ans.setVisibility(View.GONE);
            c.addView(ans, MATCH, WRAP);
            c.setOnClickListener(v -> fold(c, ans, plus));
        }
        TextView more = button("Jawab nahi mila? Problem batao", true);
        more.setOnClickListener(v -> info(REPORT, v));
        body.addView(more, lp(MATCH, WRAP, 0, 20, 20, 20, 0));
    }

    /** Jawab naram tareeke se khulta-band hota hai aur + ghoom kar × ban jaata hai. */
    private void fold(LinearLayout card, TextView ans, TextView plus) {
        boolean show = ans.getVisibility() != View.VISIBLE;
        ans.measure(View.MeasureSpec.makeMeasureSpec(card.getWidth() - card.getPaddingLeft() - card.getPaddingRight(), View.MeasureSpec.EXACTLY),
                View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED));
        int tall = ans.getMeasuredHeight();
        ans.setVisibility(View.VISIBLE);
        ViewGroup.LayoutParams p = ans.getLayoutParams();
        ValueAnimator v = ValueAnimator.ofFloat(show ? 0 : 1, show ? 1 : 0).setDuration(Compat.animationsOn() ? 300 : 0);
        v.setInterpolator(new PathInterpolator(.3f, 0, .1f, 1));
        v.addUpdateListener(x -> {
            float q = (float) x.getAnimatedValue();
            p.height = q == 1 ? WRAP : (int) (tall * q);
            ans.setAlpha(q);
            plus.setRotation(45 * q);
            if (q == 0 && !show) ans.setVisibility(View.GONE);
            ans.requestLayout();
        });
        v.start();
    }

    // ---------------------------------------------------------------- community

    private void community() {
        int[] tones = {R.color.brand_2, R.color.brand_1, R.color.brand_3, R.color.brand, R.color.brand_1, R.color.brand_5};
        LinearLayout g = column();
        body.addView(g, lp(MATCH, WRAP, 0, 16, 8, 16, 0));
        for (int i = 0; i < PLACES.length; i++) {
            String name = PLACES[i], link = Catalog.links.get(name.toLowerCase(java.util.Locale.ROOT));
            boolean ready = link != null;
            LinearLayout r = row();
            r.setPadding(dp(14), dp(12), dp(14), dp(12));
            TextView badge = text(name.substring(0, 1), 18, R.color.on_brand, true);
            badge.setGravity(Gravity.CENTER);
            badge.setBackground(circle(getColor(tones[i])));
            r.addView(badge, dp(44), dp(44));
            r.addView(text(name, 16, R.color.ink, true), lp(0, WRAP, 1, 14, 0, 8, 0));
            TextView st = text(ready ? "Kholo" : "Coming soon", 13, ready ? R.color.on_accent : R.color.muted, true);
            st.setGravity(Gravity.CENTER);
            st.setPadding(dp(12), dp(7), dp(12), dp(7));
            st.setBackground(box(ready ? R.color.accent : R.color.line, 10));
            r.addView(st);
            r.setOnClickListener(v -> {
                if (ready) launch(new Intent(Intent.ACTION_VIEW, Uri.parse(link)));
                else Installer.toast(getApplicationContext(), Lang.f("%s jaldi aa raha hai", name));
            });
            g.addView(r);
        }
        Skin.seal(this, g);
    }

    // ---------------------------------------------------------------- what's new

    private void news() {
        if (!Patch.news().isEmpty()) {
            LinearLayout c = card();
            c.addView(text("Patch " + Patch.now.n, 20, R.color.ink, true));
            for (String[] v : Patch.news()) dot(c, v[Lang.now()].isEmpty() ? v[0] : v[Lang.now()]);
        }
        for (String[] v : CHANGES) {
            LinearLayout c = card();
            LinearLayout top = row();
            top.addView(text(Lang.f("Version %s", v[0]), 20, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
            if (v[0].equals(BuildConfig.VERSION_NAME)) {
                TextView t = text("Tumhare phone me", 12, R.color.accent, true);
                t.setPadding(dp(10), dp(5), dp(10), dp(5));
                t.setBackground(box(R.color.accent_soft, 10));
                top.addView(t);
            }
            c.addView(top);
            for (int i = 1; i < v.length; i++) dot(c, v[i]);
        }
    }

    private void dot(LinearLayout c, String s) {
        LinearLayout r = row();
        View dot = new View(this);
        dot.setBackground(circle(col(R.color.accent)));
        r.addView(dot, dp(7), dp(7));
        r.addView(text(s, 15, R.color.ink, false), lp(0, WRAP, 1, 12, 0, 0, 0));
        c.addView(r, lp(MATCH, WRAP, 0, 0, 11, 0, 0));
    }

    // ---------------------------------------------------------------- report

    private void report() {
        body.addView(text("Kya dikkat hai?", 17, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 8, 20, 2));
        TextView[] all = new TextView[TROUBLE.length];
        for (int i = 0; i < all.length; i++) {
            int n = i;
            all[i] = text(TROUBLE[i], 15, R.color.ink, true);
            all[i].setGravity(Gravity.CENTER_VERTICAL);
            all[i].setPadding(dp(16), 0, dp(16), 0);
            all[i].setOnClickListener(v -> { trouble = n; pick(all); });
            body.addView(all[i], lp(MATCH, dp(50), 0, 20, 8, 20, 0));
        }
        pick(all);

        EditText e = new EditText(this);
        e.setHint(Lang.t("Kya hua, thoda likho"));
        e.setText(words);
        e.setTextSize(16);
        e.setTextColor(col(R.color.ink));
        e.setHintTextColor(col(R.color.muted));
        e.setMinLines(4);
        e.setGravity(Gravity.TOP);
        e.setPadding(dp(16), dp(14), dp(16), dp(14));
        e.setBackground(box(R.color.surface, 14));
        e.setFilters(new InputFilter[] {new InputFilter.LengthFilter(1000)});
        body.addView(e, lp(MATCH, WRAP, 0, 20, 16, 20, 0));

        LinearLayout r = row();
        LinearLayout m = column();
        m.addView(text("Phone ki jaankari jodo", 15, R.color.ink, true));
        m.addView(text(device(), 13, R.color.muted, false));
        r.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
        Switch s = new Switch(this);
        s.setChecked(phone);
        s.setContentDescription(Lang.t("Phone ki jaankari jodo"));
        tint(s);
        s.setOnCheckedChangeListener((v, on) -> phone = on);
        r.addView(s);
        body.addView(r, lp(MATCH, WRAP, 0, 20, 16, 20, 0));

        TextView send = button("Message bhejo", true);
        send.setOnClickListener(v -> {
            words = e.getText().toString().trim();
            if (trouble < 0 && words.isEmpty()) {
                Installer.toast(getApplicationContext(), Lang.t("Pehle dikkat chuno ya likho"));
                return;
            }
            String t = "JK Store: " + (trouble < 0 ? "" : Lang.t(TROUBLE[trouble])) + "\n" + words + (phone ? "\n\n" + device() : "");
            send(t);
        });
        body.addView(send, lp(MATCH, WRAP, 0, 20, 20, 20, 0));
        body.addView(text(Catalog.whatsapp.isEmpty() && Catalog.email.isEmpty() ? "Jis app se bhejna ho wahi chuno. Bhejne se pehle message dekh sakte ho."
                : "Bhejne se pehle message dekh sakte ho.", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 8, 20, 0));
    }

    private void pick(TextView[] all) {
        for (int i = 0; i < all.length; i++) {
            all[i].setBackground(box(i == trouble ? R.color.accent_soft : R.color.surface, 14));
            all[i].setTextColor(col(i == trouble ? R.color.accent : R.color.ink));
            all[i].setSelected(i == trouble);
        }
    }

    private String device() {
        return "JK Store " + Patch.version() + ", Android " + Build.VERSION.RELEASE + ", " + Build.MANUFACTURER + " " + Build.MODEL;
    }

    private void send(String t) {
        if (!Catalog.whatsapp.isEmpty()) {
            launch(new Intent(Intent.ACTION_VIEW, Uri.parse("https://wa.me/" + Catalog.whatsapp + "?text=" + Uri.encode(t))));
        } else if (!Catalog.email.isEmpty()) {
            launch(new Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:" + Uri.encode(Catalog.email, "@") + "?subject=" + Uri.encode("JK Store") + "&body=" + Uri.encode(t))));
        } else {
            launch(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, t), Lang.t("Message bhejo")));
        }
    }

    private void launch(Intent i) {
        try {
            startActivity(i);
        } catch (ActivityNotFoundException e) {
            Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili."));
        }
    }
}
