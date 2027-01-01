package com.jk.store;

import android.annotation.SuppressLint;
import android.content.ClipData;
import android.content.Context;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.net.Uri;
import android.os.Debug;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.Switch;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Settings > Security aur App Health: score, live naap, 11 scan, mudde aur unke hal, history, PDF. */
public final class GuardActivity extends PageActivity {
    private static final ExecutorService BG = Executors.newSingleThreadExecutor();
    private static volatile String running = ""; // chalte scan ka naam
    private static volatile int done, total;
    private static volatile String now = "";
    private Runnable tick;
    private boolean allEvents;

    static String about(BaseActivity a) {
        List<Guard.Past> l = Guard.history(a);
        if (l.isEmpty()) return "Abhi koi scan nahi hua";
        return Lang.f("Suraksha %s, sehat %s", num(l.get(0).sec), num(l.get(0).health));
    }

    private static String num(int s) { return s < 0 ? "–" : String.valueOf(s); }

    private String view() { String s = getIntent().getStringExtra("view"); return s == null ? "" : s; }
    @Override String title() { return view().equals("rows") ? getIntent().getStringExtra("name") : view().equals("rules") ? "Score ke niyam" : "Security aur App Health"; }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        name.setMaxLines(2);
        if (view().equals("rows")) { rows(); return; }
        if (view().equals("rules")) { for (String[] r : Guard.RULES) { LinearLayout c = card(); c.addView(text(r[0], 17, R.color.ink, true)); c.addView(text(r[1], 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 4, 0, 0)); } return; }
        Map<String, Guard.Row> m = Guard.latest(this);
        List<Guard.Past> past = Guard.history(this);
        hero(R.drawable.ic_pulse, title(), about(this), 2);
        rowTone = 2;
        scores(m, past);
        progress();
        if (running.isEmpty()) {
            TextView go = button("Full System Diagnostic", true);
            go.setOnClickListener(v -> { buzz(v); scan(Guard.FULL); });
            body.addView(go, lp(MATCH, dp(54), 0, 16, 4, 16, 8));
        }
        live();
        if (!m.isEmpty()) {
            counts(m);
            healths(m);
            issues(m, false);
            issues(m, true);
        }
        scans();
        events();
        if (past.size() > 0) history(past);
        extras(!m.isEmpty());
    }

    // ---------------------------------------------------------------- upar ke do score

    private void scores(Map<String, Guard.Row> m, List<Guard.Past> past) {
        LinearLayout r = row();
        r.setBaselineAligned(false);
        int[] s = {Guard.security(m.values()), Guard.health(m.values())};
        String[] n = {"Security Score", "App Health Score"};
        for (int i = 0; i < 2; i++) {
            LinearLayout c = column();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            c.setBackground(box(R.color.surface, 26));
            c.setPadding(dp(10), dp(18), dp(10), dp(16));
            c.addView(new Dial(this, s[i]), dp(108), dp(108));
            TextView t = text(n[i], 14, R.color.ink, true), g = text(s[i] < 0 ? Guard.SKIP : i == 1 ? Guard.grade(s[i]) : "/ 100", 13, R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            g.setGravity(Gravity.CENTER);
            if (s[i] >= 0 && i == 1) g.setTextColor(tone(s[i]));
            c.addView(t, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
            c.addView(g, MATCH, WRAP);
            r.addView(c, lp(0, MATCH, 1, i == 0 ? 0 : 5, 0, i == 0 ? 5 : 0, 0));
        }
        body.addView(r, lp(MATCH, WRAP, 0, 16, 6, 16, 8));
        TextView t = text(past.isEmpty() ? Lang.t("Abhi koi scan nahi hua") : Lang.f("Aakhri scan: %s, %s", past.get(0).name, GuardReport.when(past.get(0).time)), 13, R.color.muted, false);
        t.setGravity(Gravity.CENTER);
        body.addView(t, lp(MATCH, WRAP, 0, 16, 0, 16, 10));
    }

    private int tone(int s) { return getColor(s >= 75 ? R.color.accent_2 : s >= 60 ? R.color.accent_4 : R.color.accent); }
    private int tone(String st) { return st.equals(Guard.PASS) || st.equals("FIXED") ? getColor(R.color.accent_2) : st.equals(Guard.FAIL) || st.equals("FIX FAILED") ? getColor(R.color.accent) : st.equals(Guard.WARN) ? getColor(R.color.accent_4) : col(R.color.muted); }

    // ---------------------------------------------------------------- scan

    private void progress() {
        if (running.isEmpty()) return;
        LinearLayout c = card();
        c.addView(text(running, 17, R.color.ink, true));
        TextView t = text("", 13, R.color.muted, false);
        c.addView(t, lp(MATCH, WRAP, 0, 0, 2, 0, 10));
        Lively.Share b = new Lively.Share(this, new long[] {done, Math.max(1, total - done)}, new int[] {col(R.color.accent), col(R.color.line)});
        c.addView(b, MATCH, dp(10));
        bar = () -> { t.setText(done + " / " + total + "  ·  " + now); b.set(new long[] {done, Math.max(0, total - done)}); };
        bar.run();
    }

    private Runnable bar;

    private void scan(int which) {
        if (!running.isEmpty()) return;
        Context c = getApplicationContext();
        running = Guard.SCANS[which];
        List<Guard.Check> l = Guard.of(which);
        done = 0;
        total = l.size() + (Guard.source(which) ? 1 : 0);
        java.lang.ref.WeakReference<GuardActivity> me = new java.lang.ref.WeakReference<>(this);
        BG.execute(() -> {
            List<Guard.Row> out = new ArrayList<>();
            try {
                for (Guard.Check k : l) {
                    now = k.name;
                    ping(me, false);
                    Guard.Row r = Guard.run(c, k);
                    if (r.issue() && k.fix != null && UpdateJob.prefs(c).getBoolean("guard_fix", true)) r = Guard.repair(c, k); // safe: cache, tooti list
                    out.add(r);
                    done++;
                }
                if (Guard.source(which)) { now = "Source Code Audit"; ping(me, false); out.addAll(Guard.audit(c)); done++; }
                Guard.remember(c, running, out);
            } finally {
                String n = running;
                running = "";
                Catalog.UI.post(() -> {
                    GuardActivity a = me.get();
                    if (a == null || a.isDestroyed()) return;
                    a.buzz(a.body);
                    a.render();
                    if (a.hasWindowFocus() && a.view().isEmpty()) a.open(n, ids(out), null);
                });
            }
        });
        render();
        scroll.smoothScrollTo(0, 0);
    }

    private static String[] ids(List<Guard.Row> l) {
        String[] s = new String[l.size()];
        for (int i = 0; i < s.length; i++) s[i] = l.get(i).id;
        return s;
    }

    private static void ping(java.lang.ref.WeakReference<GuardActivity> me, boolean all) {
        Catalog.UI.post(() -> { GuardActivity a = me.get(); if (a != null && !a.isDestroyed()) { if (a.bar == null || all) a.render(); else a.bar.run(); } });
    }

    private void open(String name, String[] ids, View from) {
        go(new Intent(this, GuardActivity.class).putExtra("view", "rows").putExtra("name", name).putExtra("ids", ids), from, null, 18, col(R.color.surface), 0);
    }

    private void scans() {
        heading("Scan Center");
        String[] sub = {"Zaroori jaanch, kuch second", "App, phone aur code ki poori suraksha", "Input, raaste, link, chhed-chhad", "HTTPS, TLS, nakli certificate", "Permission, files, log, backup", "Root, debugging, patch, lock", "GitHub par hui jaanch, saboot ke saath", "6 hisson ki sehat", "CPU, RAM, samay, smoothness", "Crash, ANR, atakna, galtiyan", "Sab kuch ek saath"};
        for (int i = 0; i < Guard.SCANS.length; i++) {
            int n = i;
            LinearLayout r = row(), m = column();
            r.setBackground(box(R.color.surface, 18));
            r.setPadding(dp(16), dp(11), dp(12), dp(11));
            TextView k = text(String.valueOf(i + 1), 15, R.color.accent, true);
            k.setGravity(Gravity.CENTER);
            k.setBackground(circle(col(R.color.accent_soft)));
            r.addView(k, dp(36), dp(36));
            m.addView(text(Guard.SCANS[i], 16, R.color.ink, true));
            m.addView(text(sub[i], 13, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 12, 0, 8, 0));
            r.addView(text("▶", 15, R.color.accent, true));
            r.setAlpha(running.isEmpty() ? 1 : .5f);
            r.setOnClickListener(v -> { buzz(v); scan(n); });
            body.addView(r, lp(MATCH, WRAP, 0, 16, 0, 16, 8));
        }
    }

    // ---------------------------------------------------------------- live

    private static long cpuAt, cpu;

    private void live() {
        LinearLayout c = card(), a = row(), b = row();
        c.addView(text("Abhi ka haal", 17, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 0, 0, 8));
        TextView[] v = new TextView[6];
        String[] n = {"RAM", "CPU", "Khali jagah", "Internet", "Dheere frame", "Crash (7 din)"};
        for (int i = 0; i < 6; i++) {
            LinearLayout k = column();
            v[i] = oneLine(text("–", 18, R.color.ink, true));
            k.addView(v[i]);
            k.addView(oneLine(text(n[i], 12, R.color.muted, false)));
            (i < 3 ? a : b).addView(k, new LinearLayout.LayoutParams(0, WRAP, 1));
        }
        c.addView(a);
        c.addView(b, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
        cpu = 0;
        tick = () -> {
            long t = SystemClock.elapsedRealtime(), x = android.os.Process.getElapsedCpuTime();
            v[1].setText(cpu == 0 ? "…" : (x - cpu) * 100 / Math.max(1, t - cpuAt) + "%");
            cpu = x;
            cpuAt = t;
            v[2].setText(Shelf.size(getFilesDir().getUsableSpace()));
            long[] f = Vitals.frames(this);
            v[4].setText(f[0] < 120 ? "–" : f[1] * 100 / f[0] + "%");
            v[5].setText(String.valueOf(Vitals.count(this, Vitals.CRASH, 7)));
            long[] net = Vitals.ring(this, "net");
            long l = net.length == 0 ? -9 : net[net.length - 1];
            v[3].setText(l == -9 ? "–" : l < 0 ? Lang.t("Fail") : l + " ms");
            new Thread(() -> { Debug.MemoryInfo m = new Debug.MemoryInfo(); Debug.getMemoryInfo(m); String s = m.getTotalPss() / 1024 + " MB"; Catalog.UI.post(() -> v[0].setText(s)); }).start();
        };
        beat();
    }

    private final Runnable beat = this::beat;

    /** Sirf jab page saamne ho. */
    private void beat() {
        body.removeCallbacks(beat);
        if (tick == null || isDestroyed() || !resumed) return;
        tick.run();
        body.postDelayed(beat, 3000);
    }

    private boolean resumed;
    @Override protected void onResume() { resumed = true; super.onResume(); }
    @Override protected void onPause() { super.onPause(); resumed = false; body.removeCallbacks(beat); }

    // ---------------------------------------------------------------- ginti aur hisse

    private void counts(Map<String, Guard.Row> m) {
        int[] sev = new int[4], t = new int[4];
        String[] names = {Guard.CRITICAL, Guard.HIGH, Guard.MEDIUM, Guard.LOW};
        List<Guard.Row> sec = new ArrayList<>();
        for (Guard.Row r : m.values()) if (r.area == Guard.SEC) { sec.add(r); if (r.issue()) for (int i = 0; i < 4; i++) if (r.severity.equals(names[i])) sev[i]++; }
        t = Guard.tally(sec);
        LinearLayout c = card();
        c.addView(text("App ki suraksha", 17, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 0, 0, 10));
        cells(c, sev, new String[] {"Critical", "High", "Medium", "Low"}, new int[] {R.color.accent, R.color.accent, R.color.accent_4, R.color.muted});
        cells(c, t, new String[] {"Pass", "Fail", "Warning", "Not tested"}, new int[] {R.color.accent_2, R.color.accent, R.color.accent_4, R.color.muted});
        c.setOnClickListener(v -> { List<Guard.Row> l = new ArrayList<>(sec); open("App ki suraksha", ids(l), v); });
    }

    private void cells(LinearLayout c, int[] n, String[] name, int[] tone) {
        LinearLayout r = row();
        for (int i = 0; i < n.length; i++) {
            LinearLayout k = column();
            TextView a = text(String.valueOf(n[i]), 22, R.color.ink, true), b = oneLine(text(name[i], 12, R.color.muted, false));
            if (n[i] > 0) a.setTextColor(tone[i] == R.color.muted ? col(tone[i]) : getColor(tone[i]));
            a.setGravity(Gravity.CENTER);
            b.setGravity(Gravity.CENTER);
            k.addView(a, MATCH, WRAP);
            k.addView(b, MATCH, WRAP);
            r.addView(k, new LinearLayout.LayoutParams(0, WRAP, 1));
        }
        c.addView(r, lp(MATCH, WRAP, 0, 0, 4, 0, 4));
    }

    private void healths(Map<String, Guard.Row> m) {
        LinearLayout c = card();
        c.addView(text("App ki sehat", 17, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 0, 0, 6));
        for (String g : Guard.HEALTHS) {
            int s = Guard.health(m.values(), g);
            LinearLayout r = row(), k = column();
            k.setPadding(0, dp(7), 0, dp(7));
            r.addView(text(g, 15, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
            TextView t = text(s < 0 ? Guard.SKIP : s + "  " + Guard.grade(s), 13, R.color.muted, true);
            if (s >= 0) t.setTextColor(tone(s));
            r.addView(t);
            k.addView(r);
            k.addView(new Lively.Share(this, new long[] {Math.max(0, s), 100 - Math.max(0, s)}, new int[] {s < 0 ? col(R.color.line) : tone(s), col(R.color.line)}), lp(MATCH, dp(6), 0, 0, 5, 0, 0));
            k.setOnClickListener(v -> { List<Guard.Row> l = new ArrayList<>(); for (Guard.Row x : m.values()) if (x.area == Guard.HEALTH && x.group.equals(g)) l.add(x); open(g, ids(l), v); });
            c.addView(k);
        }
    }

    // ---------------------------------------------------------------- mudde aur hal

    private static int weight(Guard.Row r) { return (r.severity.equals(Guard.CRITICAL) ? 0 : r.severity.equals(Guard.HIGH) ? 2 : r.severity.equals(Guard.MEDIUM) ? 4 : r.severity.equals(Guard.LOW) ? 6 : 8) + (r.status.equals(Guard.FAIL) ? 0 : 1); }

    private void issues(Map<String, Guard.Row> m, boolean device) {
        List<Guard.Row> l = new ArrayList<>();
        for (Guard.Row r : m.values()) if (r.issue() && r.area == Guard.DEVICE == device) l.add(r);
        if (device && l.isEmpty()) return;
        java.util.Collections.sort(l, (a, b) -> weight(a) - weight(b));
        heading(device ? "Phone ke mudde (app ki kamzori nahi)" : "Mudde");
        if (l.isEmpty()) body.addView(text("Abhi koi mudda nahi", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 16, 0, 16, 4));
        for (Guard.Row r : l.subList(0, Math.min(3, l.size()))) one(r);
        if (l.size() <= 3) return;
        TextView all = button(Lang.f("Saare %d dekho", l.size()), false);
        all.setOnClickListener(v -> open(device ? "Phone ke mudde (app ki kamzori nahi)" : "Mudde", ids(l), v));
        body.addView(all, lp(MATCH, WRAP, 0, 16, 2, 16, 0));
    }

    private void rows() {
        Map<String, Guard.Row> m = Guard.latest(this);
        List<Guard.Row> l = new ArrayList<>();
        String[] ids = getIntent().getStringArrayExtra("ids");
        for (String s : ids == null ? new String[0] : ids) if (m.containsKey(s)) l.add(m.get(s));
        int[] t = Guard.tally(l);
        LinearLayout c = card();
        cells(c, t, new String[] {"Pass", "Fail", "Warning", "Not tested"}, new int[] {R.color.accent_2, R.color.accent, R.color.accent_4, R.color.muted});
        String g = "";
        for (Guard.Row r : l) { if (!g.equals(r.group)) heading(g = r.group); one(r); }
    }

    private void one(Guard.Row r) {
        Guard.Check k = Guard.find(r.id);
        LinearLayout c = card(), top = row();
        c.setPadding(dp(16), dp(13), dp(16), dp(13));
        top.addView(text(r.name, 16, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
        TextView s = text(r.status, 12, R.color.muted, true);
        s.setTextColor(tone(r.status));
        s.setContentDescription(r.id + ":" + r.status);
        top.addView(s, lp(WRAP, WRAP, 0, 10, 0, 0, 0));
        c.addView(top);
        c.addView(text(r.proof, 13, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 3, 0, 0));
        if (r.issue()) {
            long since = Vitals.p(this).getLong("open_" + r.id, r.time);
            c.addView(text(r.severity + (r.fixState.isEmpty() ? "" : "  ·  " + r.fixState) + "  ·  " + Lang.f("%s se", GuardReport.when(since)), 12, R.color.muted, true), lp(MATCH, WRAP, 0, 0, 6, 0, 0));
            if (!r.advice.isEmpty()) c.addView(text(r.advice, 14, R.color.ink, false), lp(MATCH, WRAP, 0, 0, 6, 0, 0));
        } else if (r.fixState.equals("FIXED")) c.addView(text("FIXED", 12, R.color.muted, true), lp(MATCH, WRAP, 0, 0, 6, 0, 0));
        if (k == null || Kids.on(this)) return;
        if (r.issue() && !k.fixName.isEmpty()) {
            TextView b = button(k.fixName, false);
            b.setOnClickListener(v -> { buzz(v); fix(k); });
            c.addView(b, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        }
        if (Guard.canUndo(this, k.id)) {
            TextView b = button("Badlav wapas lo", false);
            b.setOnClickListener(v -> work(() -> Guard.undo(getApplicationContext(), k)));
            c.addView(b, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        }
        c.setOnLongClickListener(v -> { work(() -> { Guard.Row x = Guard.run(getApplicationContext(), k); Guard.merge(getApplicationContext(), java.util.Collections.singletonList(x)); return x; }); return true; });
    }

    private void fix(Guard.Check k) {
        if (k.open != null) {
            try { startActivity(k.open); } catch (android.content.ActivityNotFoundException | SecurityException e) { Installer.toast(getApplicationContext(), Lang.t("Phone ki Settings me khud dhoondhna padega.")); }
            return;
        }
        if (k.fix != null) { work(() -> Guard.repair(getApplicationContext(), k)); return; }
        new android.app.AlertDialog.Builder(this).setTitle(Lang.t(k.fixName)).setMessage(Lang.t("Ye setting badlegi. Baad me wapas bhi le sakte ho."))
                .setNegativeButton(Lang.t("Cancel"), null).setPositiveButton(Lang.t("Theek hai"), (d, w) -> work(() -> Guard.repair(getApplicationContext(), k))).show();
    }

    private void work(java.util.concurrent.Callable<Guard.Row> job) {
        if (!running.isEmpty()) return;
        BG.execute(() -> {
            try {
                Guard.Row r = job.call();
                Installer.toast(getApplicationContext(), r.name + ": " + (r.fixState.isEmpty() ? r.status : r.fixState));
            } catch (Exception e) { Diary.fail("guard fix", e); }
            Catalog.UI.post(() -> { if (!isDestroyed()) render(); });
        });
    }

    // ---------------------------------------------------------------- ghatnayein, history, report

    private void events() {
        List<Vitals.Event> l = Vitals.events(this);
        if (l.isEmpty()) return;
        heading("Taaza ghatnayein");
        LinearLayout c = card();
        int n = 0;
        for (Vitals.Event e : l) {
            if (n++ >= (allEvents ? 40 : 5)) break;
            LinearLayout r = row(), m = column();
            r.setGravity(Gravity.TOP);
            View dot = new View(this);
            dot.setBackground(circle(e.kind.equals(Vitals.FIX) ? getColor(R.color.accent_2) : e.kind.equals(Vitals.CRASH) || e.kind.equals(Vitals.SECURITY) ? getColor(R.color.accent) : getColor(R.color.accent_4)));
            r.addView(dot, lp(dp(9), dp(9), 0, 0, 6, 12, 0));
            m.addView(text(e.text, 14, R.color.ink, false));
            m.addView(text(GuardReport.when(e.time), 12, R.color.muted, false));
            r.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
            c.addView(r, lp(MATCH, WRAP, 0, 0, 5, 0, 5));
        }
        if (l.size() > 5 && !allEvents) c.setOnClickListener(v -> { allEvents = true; render(); });
    }

    private void history(List<Guard.Past> past) {
        heading("History");
        LinearLayout c = card();
        c.addView(new Graph(this, past), MATCH, dp(150));
        LinearLayout key = row();
        String[] n = {"Security", "App Health"};
        int[] t = {R.color.accent_1, R.color.accent_2};
        for (int i = 0; i < 2; i++) {
            View d = new View(this);
            d.setBackground(circle(getColor(t[i])));
            key.addView(d, lp(dp(9), dp(9), 0, i == 0 ? 0 : 16, 0, 6, 0));
            key.addView(text(n[i], 12, R.color.muted, true));
        }
        c.addView(key, lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        List<String> d = GuardReport.diff(past);
        c.addView(text("Pehle aur ab", 15, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 14, 0, 2));
        c.addView(text(d.isEmpty() ? Lang.t("Isi scan ko dobara chalao to yahan farak dikhega") : android.text.TextUtils.join("\n", d), 13, R.color.muted, false));
        int k = 0;
        for (Guard.Past p : past) {
            if (k++ >= 8) break;
            LinearLayout r = row(), m = column();
            m.addView(text(p.name, 14, R.color.ink, true));
            m.addView(text(GuardReport.when(p.time) + "  ·  " + p.n[0] + " pass, " + p.n[1] + " fail, " + p.n[2] + " warn, " + p.n[3] + " not tested", 12, R.color.muted, false));
            r.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
            r.addView(text(num(p.sec) + " / " + num(p.health), 14, R.color.ink, true));
            c.addView(r, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
        }
    }

    private void extras(boolean any) {
        heading("Report aur nazar");
        if (any) {
            LinearLayout r = row();
            TextView a = button("PDF share karo", true), b = button("Phone me save", false);
            a.setOnClickListener(v -> pdf(() -> {
                Uri u = ApkProvider.pdf(this);
                Intent i = new Intent(Intent.ACTION_SEND).setType("application/pdf").putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                i.setClipData(ClipData.newRawUri("Report", u));
                startActivity(Intent.createChooser(i, Lang.t("Share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
            }));
            b.setOnClickListener(v -> pdf(() -> {
                try { startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("application/pdf").putExtra(Intent.EXTRA_TITLE, GuardReport.FILE), 83); }
                catch (android.content.ActivityNotFoundException e) { Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili.")); }
            }));
            r.addView(a, lp(0, WRAP, 1, 0, 0, 5, 0));
            r.addView(b, lp(0, WRAP, 1, 5, 0, 0, 0));
            body.addView(r, lp(MATCH, WRAP, 0, 16, 0, 16, 10));
        }
        toggle("Rozana nazar", "Din me ek baar halki jaanch, gadbad par notification", "guard");
        toggle("Safe cheezein khud theek karo", "Faltu cache aur tooti list. Tumhara data kabhi nahi hatega", "guard_fix");
        setting("Score ke niyam", "Number kaise banta hai", text("›", 24, R.color.muted, false), v -> go(new Intent(this, GuardActivity.class).putExtra("view", "rules"), v, null, 18, col(R.color.surface), 0));
        gap();
    }

    private void gap() { ((LinearLayout.LayoutParams) body.getChildAt(body.getChildCount() - 1).getLayoutParams()).setMargins(dp(16), 0, dp(16), dp(4)); }

    private void toggle(String t, String sub, String key) {
        Switch s = new Switch(this);
        s.setChecked(prefs().getBoolean(key, true));
        tint(s);
        s.setOnCheckedChangeListener((v, on) -> prefs().edit().putBoolean(key, on).apply());
        setting(t, sub, s, null);
        gap();
    }

    private void pdf(Runnable then) {
        BG.execute(() -> {
            try {
                GuardReport.make(getApplicationContext());
                Catalog.UI.post(() -> { if (!isDestroyed()) then.run(); });
            } catch (java.io.IOException e) {
                Diary.fail("report", e);
                Installer.toast(getApplicationContext(), Lang.t("Report nahi bani. Pehle ek scan chalao."));
            }
        });
    }

    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        if (request != 83 || result != RESULT_OK || data == null || data.getData() == null) return;
        try (java.io.InputStream in = new java.io.FileInputStream(GuardReport.file(this)); java.io.OutputStream o = getContentResolver().openOutputStream(data.getData())) {
            o.write(Catalog.read(in));
            Installer.toast(getApplicationContext(), Lang.t("Report phone me save ho gayi"));
        } catch (java.io.IOException e) { Diary.fail("report save", e); }
    }

    private LinearLayout card() {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 26));
        c.setPadding(dp(18), dp(16), dp(18), dp(16));
        body.addView(c, lp(MATCH, WRAP, 0, 16, 0, 16, 10));
        return c;
    }

    // ---------------------------------------------------------------- chitra

    /** Score ka gola; naapa na ho to khaali. */
    @SuppressLint("ViewConstructor")
    static final class Dial extends View {
        private final int score, line, ink, tone;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final float d;
        private long born;

        Dial(GuardActivity a, int score) {
            super(a);
            this.score = score;
            d = getResources().getDisplayMetrics().density;
            line = a.col(R.color.line);
            ink = a.col(R.color.ink);
            tone = a.tone(score);
            setContentDescription("score:" + (score < 0 ? "NOT TESTED" : score));
        }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = Compat.animationsOn() ? Math.min(1, (now - born) / 900f) : 1, e = 1 - (1 - t) * (1 - t) * (1 - t), w = getWidth(), m = 7 * d;
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(10 * d);
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setColor(line);
            c.drawArc(m, m, w - m, w - m, 135, 270, false, p);
            p.setColor(tone);
            if (score > 0) c.drawArc(m, m, w - m, w - m, 135, 270 * e * score / 100f, false, p);
            p.setStyle(Paint.Style.FILL);
            p.setColor(ink);
            p.setTypeface(BaseActivity.BOLD);
            p.setTextAlign(Paint.Align.CENTER);
            p.setTextSize(34 * d);
            c.drawText(score < 0 ? "–" : String.valueOf(Math.round(score * e)), w / 2, w / 2 + 12 * d, p);
            if (t < 1) postInvalidateOnAnimation();
        }
    }

    /** Purane scan ke do score, baayein purana. */
    @SuppressLint("ViewConstructor")
    static final class Graph extends View {
        private final List<Guard.Past> l;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final int[] tone;
        private final int line, muted;
        private final float d;

        Graph(GuardActivity a, List<Guard.Past> past) {
            super(a);
            l = new ArrayList<>(past.subList(0, Math.min(12, past.size())));
            java.util.Collections.reverse(l);
            tone = new int[] {a.getColor(R.color.accent_1), a.getColor(R.color.accent_2)};
            line = a.col(R.color.line);
            muted = a.col(R.color.muted);
            d = getResources().getDisplayMetrics().density;
        }

        @Override protected void onDraw(Canvas c) {
            float left = 28 * d, w = getWidth() - left - 8 * d, top = 8 * d, h = getHeight() - 16 * d;
            p.setTextSize(10 * d);
            for (int v = 0; v <= 100; v += 50) {
                float y = top + h * (1 - v / 100f);
                p.setColor(line);
                p.setStrokeWidth(d);
                c.drawLine(left, y, left + w, y, p);
                p.setColor(muted);
                c.drawText(String.valueOf(v), 0, y + 3.5f * d, p);
            }
            for (int k = 0; k < 2; k++) {
                Path q = new Path();
                boolean on = false;
                p.setColor(tone[k]);
                for (int i = 0; i < l.size(); i++) {
                    int s = k == 0 ? l.get(i).sec : l.get(i).health;
                    if (s < 0) { on = false; continue; } // naapa nahi: lakeer tooti rahe
                    float x = left + (l.size() == 1 ? w / 2 : w * i / (l.size() - 1)), y = top + h * (1 - s / 100f);
                    if (on) q.lineTo(x, y); else q.moveTo(x, y);
                    on = true;
                    p.setStyle(Paint.Style.FILL);
                    c.drawCircle(x, y, 4 * d, p);
                }
                p.setStyle(Paint.Style.STROKE);
                p.setStrokeWidth(2.4f * d);
                c.drawPath(q, p);
                p.setStyle(Paint.Style.FILL);
            }
        }
    }
}
