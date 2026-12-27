package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.util.Base64;
import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.security.Signature;
import java.security.cert.CertificateFactory;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Patch: bina naya APK lagaye chhote sudhar. Sirf data aata hai (shabd, rang, hissa on ya band), code kabhi nahi.
 * JK ki signing key se sign na ho, kisi aur version ka ho ya purana ho to lagta hi nahi. Banane wala: tools/patch.py.
 */
final class Patch {
    static final String MARK = "JKPATCH1\n"; // sign ke aage: is key ka koi aur sign yahan kaam na aaye
    /** Patch inhi ko on/band kar sakta hai. Lock, PIN, update aur suraksha isme kabhi nahi. */
    static final Set<String> CAN = new HashSet<>(Arrays.asList("mood", "z_check", "z_story", "z_reels", "z_game", "z_mood", "z_pack", "z_top", "z_soon",
            "weather", "glass", "tilt", "film", "mini", "tone", "sound", "suggest", "gamemode", "rest", "buzz"));
    private static final Pattern SLOT = Pattern.compile("%[^%a-zA-Z]*[a-zA-Z%]");
    private static final long SAFE = 30000;

    int n;
    final Map<String, String[]> words = new HashMap<>(); // Hinglish, English, Hindi, Gujarati
    final Map<String, int[]> colors = new HashMap<>();   // din, raat
    final Map<String, Boolean> normal = new HashMap<>();
    final Set<String> off = new HashSet<>();
    final List<String[]> news = new ArrayList<>();

    private static final Patch NONE = new Patch();
    static volatile Patch now = NONE;
    private static boolean loaded;
    private static long born;

    /** Phone me rakha patch; pehli screen banne se pehle, ek hi baar. */
    static synchronized void load(Context c) {
        if (loaded) return;
        loaded = true;
        born = android.os.SystemClock.elapsedRealtime();
        File f = file(c);
        if (!f.exists()) return;
        try (InputStream in = new FileInputStream(f)) {
            Patch p = read(c, new JSONObject(new String(Catalog.read(in), "UTF-8")), BuildConfig.VERSION_CODE);
            if (bad(c) == p.n) throw new IOException("ye patch band hai");
            now = p;
            Catalog.UI.postDelayed(() -> prefs(c).edit().remove("patch_crash").apply(), SAFE);
        } catch (Exception e) { // naye version par purana patch bhi yahin hat jaata hai
            f.delete();
        }
    }

    /** List ke saath aaye patch me se is version ka; background thread par. true = naya laga. */
    static synchronized boolean take(Context c, JSONArray all) {
        load(c);
        for (int i = 0; all != null && i < all.length(); i++) try {
            JSONObject o = all.getJSONObject(i);
            if (o.optInt("code") != BuildConfig.VERSION_CODE || o.optInt("patch") <= now.n || o.optInt("patch") == bad(c)) continue;
            Patch p = read(c, o, BuildConfig.VERSION_CODE);
            if (p.n <= now.n || p.n == bad(c)) continue;
            File f = file(c), t = new File(f.getPath() + ".tmp");
            try (FileOutputStream out = new FileOutputStream(t)) { out.write(o.toString().getBytes("UTF-8")); }
            if (!t.renameTo(f)) throw new IOException("patch nahi rakha");
            prefs(c).edit().remove("patch_crash").apply();
            now = p;
            Diary.note("UPDATE", "JK Store patch " + p.n + " laga");
            return true;
        } catch (Exception e) {
            Diary.fail("store patch", e);
        }
        return false;
    }

    /** Khulte hi 2 baar crash: ye patch hata do, agla number phir chalega. */
    static void crashed(Context c) {
        if (now.n == 0 || android.os.SystemClock.elapsedRealtime() - born > SAFE) return;
        int times = prefs(c).getInt("patch_crash", 0) + 1;
        SharedPreferences.Editor e = prefs(c).edit().putInt("patch_crash", times);
        if (times >= 2) {
            e.remove("patch_crash").putString("patch_bad", BuildConfig.VERSION_CODE + ":" + now.n);
            file(c).delete();
        }
        e.commit(); // app abhi band hone wali hai
    }

    /** Sign, app, version aur har cheez ki jaanch. Ek bhi galat to poora patch nahi. */
    static Patch read(Context c, JSONObject o, int code) throws Exception {
        String s = o.getString("data");
        if (s.length() > 300000) throw new IOException("patch bahut bada");
        Signature g = Signature.getInstance("SHA256withRSA");
        g.initVerify(CertificateFactory.getInstance("X.509").generateCertificate(new ByteArrayInputStream(mine(c))).getPublicKey());
        g.update((MARK + s).getBytes("UTF-8"));
        if (!g.verify(Base64.decode(o.getString("sig"), Base64.DEFAULT))) throw new SecurityException("patch par JK ka sign nahi");
        return parse(new JSONObject(s), code);
    }

    static Patch parse(JSONObject d, int code) throws Exception {
        if (!d.getString("app").equals("com.jk.store") || d.getInt("code") != code || d.getInt("patch") < 1) throw new IOException("patch is version ka nahi");
        Patch p = new Patch();
        p.n = d.getInt("patch");
        JSONObject w = part(d, "words"), k = part(d, "colors"), m = part(d, "normal");
        for (Iterator<String> i = w.keys(); i.hasNext(); ) {
            String key = i.next();
            String[] v = four(w.getJSONArray(key));
            for (String x : v) if (!x.isEmpty() && !slots(x).equals(slots(key))) throw new JSONException("%s ki jagah alag: " + key);
            p.words.put(key, v);
        }
        for (Iterator<String> i = k.keys(); i.hasNext(); ) {
            String key = i.next();
            JSONArray v = k.getJSONArray(key);
            p.colors.put(key, new int[] {Color.parseColor(v.getString(0)), Color.parseColor(v.getString(1))});
        }
        for (Iterator<String> i = m.keys(); i.hasNext(); ) {
            String key = i.next();
            if (CAN.contains(key)) p.normal.put(key, m.getBoolean(key));
        }
        JSONArray off = d.optJSONArray("off"), news = d.optJSONArray("news");
        for (int i = 0; off != null && i < off.length(); i++) if (CAN.contains(off.getString(i))) p.off.add(off.getString(i));
        for (int i = 0; news != null && i < news.length(); i++) p.news.add(four(news.getJSONArray(i)));
        return p;
    }

    private static JSONObject part(JSONObject d, String k) { JSONObject o = d.optJSONObject(k); return o == null ? new JSONObject() : o; }

    private static String[] four(JSONArray a) throws JSONException {
        String[] v = new String[4];
        for (int i = 0; i < 4; i++) v[i] = a.getString(i);
        return v;
    }

    private static List<String> slots(String s) {
        List<String> l = new ArrayList<>();
        for (Matcher m = SLOT.matcher(s); m.find(); ) l.add(m.group());
        return l;
    }

    /** Is bhasha me patch ka shabd; na ho to null. */
    static String word(String s, int lang) {
        String[] v = now.words.get(s);
        return v == null || v[lang].isEmpty() ? null : v[lang];
    }

    /** Patch ka rang; na ho to wahi. */
    static int color(Context c, int id, int was) {
        if (now.colors.isEmpty()) return was;
        int[] v = now.colors.get(c.getResources().getResourceEntryName(id));
        boolean night = (c.getResources().getConfiguration().uiMode & android.content.res.Configuration.UI_MODE_NIGHT_MASK) == android.content.res.Configuration.UI_MODE_NIGHT_YES;
        return v == null ? was : v[night ? 1 : 0];
    }

    /** Kharab hissa band > user ki pasand > patch ka shuruaati haal > app ka apna. */
    static boolean on(Context c, String key, boolean normal) {
        Patch p = now;
        if (p.off.contains(key)) return false;
        Boolean b = p.normal.get(key);
        return prefs(c).getBoolean(key, b == null ? normal : b);
    }

    /** "1.0.7" ya "1.0.7 · Patch 1" */
    static String version() { return BuildConfig.VERSION_NAME + (now.n > 0 ? " · Patch " + now.n : ""); }

    static List<String[]> news() { return Collections.unmodifiableList(now.news); }

    static byte[] mine(Context c) throws Exception {
        PackageInfo p = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNATURES);
        return p.signatures[0].toByteArray();
    }

    private static int bad(Context c) {
        String[] s = prefs(c).getString("patch_bad", "0:0").split(":");
        return s[0].equals(String.valueOf(BuildConfig.VERSION_CODE)) ? Integer.parseInt(s[1]) : 0;
    }

    private static File file(Context c) { return new File(c.getFilesDir(), "patch.json"); }
    private static SharedPreferences prefs(Context c) { return UpdateJob.prefs(c); }
    private Patch() {}
}
