package com.jk.store;

import android.content.Intent;
import android.os.Bundle;
import android.os.ParcelFileDescriptor;
import android.view.Gravity;
import android.view.View;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

/** APK ya link asli hai ya nahi: jaanch, phir JK Store se hi install. Dost se bina internet aayi file bhi yahin. */
public final class ReceiveActivity extends PageActivity {
    /** Bahar se khuli file; kholne wali screen band ho jaaye tab bhi padhi ja sake. */
    static ParcelFileDescriptor waiting;

    private static final int EMPTY = 0, CHECKING = 1, DONE = 2;
    private int step = EMPTY, percent;
    private Origin.Result got;
    private TextView live;

    @Override String title() { return "APK check"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        String pkg = getIntent().getStringExtra("pkg");
        if (waiting != null) { ParcelFileDescriptor f = waiting; waiting = null; read(f); }
        else if (pkg != null) try { // phone me lagi app, jo abhi list me nahi (internet nahi)
            read(ParcelFileDescriptor.open(new File(getPackageManager().getApplicationInfo(pkg, 0).sourceDir), ParcelFileDescriptor.MODE_READ_ONLY));
        } catch (Exception e) {
            Diary.fail("receive", e);
        }
    }

    private File temp() { return new File(getCacheDir(), "aayi.apk"); }

    private void read(ParcelFileDescriptor fd) {
        step = CHECKING;
        percent = 0;
        got = null;
        render();
        File f = temp();
        android.content.Context c = getApplicationContext();
        new Thread(() -> {
            Origin.Result r;
            try {
                try (ParcelFileDescriptor hold = fd; InputStream in = new FileInputStream(hold.getFileDescriptor()); OutputStream out = new FileOutputStream(f)) {
                    long all = hold.getStatSize(), done = 0;
                    byte[] buf = new byte[262144];
                    int last = -1;
                    for (int n; (n = in.read(buf)) > 0; ) {
                        out.write(buf, 0, n);
                        done += n;
                        if (done > 2L << 30) throw new IOException("bahut badi file");
                        int p = all > 0 ? (int) (done * 100 / all) : 0;
                        if (p != last) { last = p; Catalog.UI.post(() -> { percent = p; if (live != null) live.setText(Lang.f("Jaanch raha hoon… %d%%", p)); }); }
                    }
                }
                r = Origin.look(c, f);
                if (r.code == Origin.UNKNOWN || r.code == Origin.FOREIGN) try { // list purani ho sakti hai: internet ho to ek baar taaza
                    Catalog.fetch(c);
                    r = Origin.look(c, f);
                } catch (Exception e) {
                    Diary.note("RECEIVE", "list taaza nahi hui, purani se jaancha");
                }
                if (r.code == Origin.OK) Installer.keep(c, r.app, f);
            } catch (Exception e) {
                Diary.fail("receive", e);
                r = new Origin.Result(Origin.BROKEN, null, "");
            }
            f.delete();
            Origin.Result end = r;
            Diary.note("RECEIVE", end.name + " nateeja " + end.code);
            Catalog.UI.post(() -> { got = end; step = DONE; if (!isDestroyed()) render(); });
        }, "receive").start();
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        live = null;
        if (step == CHECKING) {
            View s = new Lively.Seal(this);
            middle(s, 84, 48);
            live = text(Lang.f("Jaanch raha hoon… %d%%", percent), 17, R.color.ink, true);
            centre(live, 18);
            centre(text("File ka fingerprint milaya ja raha hai. Page band mat karo.", 14, R.color.muted, false), 6);
            return;
        }
        if (step == EMPTY) {
            how();
            return;
        }
        if (got.code == Origin.OK) good(got.app); else wrong();
    }

    private void middle(View v, int size, int top) {
        LinearLayout.LayoutParams p = lp(dp(size), dp(size), 0, 0, top, 0, 0);
        p.gravity = Gravity.CENTER_HORIZONTAL;
        body.addView(v, p);
    }

    private void centre(TextView t, int top) {
        t.setGravity(Gravity.CENTER);
        body.addView(t, lp(MATCH, WRAP, 0, 28, top, 28, 0));
    }

    private void good(App a) {
        View ic;
        if (a.icon == null || a.icon.isEmpty()) {
            ImageView i = new ImageView(this);
            try {
                File f = Installer.kept(this, a);
                android.content.pm.PackageInfo p = getPackageManager().getPackageArchiveInfo(f.getPath(), 0);
                if (p != null) { p.applicationInfo.sourceDir = p.applicationInfo.publicSourceDir = f.getPath(); i.setImageDrawable(getPackageManager().getApplicationIcon(p.applicationInfo)); }
                else i.setImageDrawable(getPackageManager().getApplicationIcon(a.pkg));
            } catch (Exception e) { i.setImageResource(R.drawable.ic_apps); }
            round(i, 22);
            ic = i;
        } else ic = icon(a, 96);
        middle(ic, 96, 20);
        centre(text(a.name, 23, R.color.ink, true), 14);
        centre(text(Lang.f("Version %s", a.versionName) + "  ·  " + a.sizeText(), 14, R.color.muted, false), 2);
        long have = a.installed(this);
        LinearLayout ok = row();
        ok.setGravity(Gravity.CENTER);
        ok.addView(new Lively.Seal(this), dp(22), dp(22));
        ok.addView(text("Asli file hai, JK Store se jaanchi hui", 15, R.color.ink, true), lp(WRAP, WRAP, 0, 8, 0, 0, 0));
        body.addView(ok, lp(MATCH, WRAP, 0, 20, 16, 20, 20));
        if (have > a.versionCode) { centre(text(Lang.f("Phone me isse naya version %s pehle se hai.", a.installedName(this)), 15, R.color.muted, false), 0); return; }
        if (!a.supported()) { centre(text(Lang.f("%s is phone par nahi chalegi.", a.name), 15, R.color.muted, false), 0); return; }
        body.addView(verifyButton(a), lp(MATCH, dp(48), 0, 28, 0, 28, 0));
        centre(text("Internet nahi lagega.", 13, R.color.muted, false), 10);
        TextView b = button("Doosri file chuno", false);
        b.setOnClickListener(v -> { buzz(v); choose(); });
        body.addView(b, lp(MATCH, WRAP, 0, 28, 14, 28, 0));
    }

    private void wrong() {
        TextView x = text("!", 40, R.color.on_accent, true);
        x.setGravity(Gravity.CENTER);
        x.setTextColor(0xFFFFFFFF);
        x.setBackground(circle(0xFFB3261E)); // chuna hua rang hara ho to bhi khatra laal hi
        middle(x, 84, 40);
        String t, s;
        switch (got.code) {
            case Origin.FAKE: t = "Ye asli file nahi hai"; s = "Kisi ne ise badla hai, isliye install nahi hogi. Asli app JK Store se hi lo."; break;
            case Origin.UNKNOWN: t = "Abhi jaanch nahi ho payi"; s = "Ye version tumhari list se naya hai. Internet on karke file dobara kholo."; break;
            case Origin.FOREIGN: t = "Ye JK Store ki app nahi hai"; s = "JK Store sirf apni apps install karta hai."; break;
            default: t = "File nahi khuli"; s = "File adhoori aayi hai ya APK nahi hai. Dost se dobara mangwao.";
        }
        centre(text(t, 21, R.color.ink, true), 18);
        if (!got.name.isEmpty()) centre(text(got.name, 15, R.color.ink, false), 4);
        centre(text(s, 15, R.color.muted, false), 8);
        App a = got.code == Origin.FAKE ? named() : null;
        TextView b = button(a != null ? "Asli app dekho" : "Doosri file chuno", true);
        b.setOnClickListener(v -> { buzz(v); if (a != null) openDetail(a, null, null); else choose(); });
        body.addView(b, lp(MATCH, WRAP, 0, 28, 22, 28, 0));
    }

    private App named() {
        for (App a : Catalog.apps) if (a.name.equals(got.name)) return a;
        return null;
    }

    private void how() {
        middle(new Lively.Seal(this), 84, 18);
        centre(text("Tumhari JK app asli hai?", 23, R.color.ink, true), 14);
        centre(text("Kisi ne APK ya link bheja hai? Install se pehle yahan jaancho.", 16, R.color.muted, false), 6);
        TextView b = button("File chuno", true);
        b.setOnClickListener(v -> { buzz(v); choose(); });
        body.addView(b, lp(MATCH, WRAP, 0, 28, 20, 28, 0));
        centre(text("File aksar Downloads ya Quick Share folder me hoti hai.", 13, R.color.muted, false), 10);
        link();
    }

    /** Keyboard ke upar dabba aur jawab dono dikhein. */
    private void show(View e, View say) {
        for (int ms : new int[] {60, 450}) body.postDelayed(() -> {
            if (isDestroyed() || !e.hasFocus() || say.getParent() != body) return;
            scroll.smoothScrollTo(0, Math.max(0, Math.min(e.getTop() - dp(8), say.getBottom() + dp(16) - scroll.getHeight() + scroll.getPaddingBottom())));
        }, ms);
    }

    /** Link kholta nahi, sirf uska pata milata hai. */
    private void link() {
        heading("Download link jaancho");
        android.widget.EditText e = new android.widget.EditText(this);
        e.setHint("https://");
        e.setContentDescription(Lang.t("Link yahan paste karo"));
        e.setSingleLine(true);
        e.setInputType(android.text.InputType.TYPE_CLASS_TEXT | android.text.InputType.TYPE_TEXT_VARIATION_URI);
        e.setTextSize(16);
        e.setTextColor(col(R.color.ink));
        e.setHintTextColor(col(R.color.muted));
        e.setBackground(box(R.color.surface, 14));
        e.setPadding(dp(16), 0, dp(16), 0);
        body.addView(e, lp(MATCH, dp(54), 0, 20, 0, 20, 0));
        TextView say = text("Link yahan paste karo", 15, R.color.muted, false);
        say.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        body.addView(say, lp(MATCH, WRAP, 0, 20, 10, 20, 20));
        e.setOnFocusChangeListener((v, on) -> { if (on) show(e, say); });
        e.addTextChangedListener(new android.text.TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(android.text.Editable x) {
                String s = x.toString().trim();
                boolean ask = !s.matches("(?s).*\\S\\.\\S{2,}.*"), ok = !ask && Origin.ours(s);
                say.setText(Lang.t(ask ? "Link yahan paste karo" : ok ? "Ye link JK Store ka hai. Download ke baad file bhi jaancho." : "Ye JK Store ka link nahi hai. Isse app install mat karo."));
                say.setPadding(ask ? 0 : dp(16), ask ? 0 : dp(14), ask ? 0 : dp(16), ask ? 0 : dp(14));
                say.setTextColor(ask ? col(R.color.muted) : 0xFFFFFFFF);
                android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
                g.setCornerRadius(dp(16));
                g.setColor(ok ? 0xFF1B7447 : 0xFFB3261E);
                say.setBackground(ask ? null : g);
                show(e, say);
            }
        });
    }

    private void choose() {
        try {
            startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
                    .putExtra(Intent.EXTRA_MIME_TYPES, new String[] {ApkProvider.TYPE, "application/octet-stream"}), 91);
        } catch (android.content.ActivityNotFoundException e) {
            Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili."));
        }
    }

    @Override protected void onActivityResult(int request, int result, Intent d) {
        super.onActivityResult(request, result, d);
        if (request != 91 || result != RESULT_OK || d == null || d.getData() == null) return;
        try {
            ParcelFileDescriptor f = getContentResolver().openFileDescriptor(d.getData(), "r");
            if (f != null) read(f);
        } catch (IOException | RuntimeException e) {
            Diary.fail("receive", e);
            Installer.toast(getApplicationContext(), Lang.t("File nahi khuli"));
        }
    }
}
