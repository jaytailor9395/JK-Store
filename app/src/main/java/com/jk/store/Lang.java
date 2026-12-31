package com.jk.store;

import android.content.Context;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import org.json.JSONObject;

/** Bhasha: code me Hinglish text hi chaabi hai, baaki bhashayein res/raw/lang.json me. */
final class Lang {
    static final String[] NAMES = {"Hinglish", "English", "हिन्दी", "ગુજરાતી"};
    private static int now = 0;
    private static Map<String, String> words = new HashMap<>();

    static synchronized void load(Context c) {
        Patch.load(c);
        int want = c.getSharedPreferences("jk", Context.MODE_PRIVATE).getInt("lang", 0);
        if (want == now) return;
        Map<String, String> m = new HashMap<>();
        if (want > 0) {
            try (InputStream in = c.getResources().openRawResource(R.raw.lang)) {
                JSONObject o = new JSONObject(new String(Catalog.read(in), "UTF-8"));
                for (Iterator<String> i = o.keys(); i.hasNext(); ) {
                    String k = i.next();
                    m.put(k, o.getJSONArray(k).getString(want - 1));
                }
            } catch (Exception e) {
                Diary.fail("lang", e);
            }
        }
        words = m;
        now = want;
    }

    /** Abhi ki bhasha, NAMES ke kram me. */
    static int now() { return now; }

    static String t(String s) {
        String r = Patch.word(s, now);
        if (r != null) return r;
        r = words.get(s);
        return r == null ? s : r;
    }

    static String f(String pattern, Object... args) { return String.format(java.util.Locale.US, t(pattern), args); }

    private Lang() {}
}
