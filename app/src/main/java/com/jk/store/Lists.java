package com.jk.store;

import android.app.AlertDialog;
import android.content.Context;
import android.text.InputFilter;
import android.view.Gravity;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** User ki apni list: "Meri fav", "Papa ke phone ke liye"… sirf isi phone me. */
final class Lists {
    static Map<String, List<String>> all(Context c) {
        Map<String, List<String>> m = new LinkedHashMap<>();
        try {
            JSONArray a = new JSONArray(UpdateJob.prefs(c).getString("lists", "[]"));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                List<String> l = new ArrayList<>();
                JSONArray p = o.getJSONArray("apps");
                for (int k = 0; k < p.length(); k++) l.add(p.getString(k));
                m.put(o.getString("name"), l);
            }
        } catch (JSONException e) {
            Diary.fail("lists", e);
        }
        return m;
    }

    static void put(Context c, Map<String, List<String>> m) {
        try {
            JSONArray a = new JSONArray();
            for (Map.Entry<String, List<String>> e : m.entrySet()) a.put(new JSONObject().put("name", e.getKey()).put("apps", new JSONArray(e.getValue())));
            UpdateJob.prefs(c).edit().putString("lists", a.toString()).apply();
        } catch (JSONException e) {
            Diary.fail("lists", e);
        }
    }

    /** App ko list me daalo ya nikalo. */
    static void pick(BaseActivity a, App app) {
        if (a.cover != null) return;
        Map<String, List<String>> m = all(a);
        if (m.isEmpty()) { name(a, app, null); return; }
        Cover.sheet(a, c -> {
            c.panel.addView(a.text("Kis list me?", 21, R.color.ink, true), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 4, 24, 10));
            for (String n : m.keySet()) {
                LinearLayout r = a.row();
                r.setPadding(a.dp(24), a.dp(10), a.dp(24), a.dp(10));
                r.setBackground(a.box(R.color.bg, 0));
                Lively.TickBox t = new Lively.TickBox(a, m.get(n).contains(app.pkg));
                r.addView(t, a.dp(32), a.dp(32));
                r.addView(a.oneLine(a.text(n, 16, R.color.ink, true)), a.lp(0, BaseActivity.WRAP, 1, 14, 0, 8, 0));
                TextView k = a.text(String.valueOf(m.get(n).size()), 14, R.color.muted, true);
                r.addView(k);
                r.setOnClickListener(v -> {
                    a.buzz(v);
                    List<String> l = m.get(n);
                    boolean on = !l.remove(app.pkg);
                    if (on) l.add(app.pkg);
                    put(a, m);
                    t.set(on);
                    k.setText(String.valueOf(l.size()));
                });
                c.panel.addView(r);
            }
            TextView make = a.button("Nayi list", false);
            make.setOnClickListener(v -> { c.close(); name(a, app, null); });
            c.panel.addView(make, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 12, 24, 0));
        });
    }

    /** Nayi list ka naam; app ho to wo pehli. */
    static void name(BaseActivity a, App app, Runnable done) {
        FrameLayout f = new FrameLayout(a);
        f.setPadding(a.dp(24), a.dp(8), a.dp(24), 0);
        EditText e = new EditText(a);
        e.setHint(Lang.t("Jaise: Meri fav"));
        e.setSingleLine(true);
        e.setTextColor(a.col(R.color.ink));
        e.setHintTextColor(a.col(R.color.muted));
        e.setFilters(new InputFilter[] {new InputFilter.LengthFilter(30)});
        f.addView(e);
        AlertDialog d = new AlertDialog.Builder(a).setTitle(Lang.t("Nayi list")).setView(f)
                .setNegativeButton(Lang.t("Cancel"), null).setPositiveButton(Lang.t("Banao"), null).show();
        d.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v -> {
            String n = e.getText().toString().trim();
            Map<String, List<String>> m = all(a);
            if (n.isEmpty() || m.containsKey(n)) { e.setError(Lang.t(n.isEmpty() ? "Naam likho" : "Is naam ki list pehle se hai")); return; }
            List<String> l = new ArrayList<>();
            if (app != null) l.add(app.pkg);
            m.put(n, l);
            put(a, m);
            d.dismiss();
            if (app != null) Installer.toast(a.getApplicationContext(), Lang.f("%s list me aa gayi", app.name));
            if (done != null) done.run();
        });
    }

    /** My apps > Meri list. */
    static void show(MineActivity a) {
        Map<String, List<String>> m = all(a);
        if (m.isEmpty()) {
            TextView t = a.text("Apps ko apne hisaab se jodo. Kisi app ko dabaye rakho aur List me daalo chuno.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            a.sheet().addView(t, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 32, 72, 32, 24));
        }
        for (String n : m.keySet()) {
            LinearLayout r = a.row();
            r.addView(a.oneLine(a.text(n, 18, R.color.ink, true)), new LinearLayout.LayoutParams(0, BaseActivity.WRAP, 1));
            TextView x = a.text("List hatao", 14, R.color.accent, true);
            x.setGravity(Gravity.CENTER);
            x.setMinHeight(a.dp(48));
            x.setPadding(a.dp(12), 0, a.dp(12), 0);
            x.setOnClickListener(v -> new AlertDialog.Builder(a).setTitle(n).setMessage(Lang.t("List hat jayegi, apps nahi hatengi."))
                    .setNegativeButton(Lang.t("Cancel"), null).setPositiveButton(Lang.t("Hatao"), (d, w) -> { m.remove(n); put(a, m); a.render(); }).show());
            r.addView(x);
            a.sheet().addView(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 20, 10, 8, 0));
            List<App> apps = new ArrayList<>();
            for (String p : m.get(n)) { App y = Catalog.find(p); if (y != null) apps.add(y); }
            if (apps.isEmpty()) a.sheet().addView(a.text("Abhi khali hai", 14, R.color.muted, false), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 20, 0, 20, 8));
            a.grid(apps, y -> y.summary.isEmpty() ? y.category : y.summary);
        }
        TextView make = a.button("Nayi list banao", true);
        make.setOnClickListener(v -> { a.buzz(v); name(a, null, a::render); });
        a.sheet().addView(make, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 20, 14, 20, 0));
    }

    private Lists() {}
}
