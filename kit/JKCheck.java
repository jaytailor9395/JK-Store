// JK Store check: apni app ke package me rakho aur pehli line badlo.
package com.jk.yourapp;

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
import android.os.SystemClock;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * App sirf tab chalti hai jab JK Store ne lagayi ho, aur JK Store par usse naya version na ho. Koi din ki chhoot nahi.
 * Istemal: MainActivity ke onResume() me  JKCheck.run(this);   Manifest me INTERNET permission chahiye.
 */
public final class JKCheck {
    private static final String STORE = "com.jk.store";
    private static final String PAGE = "https://jaytailor9395.github.io/JK-Store/?a=";
    private static final String LIST = "https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/apps.json";
    private static final String CERT = "";   // chaho to: apni signing key ka SHA-256 (chhote akshar, bina :). Badli hui APK turant band
    static final int OPEN = -1, OUTSIDE = 0, FAKE = 1, UPDATE = 2;

    private static AlertDialog shown;
    private static long asked;

    /** true = app chalne do. false = band karne wala message dikh raha hai. */
    public static boolean run(Activity a) {
        if ((a.getApplicationInfo().flags & ApplicationInfo.FLAG_DEBUGGABLE) != 0) return true; // Android Studio se chalate waqt nahi
        if (shown != null) { try { shown.dismiss(); } catch (RuntimeException ignored) { /* screen ja chuki */ } shown = null; }
        int s = state(a);
        if (s != OPEN) show(a, s);
        if (s == OPEN || s == UPDATE) ask(a); // wapas liya hua update rasta khol deta hai
        return s == OPEN;
    }

    static int state(Context c) {
        if (!CERT.isEmpty() && !signed(c)) return FAKE;
        String who = null;
        try {
            PackageManager m = c.getPackageManager();
            who = Build.VERSION.SDK_INT >= 30 ? m.getInstallSourceInfo(c.getPackageName()).getInstallingPackageName() : m.getInstallerPackageName(c.getPackageName());
        } catch (Exception ignored) { /* pata nahi chala: bahar se maano */ }
        if (!STORE.equals(who)) return OUTSIDE;
        return prefs(c).getInt("newest", 0) > version(c) ? UPDATE : OPEN;
    }

    private static SharedPreferences prefs(Context c) { return c.getSharedPreferences("jkcheck", Context.MODE_PRIVATE); }

    private static int version(Context c) {
        try { return c.getPackageManager().getPackageInfo(c.getPackageName(), 0).versionCode; } catch (Exception e) { return Integer.MAX_VALUE; }
    }

    /** JK Store ki list me is app ka naya versionCode; list me na ho to 0. */
    static int newest(String list, String pkg) {
        int i = list.indexOf("\"package\": \"" + pkg + "\"");
        if (i < 0) return 0;
        Matcher m = Pattern.compile("\"versionCode\":\\s*(\\d{1,9})").matcher(list);
        return m.find(i) ? Integer.parseInt(m.group(1)) : 0;
    }

    /** List se poochho, das minute me ek baar. Internet na ho to pichhla jawab chalta hai. */
    private static void ask(Activity a) {
        long now = SystemClock.elapsedRealtime();
        if (asked != 0 && now - asked < 600000L) return;
        asked = now;
        new Thread(() -> {
            HttpURLConnection c = null;
            try {
                c = (HttpURLConnection) new URL(LIST + "?t=" + System.currentTimeMillis()).openConnection();
                c.setConnectTimeout(8000);
                c.setReadTimeout(12000);
                c.setUseCaches(false);
                if (c.getResponseCode() != 200) { asked = 0; return; }
                InputStream in = c.getInputStream();
                ByteArrayOutputStream b = new ByteArrayOutputStream();
                byte[] x = new byte[16384];
                for (int n; (n = in.read(x)) > 0 && b.size() < 4000000; ) b.write(x, 0, n);
                int v = newest(b.toString("UTF-8"), a.getPackageName());
                if (v == 0) return;
                boolean before = state(a) == UPDATE;
                prefs(a).edit().putInt("newest", v).apply();
                if (before != (state(a) == UPDATE)) a.runOnUiThread(() -> { if (!a.isFinishing() && !a.isDestroyed()) run(a); });
            } catch (Exception e) {
                asked = 0;
            } finally {
                if (c != null) c.disconnect();
            }
        }).start();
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

    private static final String[][] EN = {{"Please install this app from JK Store", "This app only works when it is installed from JK Store. Open JK Store and tap Verify. Your data stays."},
        {"This is not the real app", "Someone changed this copy. Remove it and install the real one from JK Store."},
        {"Update required", "A new version is ready in JK Store. Update to keep using this app. Your data stays."}, {"Open JK Store", "Close"}};
    private static final String[][] GU = {{"આ એપ JK Store માંથી ઇન્સ્ટોલ કરો", "આ એપ ફક્ત JK Store માંથી ઇન્સ્ટોલ કરો તો જ ચાલે છે. JK Store ખોલો અને વેરિફાય દબાવો. તમારો ડેટા રહેશે."},
        {"આ અસલી એપ નથી", "કોઈએ આ એપ બદલી છે. એને કાઢીને અસલી એપ JK Store માંથી ઇન્સ્ટોલ કરો."},
        {"અપડેટ જરૂરી છે", "JK Store માં નવું વર્ઝન આવી ગયું છે. એપ વાપરવા માટે અપડેટ કરો. તમારો ડેટા રહેશે."}, {"JK Store ખોલો", "બંધ કરો"}};
    private static final String[][] HI = {{"यह ऐप JK Store से इंस्टॉल करें", "यह ऐप सिर्फ़ JK Store से इंस्टॉल करने पर चलती है। JK Store खोलें और वेरिफ़ाई दबाएं। आपका डेटा रहेगा।"},
        {"यह असली ऐप नहीं है", "किसी ने यह ऐप बदली है। इसे हटाकर असली ऐप JK Store से इंस्टॉल करें।"},
        {"अपडेट ज़रूरी है", "JK Store में नया वर्ज़न आ गया है। ऐप चलाने के लिए अपडेट करें। आपका डेटा रहेगा।"}, {"JK Store खोलें", "बंद करें"}};

    private static void show(Activity a, int kind) {
        String l = Locale.getDefault().getLanguage();
        String[][] w = l.equals("gu") ? GU : l.equals("hi") ? HI : EN;
        shown = new AlertDialog.Builder(a).setTitle(w[kind][0]).setMessage(w[kind][1]).setCancelable(false)
                .setPositiveButton(w[3][0], (d, x) -> { open(a); a.finishAffinity(); }).setNegativeButton(w[3][1], (d, x) -> a.finishAffinity()).show();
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
