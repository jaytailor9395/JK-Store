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

    static List<App> apps = new ArrayList<>();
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
            apps = parse(read(in));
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
        byte[] b = get(BuildConfig.BASE_URL + BuildConfig.LIST);
        List<App> list = parse(b);
        Diary.note("LIST", list.size() + " apps aayi");
        try (FileOutputStream out = new FileOutputStream(file(c))) { out.write(b); }
        return list;
    }

    private static File file(Context c) { return new File(c.getFilesDir(), "apps.json"); }

    private static List<App> parse(byte[] b) throws Exception {
        JSONObject o = new JSONObject(new String(b, "UTF-8"));
        JSONArray arr = o.getJSONArray("apps");
        List<App> out = new ArrayList<>();
        for (int i = 0; i < arr.length(); i++) out.add(App.from(arr.getJSONObject(i), BuildConfig.BASE_URL));
        List<Banner.Item> top = new ArrayList<>();
        Banner.Item.parse(o.optJSONArray("banners"), BuildConfig.BASE_URL, top);
        banners = top;
        Fest.fix(o.optJSONArray("festivals"));
        Cast.parse(o.optJSONArray("broadcast"), BuildConfig.BASE_URL);
        JSONObject r = o.optJSONObject("reviews");
        Reviews.project = r == null ? "" : r.optString("project");
        Reviews.key = r == null ? "" : r.optString("apiKey");
        JSONObject k = o.optJSONObject("contact");
        email = k == null ? "" : k.optString("email").trim();
        whatsapp = k == null ? "" : k.optString("whatsapp").replaceAll("[^0-9]", "");
        String dev = k == null ? "" : k.optString("developer").trim();
        devName = dev.isEmpty() ? "JK" : dev;
        devAbout = k == null ? "" : k.optString("about").trim();
        String w = k == null ? "" : k.optString("site").trim(); // share link ka page
        site = w.startsWith("https://") ? w : "";
        Map<String, String> l = new HashMap<>();
        for (String p : InfoActivity.PLACES) {
            String id = p.toLowerCase(java.util.Locale.ROOT), u = k == null || k.optJSONObject("links") == null ? "" : k.optJSONObject("links").optString(id);
            if (u.startsWith("https://")) l.put(id, u);
        }
        links = l;
        return out;
    }

    /** App ka page kholne wala link: site ho to website ka, warna seedha JK Store ka. */
    static String link(App a) { return site.isEmpty() ? "jkstore://app?id=" + a.pkg : site + (site.contains("?") ? "&" : "?") + "a=" + a.pkg; }

    static HttpURLConnection open(String url) throws IOException {
        if (!url.startsWith("https://")) throw new IOException("https only");
        HttpURLConnection h = (HttpURLConnection) new URL(url).openConnection();
        h.setConnectTimeout(15000);
        h.setReadTimeout(30000);
        if (h.getResponseCode() != 200) {
            int code = h.getResponseCode();
            h.disconnect();
            throw new IOException("HTTP " + code);
        }
        Clock.heard(h.getDate());
        return h;
    }

    static byte[] get(String url) throws IOException {
        HttpURLConnection h = open(url);
        try (InputStream in = h.getInputStream()) {
            return read(in);
        } finally {
            h.disconnect();
        }
    }

    static byte[] read(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[16384];
        for (int n; (n = in.read(buf)) > 0; ) out.write(buf, 0, n);
        return out.toByteArray();
    }

    private Catalog() {}
}
