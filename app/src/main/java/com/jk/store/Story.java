package com.jk.store;

import android.annotation.SuppressLint;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Home ke gol: naya version ya nayi app aane par khud banti hai, 24 ghante. JK apni bhi likh sakta hai (store/stories.json). */
final class Story {
    static final long LIFE = 24 * 3600000L;
    String id, title, text, image = "", video = "", pkg = "", url = "", icon = "";
    long from, to;

    private static volatile List<Story> written = new ArrayList<>();

    static void parse(JSONArray a, String base) {
        List<Story> l = new ArrayList<>();
        for (int i = 0; a != null && i < a.length(); i++) try {
            JSONObject o = a.getJSONObject(i);
            Story s = new Story();
            s.id = "s:" + o.getString("id");
            s.title = o.optString("title");
            s.text = o.optString("text");
            s.image = abs(o.optString("image"), base);
            s.video = abs(o.optString("video"), base);
            s.pkg = o.optString("app");
            String u = o.optString("url");
            s.url = u.startsWith("https://") ? u : "";
            s.from = Clock.moment(o.getString("from"));
            s.to = o.optString("to").isEmpty() ? s.from + LIFE : Clock.moment(o.getString("to"));
            l.add(s);
        } catch (JSONException | RuntimeException e) {
            Diary.fail("story", e);
        }
        written = l;
    }

    private static String abs(String u, String base) { return u.isEmpty() || u.startsWith("https://") ? u : base + u; }

    /** Abhi chalti hui; jo nahi dekhi wo pehle. */
    static List<Story> live(Context c) {
        long now = Ledger.now();
        List<Story> l = new ArrayList<>();
        for (Story s : written) if (now >= s.from && now < s.to) l.add(s);
        List<App> fresh = new ArrayList<>(Catalog.apps);
        Collections.sort(fresh, (x, y) -> y.updated.compareTo(x.updated));
        for (App a : fresh) {
            long t = when(a.updated);
            if (t == 0 || now < t || now - t >= LIFE) continue;
            Story s = new Story();
            s.id = a.pkg + ":" + a.versionCode;
            boolean first = a.history.size() < 2;
            s.title = first ? Lang.f("Nayi app: %s", a.name) : a.name + " " + a.versionName;
            s.text = a.whatsNew.isEmpty() ? a.summary : a.whatsNew;
            s.image = !a.news.isEmpty() ? a.news.get(0) : a.shots.isEmpty() ? "" : a.shots.get(0);
            s.video = Clip.video(a) ? a.video : "";
            s.pkg = a.pkg;
            s.icon = a.icon;
            s.from = t;
            s.to = t + LIFE;
            l.add(s);
        }
        Set<String> seen = seen(c);
        Collections.sort(l, (x, y) -> Boolean.compare(seen.contains(x.id), seen.contains(y.id)));
        return l;
    }

    /** "2026-12-25T18:50:26Z" */
    static long when(String iso) {
        try {
            java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US);
            f.setTimeZone(java.util.TimeZone.getTimeZone("UTC"));
            return f.parse(iso).getTime();
        } catch (java.text.ParseException e) {
            return 0;
        }
    }

    static Set<String> seen(Context c) { return UpdateJob.prefs(c).getStringSet("stories", Collections.<String>emptySet()); }

    static void saw(Context c, Story s) {
        Set<String> k = new HashSet<>();
        for (Story x : live(c)) if (seen(c).contains(x.id)) k.add(x.id); // purani ka naam rakhne ka fayda nahi
        k.add(s.id);
        UpdateJob.prefs(c).edit().putStringSet("stories", k).apply();
    }

    /** Home ki line. */
    static View row(MainActivity a, List<Story> l) {
        HorizontalScrollView hs = new HorizontalScrollView(a);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = a.row();
        r.setGravity(Gravity.TOP);
        r.setPadding(a.dp(16), 0, a.dp(8), 0);
        Set<String> seen = seen(a);
        for (int i = 0; i < l.size(); i++) {
            Story s = l.get(i);
            int n = i;
            LinearLayout c = a.column();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            Ring g = new Ring(a, !seen.contains(s.id));
            ImageView v = new ImageView(a);
            v.setScaleType(ImageView.ScaleType.CENTER_CROP);
            v.setBackgroundColor(a.col(R.color.surface));
            a.round(v, 28);
            String art = !s.icon.isEmpty() ? s.icon : s.image;
            if (art.isEmpty()) g.addView(new Bag.Logo(a), new FrameLayout.LayoutParams(a.dp(40), a.dp(40), Gravity.CENTER));
            else { g.addView(v, new FrameLayout.LayoutParams(a.dp(56), a.dp(56), Gravity.CENTER)); Images.into(v, art, a.dp(120), null); }
            c.addView(g, a.dp(68), a.dp(68));
            App app = Catalog.find(s.pkg);
            TextView t = a.oneLine(a.text(app != null ? app.name : s.title, 12, R.color.ink, false));
            t.setGravity(Gravity.CENTER);
            c.addView(t, a.lp(a.dp(72), BaseActivity.WRAP, 0, 0, 4, 0, 0));
            c.setContentDescription(Lang.f("Story: %s", s.title));
            c.setOnClickListener(x -> { a.buzz(x); a.go(new android.content.Intent(a, StoryActivity.class).putExtra("at", n), g, null, 34, 0xFF000000, 0); });
            r.addView(c, a.lp(BaseActivity.WRAP, BaseActivity.WRAP, 0, 0, 0, 6, 0));
        }
        hs.addView(r);
        return hs;
    }

    /** Nayi story par rangeen gol, dekhi hui par feeka. */
    @SuppressLint("ViewConstructor")
    private static final class Ring extends FrameLayout {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final int one, two;
        private final boolean fresh;
        Ring(BaseActivity a, boolean fresh) {
            super(a);
            this.fresh = fresh;
            one = a.col(fresh ? R.color.accent : R.color.line);
            two = fresh ? 0xFFF2A33A : one;
            setWillNotDraw(false);
            p.setStyle(Paint.Style.STROKE);
        }
        @Override protected void onDraw(Canvas c) {
            float w = getWidth(), s = w * .042f;
            p.setStrokeWidth(fresh ? s : s * .7f);
            p.setShader(new android.graphics.LinearGradient(0, w, w, 0, one, two, android.graphics.Shader.TileMode.CLAMP));
            c.drawCircle(w / 2, w / 2, w / 2 - s, p);
        }
    }
}
