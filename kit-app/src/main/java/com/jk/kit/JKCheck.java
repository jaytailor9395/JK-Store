// JK Store check: apni app ke package me rakho aur pehli line badlo.
package com.jk.kit;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.net.Uri;
import android.os.Build;
import java.util.Locale;

/**
 * App JK Store se lagi hai ya bahar se. Bahar se ho to 7 din chalti hai, phir sirf JK Store se lagane par.
 * Istemal: MainActivity ke onResume() me  JKCheck.run(this);
 */
public final class JKCheck {
    private static final String STORE = "com.jk.store.test";
    private static final String PAGE = "https://jaytailor9395.github.io/JK-Store/?a=";
    private static final String CERT = "";   // chaho to: apni signing key ka SHA-256 (chhote akshar, bina :). Badli hui APK turant band
    private static final int DAYS = 7;
    private static final long DAY = 86400000L;

    private static AlertDialog shown;
    private static boolean told;

    /** true = app chalne do. false = band karne wala message dikh raha hai. */
    public static boolean run(Activity a) {
        if ((a.getApplicationInfo().flags & ApplicationInfo.FLAG_DEBUGGABLE) != 0) return true; // Android Studio se chalate waqt nahi
        if (shown != null) { try { shown.dismiss(); } catch (RuntimeException ignored) { /* screen ja chuki */ } shown = null; }
        if (!CERT.isEmpty() && !signed(a)) { show(a, 2, 0); return false; }
        int left = left(a);
        if (left >= DAYS + 1) return true;
        if (left > 0) { if (!told) { told = true; show(a, 0, left); } return true; }
        show(a, 1, 0);
        return false;
    }

    /** Bache hue din; DAYS + 1 = JK Store se lagi hai. */
    static int left(Context c) {
        SharedPreferences p = c.getSharedPreferences("jkcheck", Context.MODE_PRIVATE);
        String key = c.getPackageCodePath(); // har install par badalta hai
        if (key.equals(p.getString("ok", ""))) return DAYS + 1; // ek baar pass: internet ya JK Store na ho tab bhi chalegi
        String who;
        try {
            PackageManager m = c.getPackageManager();
            who = Build.VERSION.SDK_INT >= 30 ? m.getInstallSourceInfo(c.getPackageName()).getInstallingPackageName() : m.getInstallerPackageName(c.getPackageName());
        } catch (Exception e) {
            return DAYS + 1; // phone jawab na de to user ko mat roko
        }
        if (STORE.equals(who)) {
            p.edit().clear().putString("ok", key).apply();
            return DAYS + 1;
        }
        long now = System.currentTimeMillis(), from = p.getLong("from", 0), top = Math.max(now, p.getLong("top", 0)); // ghadi peeche karne se din nahi badhte
        if (from == 0) from = top;
        p.edit().putLong("from", from).putLong("top", top).apply();
        return (int) Math.max(0, DAYS - (top - from) / DAY);
    }

    private static boolean signed(Context c) {
        try {
            PackageInfo p = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNATURES);
            for (Signature s : p.signatures) {
                StringBuilder x = new StringBuilder();
                for (byte b : java.security.MessageDigest.getInstance("SHA-256").digest(s.toByteArray())) x.append(String.format("%02x", b));
                if (CERT.contentEquals(x)) return true;
            }
            return false;
        } catch (Exception e) {
            return true;
        }
    }

    private static final String[][] EN = {{"Please install this app from JK Store", "This copy was installed from outside. Open JK Store and tap Verify. Your data stays.\n\nDays left: %d"},
        {"Please install this app from JK Store", "The 7 days are over. Open JK Store and tap Verify. Your data stays."},
        {"This is not the real app", "Someone changed this copy. Remove it and install the real one from JK Store."}, {"Open JK Store", "Later", "Close"}};
    private static final String[][] GU = {{"આ એપ JK Store માંથી ઇન્સ્ટોલ કરો", "આ એપ બહારથી ઇન્સ્ટોલ થઈ છે. JK Store ખોલો અને વેરિફાય દબાવો. તમારો ડેટા રહેશે.\n\nબાકી દિવસ: %d"},
        {"આ એપ JK Store માંથી ઇન્સ્ટોલ કરો", "7 દિવસ પૂરા થયા. JK Store ખોલો અને વેરિફાય દબાવો. તમારો ડેટા રહેશે."},
        {"આ અસલી એપ નથી", "કોઈએ આ એપ બદલી છે. એને કાઢીને અસલી એપ JK Store માંથી ઇન્સ્ટોલ કરો."}, {"JK Store ખોલો", "પછી", "બંધ કરો"}};
    private static final String[][] HI = {{"यह ऐप JK Store से इंस्टॉल करें", "यह ऐप बाहर से इंस्टॉल हुई है। JK Store खोलें और वेरिफ़ाई दबाएं। आपका डेटा रहेगा।\n\nबाकी दिन: %d"},
        {"यह ऐप JK Store से इंस्टॉल करें", "7 दिन पूरे हुए। JK Store खोलें और वेरिफ़ाई दबाएं। आपका डेटा रहेगा।"},
        {"यह असली ऐप नहीं है", "किसी ने यह ऐप बदली है। इसे हटाकर असली ऐप JK Store से इंस्टॉल करें।"}, {"JK Store खोलें", "बाद में", "बंद करें"}};

    private static void show(Activity a, int kind, int left) {
        String l = Locale.getDefault().getLanguage();
        String[][] w = l.equals("gu") ? GU : l.equals("hi") ? HI : EN;
        AlertDialog.Builder b = new AlertDialog.Builder(a).setTitle(w[kind][0]).setMessage(kind == 0 ? String.format(Locale.US, w[0][1], left) : w[kind][1])
                .setCancelable(kind == 0).setPositiveButton(w[3][0], (d, x) -> open(a));
        if (kind == 0) b.setNegativeButton(w[3][1], null); else b.setNegativeButton(w[3][2], (d, x) -> a.finishAffinity());
        shown = b.show();
    }

    private static void open(Activity a) {
        try {
            a.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("jkstore://app?id=" + a.getPackageName())));
        } catch (ActivityNotFoundException e) { // JK Store nahi hai: uska download page
            try { a.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(PAGE + a.getPackageName()))); } catch (ActivityNotFoundException ignored) { /* browser bhi nahi */ }
        }
    }

    private JKCheck() {}
}
