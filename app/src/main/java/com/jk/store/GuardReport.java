package com.jk.store;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.pdf.PdfDocument;
import android.os.Build;
import android.text.Layout;
import android.text.StaticLayout;
import android.text.TextPaint;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/** Aakhri scan ka PDF: A4, har jaanch apne saboot ke saath. */
final class GuardReport {
    static final String FILE = "JK-Store-Security-Health-Report.pdf";
    private static final int W = 595, H = 842, M = 40;

    static File file(Context c) { return new File(c.getCacheDir(), FILE); }
    static String when(long t) { return t == 0 ? "-" : new java.text.SimpleDateFormat("dd MMM yyyy, HH:mm", Locale.US).format(new java.util.Date(t)); }

    private final PdfDocument doc = new PdfDocument();
    private final TextPaint ink = new TextPaint(Paint.ANTI_ALIAS_FLAG);
    private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG);
    private PdfDocument.Page page;
    private Canvas k;
    private int y, n;

    private void next() {
        if (page != null) doc.finishPage(page);
        page = doc.startPage(new PdfDocument.PageInfo.Builder(W, H, ++n).create());
        k = page.getCanvas();
        y = M;
        ink.setColor(0xFF6B625D);
        ink.setTextSize(9);
        k.drawText("JK Store Security & Health Report", M, H - 20, ink);
        k.drawText(String.valueOf(n), W - M - 10, H - 20, ink);
    }

    private void text(String s, float size, int color, boolean bold, int left, int after) {
        ink.setTextSize(size);
        ink.setColor(color);
        ink.setTypeface(bold ? android.graphics.Typeface.DEFAULT_BOLD : android.graphics.Typeface.DEFAULT);
        StaticLayout l = new StaticLayout(s, ink, W - 2 * M - left, Layout.Alignment.ALIGN_NORMAL, 1.1f, 0, false);
        if (y + l.getHeight() > H - 40) { next(); ink.setTextSize(size); ink.setColor(color); ink.setTypeface(bold ? android.graphics.Typeface.DEFAULT_BOLD : android.graphics.Typeface.DEFAULT); }
        k.save();
        k.translate(M + left, y);
        l.draw(k);
        k.restore();
        y += l.getHeight() + after;
    }

    static int tone(String s) {
        return s.equals(Guard.PASS) || s.equals("FIXED") ? 0xFF1B7447 : s.equals(Guard.FAIL) || s.equals("FIX FAILED") ? 0xFFC8321A : s.equals(Guard.WARN) ? 0xFFA85400 : 0xFF6B625D;
    }

    private static String score(int s) { return s < 0 ? "NOT TESTED" : s + " / 100"; }

    static File make(Context c) throws IOException {
        List<Guard.Row> all = new ArrayList<>(Guard.latest(c).values());
        List<Guard.Past> past = Guard.history(c);
        if (all.isEmpty() || past.isEmpty()) throw new IOException("Pehle ek scan chalao");
        GuardReport r = new GuardReport();
        r.next();
        Guard.Past p = past.get(0);
        int sec = Guard.security(all), health = Guard.health(all);
        r.text("Security & App Health Report", 22, 0xFF1D1917, true, 0, 4);
        r.text("JK Store " + BuildConfig.VERSION_NAME + " (" + BuildConfig.VERSION_CODE + ")   " + Build.MANUFACTURER + " " + Build.MODEL + ", Android " + Build.VERSION.RELEASE + "\nScan: " + p.name + "   " + when(p.time), 10.5f, 0xFF6B625D, false, 0, 12);
        r.text("Security Score: " + score(sec) + "        App Health Score: " + score(health) + (health < 0 ? "" : "  " + Guard.grade(health)), 14, 0xFF1D1917, true, 0, 6);
        StringBuilder h = new StringBuilder();
        for (String g : Guard.HEALTHS) { int s = Guard.health(all, g); h.append(g).append(": ").append(s < 0 ? Guard.SKIP : s + " " + Guard.grade(s)).append("     "); }
        r.text(h.toString().trim(), 10.5f, 0xFF1D1917, false, 0, 6);
        int[] t = Guard.tally(all);
        r.text("Pass " + t[0] + "   Fail " + t[1] + "   Warn " + t[2] + "   Not tested " + t[3], 10.5f, 0xFF1D1917, false, 0, 14);

        r.part("Mudde (Detected Issues)", all, true, Guard.SEC, Guard.HEALTH);
        r.part("Phone ke mudde (app ki kamzori nahi)", all, true, Guard.DEVICE);
        r.head("Pichhle scan se farak");
        List<String> d = diff(past);
        r.text(d.isEmpty() ? (past.size() < 2 ? "Ye pehla scan hai" : "Kuch nahi badla") : android.text.TextUtils.join("\n", d), 10.5f, 0xFF1D1917, false, 0, 12);
        r.head("Lagaye gaye fix");
        StringBuilder f = new StringBuilder();
        for (Vitals.Event e : Vitals.events(c)) if (e.kind.equals(Vitals.FIX)) f.append(when(e.time)).append("  ").append(e.text).append('\n');
        r.text(f.length() == 0 ? "Koi nahi" : f.toString().trim(), 10.5f, 0xFF1D1917, false, 0, 12);
        r.part("Saari jaanch", all, false, Guard.SEC, Guard.DEVICE, Guard.HEALTH);
        r.head("Score ke niyam");
        for (String[] x : Guard.RULES) { r.text(x[0], 11, 0xFF1D1917, true, 0, 1); r.text(x[1], 10, 0xFF6B625D, false, 0, 6); }
        r.doc.finishPage(r.page);
        try (FileOutputStream o = new FileOutputStream(file(c))) { r.doc.writeTo(o); } finally { r.doc.close(); }
        return file(c);
    }

    /** Heading kabhi page ke ant me akeli na rahe. */
    private void head(String s) { if (y > H - 140) next(); text(s, 15, 0xFF1D1917, true, 0, 6); }

    private void part(String title, List<Guard.Row> all, boolean issues, int... areas) {
        head(title);
        int shown = 0;
        String group = "";
        for (Guard.Row r : all) {
            boolean in = false;
            for (int a : areas) in |= r.area == a;
            if (!in || issues && !r.issue()) continue;
            shown++;
            if (!issues && !group.equals(r.group)) { if (y > H - 130) next(); text(group = r.group, 12, 0xFFC8321A, true, 0, 3); }
            if (y > H - 90) next();
            fill.setColor(tone(r.status));
            k.drawCircle(M + 4, y + 7, 3.5f, fill);
            text(r.name + "   [" + r.status + (r.issue() ? ", " + r.severity : "") + (r.fixState.isEmpty() ? "" : ", " + r.fixState) + "]", 11, 0xFF1D1917, true, 14, 1);
            text(r.proof + (r.issue() && !r.advice.isEmpty() ? "\nKya karein: " + r.advice : ""), 10, 0xFF6B625D, false, 14, 6);
        }
        if (shown == 0) text("Koi nahi", 10.5f, 0xFF1D1917, false, 0, 4);
        y += 8;
    }

    /** Isi naam ke pichhle scan se kya badla. */
    static List<String> diff(List<Guard.Past> l) {
        List<String> out = new ArrayList<>();
        if (l.isEmpty()) return out;
        Guard.Past a = l.get(0), b = null;
        for (int i = 1; i < l.size() && b == null; i++) if (l.get(i).name.equals(a.name)) b = l.get(i);
        if (b == null) return out;
        for (java.util.Iterator<String> i = a.states.keys(); i.hasNext(); ) {
            String id = i.next(), now = a.states.optString(id), was = b.states.optString(id, now);
            if (!now.equals(was)) out.add((Guard.find(id) == null ? id : Guard.find(id).name) + ": " + was + " → " + now);
        }
        return out;
    }

    private GuardReport() {}
}
