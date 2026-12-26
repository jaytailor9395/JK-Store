package com.jk.store;

import android.content.Context;
import android.os.Build;
import android.widget.LinearLayout;
import java.util.ArrayList;
import java.util.List;

/** "Mere phone par chalegi?" Install se pehle Android, processor, RAM aur jagah ka seedha jawab. */
final class Fit {
    static final int YES = 0, SLOW = 1, NO = 2;

    static final class Row { String name, say; int state; Row(String n, String s, int st) { name = n; say = s; state = st; } }

    static List<Row> rows(Context c, App a) {
        List<Row> l = new ArrayList<>();
        l.add(new Row("Android", Build.VERSION.SDK_INT >= a.minSdk ? Lang.f("Tumhara Android %s chalega", Build.VERSION.RELEASE) : Lang.f("Tumhara Android %s purana hai", Build.VERSION.RELEASE), Build.VERSION.SDK_INT >= a.minSdk ? YES : NO));
        boolean chip = a.abis.isEmpty();
        for (String s : Build.SUPPORTED_ABIS) chip |= a.abis.contains(s);
        l.add(new Row("Processor", Lang.t(chip ? "Theek hai" : "Is app ka version tumhare processor ke liye nahi hai"), chip ? YES : NO));
        Play.Health h = Play.health(c);
        if (a.ram > 0) {
            double have = h.ramAll / 1073741824.0;
            boolean ok = have >= a.ram * .85; // phone "4 GB" bole to Android ko thoda kam dikhta hai
            l.add(new Row("RAM", Lang.f("Chahiye %s GB, tumhare paas %s GB", num(a.ram), num(Math.round(have * 10) / 10.0)), ok ? YES : SLOW));
        }
        long need = a.installed(c) >= 0 ? a.size : a.size * 2 + (50L << 20); // download, phir install
        l.add(new Row("Jagah", Lang.f("Chahiye %s, khali %s", Shelf.size(need), Shelf.size(h.room)), h.room > need ? YES : NO));
        return l;
    }

    private static String num(double n) { return n == Math.floor(n) ? String.valueOf((long) n) : String.valueOf(n); }

    static int all(List<Row> l) { int s = YES; for (Row r : l) s = Math.max(s, r.state); return s; }

    static String say(int s) { return s == YES ? "Tumhare phone par achhi chalegi" : s == SLOW ? "Chalegi, par thodi dheemi ho sakti hai" : "Abhi is phone par nahi chalegi"; }

    static void sheet(BaseActivity a, App app) {
        if (a.cover != null) return;
        List<Row> l = rows(a, app);
        Cover.sheet(a, c -> {
            c.panel.addView(a.text(say(all(l)), 21, R.color.ink, true), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 4, 24, 12));
            for (Row r : l) {
                LinearLayout x = a.row(), m = a.column();
                android.widget.TextView t = a.text(r.state == YES ? "✓" : r.state == SLOW ? "!" : "✕", 16, r.state == YES ? R.color.on_accent : R.color.ink, true);
                t.setGravity(android.view.Gravity.CENTER);
                t.setBackground(BaseActivity.circle(a.col(r.state == YES ? R.color.accent : R.color.line)));
                x.addView(t, a.dp(32), a.dp(32));
                m.addView(a.text(r.name, 16, R.color.ink, true));
                m.addView(a.text(r.say, 14, R.color.muted, false));
                x.addView(m, a.lp(0, BaseActivity.WRAP, 1, 14, 0, 0, 0));
                c.panel.addView(x, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 0, 24, 12));
            }
        });
    }

    private Fit() {}
}
