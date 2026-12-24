package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import java.io.IOException;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Rating aur review, Firebase Firestore me. project/apiKey store/reviews.json se aate hain (ye key public hoti hai,
 * suraksha store/firestore.rules se hai). Login nahi: har phone ko ek anjaan ID milti hai, isliye ek phone = ek review.
 */
final class Reviews {
    static final int MAX_TEXT = 500, MAX_NAME = 30;

    static final class Review {
        String uid, name, text, date;
        int stars;
    }

    static final class Page {
        double avg;
        long count;
        Review mine;
        final List<Review> latest = new ArrayList<>();
    }

    interface Loaded { void done(Page p); }  // null = nahi aaya
    interface Saved { void done(boolean ok); }

    static volatile String project = "", key = "";
    private static final ExecutorService BG = Executors.newSingleThreadExecutor();

    static boolean on() { return !project.isEmpty() && !key.isEmpty(); }

    static void load(Context context, String pkg, Loaded cb) {
        String me = prefs(context).getString("uid", "");
        BG.execute(() -> {
            Page p = null;
            try {
                p = fetch(pkg, me);
            } catch (Exception e) {
                android.util.Log.w("JKStore", "reviews", e);
            }
            Page r = p;
            Catalog.UI.post(() -> cb.done(r));
        });
    }

    static void save(Context context, String pkg, int stars, String name, String text, Saved cb) {
        change(context, cb, uid -> new JSONObject()
                .put("update", new JSONObject().put("name", doc(pkg, uid)).put("fields", new JSONObject()
                        .put("stars", new JSONObject().put("integerValue", String.valueOf(stars)))
                        .put("name", new JSONObject().put("stringValue", name))
                        .put("text", new JSONObject().put("stringValue", text))))
                .put("updateTransforms", new JSONArray().put(new JSONObject()
                        .put("fieldPath", "time").put("setToServerValue", "REQUEST_TIME"))));
    }

    static void delete(Context context, String pkg, Saved cb) {
        change(context, cb, uid -> new JSONObject().put("delete", doc(pkg, uid)));
    }

    // ------------------------------------------------------------------ andar ka kaam

    private interface Write { JSONObject make(String uid) throws JSONException; }

    private static void change(Context context, Saved cb, Write w) {
        Context c = context.getApplicationContext();
        BG.execute(() -> {
            boolean ok = false;
            try {
                String[] who = signIn(c);
                post(base() + ":commit", new JSONObject().put("writes", new JSONArray().put(w.make(who[0]))).toString(), who[1]);
                ok = true;
            } catch (Exception e) {
                android.util.Log.w("JKStore", "review save", e);
            }
            boolean r = ok;
            Catalog.UI.post(() -> cb.done(r));
        });
    }

    private static Page fetch(String pkg, String me) throws Exception {
        JSONArray from = new JSONArray().put(new JSONObject().put("collectionId", "reviews"));
        Page p = new Page();

        JSONObject stars = new JSONObject().put("field", new JSONObject().put("fieldPath", "stars"));
        JSONObject sum = new JSONArray(post(base() + "/apps/" + pkg + ":runAggregationQuery", new JSONObject()
                .put("structuredAggregationQuery", new JSONObject()
                        .put("structuredQuery", new JSONObject().put("from", from))
                        .put("aggregations", new JSONArray()
                                .put(new JSONObject().put("alias", "n").put("count", new JSONObject()))
                                .put(new JSONObject().put("alias", "avg").put("avg", stars)))).toString(), null))
                .getJSONObject(0).getJSONObject("result").getJSONObject("aggregateFields");
        p.count = sum.getJSONObject("n").getLong("integerValue");
        p.avg = number(sum.getJSONObject("avg"));
        if (p.count == 0) return p;

        JSONArray rows = new JSONArray(post(base() + "/apps/" + pkg + ":runQuery", new JSONObject()
                .put("structuredQuery", new JSONObject().put("from", from).put("limit", 20)
                        .put("orderBy", new JSONArray().put(new JSONObject()
                                .put("field", new JSONObject().put("fieldPath", "time")).put("direction", "DESCENDING"))))
                .toString(), null));
        for (int i = 0; i < rows.length(); i++) {
            JSONObject d = rows.getJSONObject(i).optJSONObject("document");
            if (d == null) continue;
            Review r = read(d);
            if (r.uid.equals(me)) p.mine = r; else p.latest.add(r);
        }
        if (p.mine == null && !me.isEmpty()) {
            try {
                p.mine = read(new JSONObject(new String(Catalog.get("https://firestore.googleapis.com/v1/" + doc(pkg, me)), "UTF-8")));
            } catch (IOException ignored) {
                // Is phone ne abhi review nahi diya.
            }
        }
        return p;
    }

    private static double number(JSONObject v) {
        return v.has("doubleValue") ? v.optDouble("doubleValue") : v.optDouble("integerValue", 0);
    }

    private static Review read(JSONObject d) throws JSONException {
        JSONObject f = d.getJSONObject("fields");
        Review r = new Review();
        String path = d.getString("name");
        r.uid = path.substring(path.lastIndexOf('/') + 1);
        r.stars = Math.max(1, Math.min(5, f.getJSONObject("stars").getInt("integerValue")));
        r.name = f.getJSONObject("name").getString("stringValue");
        r.text = f.getJSONObject("text").getString("stringValue");
        String t = f.getJSONObject("time").getString("timestampValue");
        r.date = t.substring(0, Math.min(10, t.length()));
        return r;
    }

    /** {uid, token}; pehli baar nayi anjaan ID, baad me wahi. */
    private static String[] signIn(Context c) throws Exception {
        SharedPreferences p = prefs(c);
        String refresh = p.getString("refresh", "");
        if (!refresh.isEmpty()) {
            JSONObject o = new JSONObject(post("https://securetoken.googleapis.com/v1/token?key=" + key, new JSONObject()
                    .put("grant_type", "refresh_token").put("refresh_token", refresh).toString(), null));
            return new String[] {o.getString("user_id"), o.getString("id_token")};
        }
        JSONObject o = new JSONObject(post("https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" + key,
                new JSONObject().put("returnSecureToken", true).toString(), null));
        p.edit().putString("refresh", o.getString("refreshToken")).putString("uid", o.getString("localId")).apply();
        return new String[] {o.getString("localId"), o.getString("idToken")};
    }

    private static SharedPreferences prefs(Context c) { return c.getSharedPreferences("reviews", Context.MODE_PRIVATE); }
    private static String root() { return "projects/" + project + "/databases/(default)/documents"; }
    private static String base() { return "https://firestore.googleapis.com/v1/" + root(); }
    private static String doc(String pkg, String uid) { return root() + "/apps/" + pkg + "/reviews/" + uid; }

    private static String post(String url, String body, String token) throws IOException {
        HttpURLConnection h = (HttpURLConnection) new URL(url).openConnection();
        try {
            h.setConnectTimeout(15000);
            h.setReadTimeout(20000);
            h.setDoOutput(true);
            h.setRequestProperty("Content-Type", "application/json; charset=utf-8");
            if (token != null) h.setRequestProperty("Authorization", "Bearer " + token);
            try (OutputStream out = h.getOutputStream()) { out.write(body.getBytes("UTF-8")); }
            if (h.getResponseCode() != 200) throw new IOException("HTTP " + h.getResponseCode());
            return new String(Catalog.read(h.getInputStream()), "UTF-8");
        } finally {
            h.disconnect();
        }
    }

    private Reviews() {}
}
