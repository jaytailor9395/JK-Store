package com.jk.store;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONArray;
import org.json.JSONObject;

/** Apps ki list laata hai; offline ho to pichli saved list dikhata hai. */
final class Catalog {
    interface Done { void done(boolean online); }

    static List<App> apps = new ArrayList<>(); // jo dikhani hain
    private static volatile List<App> all = new ArrayList<>(); // server ki poori list

    static List<App> all() { return all; }

    /** Chhupi hui apps, bachchon ka mode aur beta club ke hisaab se. */
    private static List<App> sift(Context c, List<App> raw) {
        android.content.SharedPreferences p = UpdateJob.prefs(c);
        java.util.Set<String> hide = p.getStringSet("hidden", java.util.Collections.emptySet());
        boolean kids = Kids.on(c), beta = p.getBoolean("beta", false);
        List<App> out = new ArrayList<>();
        for (App a : raw) {
            App b = beta && a.beta != null && a.beta.versionCode > a.versionCode && a.beta.supported() ? a.beta : a;
            if (!hide.contains(a.pkg) && !(a.apk.isEmpty() && b == a) && (!kids || Kids.fits(a))) out.add(b);
        }
        return out;
    }

    /** Pasand badli: wahi list naye hisaab se. */
    static void again(Context c) { apps = sift(c, all); }
    static volatile List<Banner.Item> banners = new ArrayList<>();
    // store/contact.json se
    static volatile String email = "", whatsapp = "", devName = "JK", devAbout = "", site = "";
    static volatile Map<String, String> links = new HashMap<>();
    static final Handler UI = new Handler(Looper.getMainLooper());
    private static final ExecutorService BG = Executors.newSingleThreadExecutor();

    static App find(String pkg) {
        for (App a : apps) if (a.pkg.equals(pkg)) return a;
        return null;
    }

    static void loadSaved(Context c) {
        try (InputStream in = new FileInputStream(file(c))) {
            apps = sift(c, all = parse(read(in)));
        } catch (Exception ignored) {
            // Pehli baar khula hai: saved list abhi nahi hai.
        }
    }

    static void refresh(Context context, Done cb) {
        Context c = context.getApplicationContext();
        BG.execute(() -> {
            List<App> fresh = null;
            try {
                fresh = fetch(c);
                Installer.sweep(c);
            } catch (Exception e) {
                Diary.fail("catalog", e);
            }
            final List<App> result = fresh;
            UI.post(() -> {
                if (result != null) {
                    apps = result;
                    UpdateJob.markSeen(c, result);
                    HomeWidget.refresh(c);
                    Cast.deliver(c, true);
                }
                cb.done(result != null);
            });
        });
    }

    /** Network se nayi list; background thread par hi chalao. */
    static synchronized List<App> fetch(Context c) throws Exception {
        byte[] b = get(BuildConfig.BASE_URL + (BuildConfig.DEBUG ? UpdateJob.prefs(c).getString("test_list", BuildConfig.LIST) : BuildConfig.LIST));
        List<App> raw = parse(b), list = sift(c, raw);
        all = raw;
        String test = BuildConfig.DEBUG ? UpdateJob.prefs(c).getString("test_patch", "") : "";
        Patch.take(c, test.isEmpty() ? new JSONObject(new String(b, "UTF-8")).optJSONArray("patches") : new JSONArray(test));
        String shut = BuildConfig.DEBUG ? UpdateJob.prefs(c).getString("test_shut", "") : "";
        if (!shut.isEmpty()) Shut.parse(new JSONObject(shut));
        Diary.note("LIST", list.size() + " apps aayi");
        try (FileOutputStream out = new FileOutputStream(file(c))) { out.write(b); }
        return list;
    }

    private static File file(Context c) { return new File(c.getFilesDir(), "apps.json"); }

    private static List<App> parse(byte[] b) throws Exception {
        JSONObject o = new JSONObject(new String(b, "UTF-8"));
        JSONArray arr = o.getJSONArray("apps");
        List<App> out = new ArrayList<>();
        for (int i = 0; i < arr.length(); i++) try {
            out.add(App.from(arr.getJSONObject(i), BuildConfig.BASE_URL));
        } catch (org.json.JSONException e) { // ek galat app poori list na roke
            Diary.fail("list", e);
        }
        List<Banner.Item> top = new ArrayList<>();
        Banner.Item.parse(o.optJSONArray("banners"), BuildConfig.BASE_URL, top);
        banners = top;
        Fest.fix(o.optJSONArray("festivals"));
        Shut.parse(o.optJSONObject("maintenance"));
        Cast.parse(o.optJSONArray("broadcast"), BuildConfig.BASE_URL);
        Story.parse(o.optJSONArray("stories"), BuildConfig.BASE_URL);
        ComingActivity.parse(o.optJSONArray("soon"), o.optJSONObject("vote"), BuildConfig.BASE_URL);
        JSONObject r = o.optJSONObject("reviews");
        Reviews.project = r == null ? "" : r.optString("project");
        Reviews.key = r == null ? "" : r.optString("apiKey");
        JSONObject k = o.optJSONObject("contact");
        email = k == null ? "" : k.optString("email").trim();
        whatsapp = k == null ? "" : indian(k.optString("whatsapp").replaceAll("[^0-9]", ""));
        String dev = k == null ? "" : k.optString("developer").trim();
        devName = dev.isEmpty() ? "JK" : dev;
        devAbout = k == null ? "" : k.optString("about").trim();
        String w = k == null ? "" : k.optString("site").trim(); // share link ka page
        site = w.startsWith("https://") ? w : "";
        Map<String, String> l = new HashMap<>();
        for (String p : InfoActivity.PLACES) {
            String id = p.toLowerCase(java.util.Locale.ROOT), u = k == null || k.optJSONObject("links") == null ? "" : k.optJSONObject("links").optString(id);
            String digits = u.replaceAll("[^0-9]", "");
            if (u.startsWith("https://")) l.put(id, u);
            else if (digits.length() >= 10 && u.matches("[0-9+ -]+")) { // sirf number likha ho to bhi chale
                if (id.equals("whatsapp")) l.put(id, "https://wa.me/" + indian(digits));
                if (id.equals("telegram")) l.put(id, "https://t.me/+" + indian(digits));
            }
        }
        links = l;
        return out;
    }

    /** 10 ank ka number: aage 91. */
    private static String indian(String n) { return n.length() == 10 ? "91" + n : n; }

    /** App ka page kholne wala link: site ho to website ka, warna seedha JK Store ka. */
    static String link(App a) { return site.isEmpty() ? "jkstore://app?id=" + a.pkg : site + (site.contains("?") ? "&" : "?") + "a=" + a.pkg; }

    static HttpURLConnection open(String url) throws IOException { return open(url, 0); }
    static HttpURLConnection open(String url, long from) throws IOException { return open(url, from, 0); }

    /** Server pal bhar ke liye byast ho (503, 429…) ya jawab na aaye to 2 baar aur: 0.8 aur 2.4 second baad. */
    static HttpURLConnection open(String url, long from, long to) throws IOException {
        if (!url.startsWith("https://")) throw new IOException("https only");
        for (int go = 1; ; go++) {
            HttpURLConnection h = (HttpURLConnection) new URL(url).openConnection();
            h.setConnectTimeout(15000);
            h.setReadTimeout(30000);
            h.setRequestProperty("Accept-Encoding", "identity"); // beech se lene ke liye asli byte chahiye
            if (from > 0 || to > 0) h.setRequestProperty("Range", "bytes=" + from + "-" + (to > 0 ? to - 1 : ""));
            IOException wrong;
            boolean again;
            try {
                int code = Vitals.answer(h);
                if (code == 200 || code == 206) { Clock.heard(h.getDate()); return h; }
                wrong = new IOException("HTTP " + code);
                again = code == 429 || code >= 500;
            } catch (IOException e) {
                wrong = e;
                again = !(e instanceof javax.net.ssl.SSLException) && !(e instanceof java.net.UnknownHostException);
            }
            h.disconnect();
            if (!again || go == 3) throw wrong;
            android.os.SystemClock.sleep(go == 1 ? 800 : 2400);
        }
    }

    static byte[] get(String url) throws IOException {
        HttpURLConnection h = open(url);
        try (InputStream in = h.getInputStream()) {
            return read(in);
        } finally {
            h.disconnect();
        }
    }

    private static final int MAX = 40 << 20; // galat server memory na bhar de

    static byte[] read(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[16384];
        for (int n; (n = in.read(buf)) > 0; ) {
            out.write(buf, 0, n);
            if (out.size() > MAX) throw new IOException("bahut badi file");
        }
        return out.toByteArray();
    }

    private Catalog() {}
}
