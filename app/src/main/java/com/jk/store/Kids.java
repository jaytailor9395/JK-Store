package com.jk.store;

import android.app.AlertDialog;
import android.content.Context;
import android.text.InputFilter;
import android.text.InputType;
import android.view.Gravity;
import android.widget.EditText;
import android.widget.LinearLayout;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Locale;

/** Bachchon ka mode: sirf unke layak apps, aur install, uninstall ya Settings ke liye 4 ank ka PIN. */
final class Kids {
    static boolean on(Context c) { return UpdateJob.prefs(c).getBoolean("kids", false); }

    static boolean fits(App a) {
        if (a.kids) return true;
        String s = a.category.toLowerCase(Locale.ROOT);
        for (String k : new String[] {"kid", "child", "bachch", "educat", "learn"}) if (s.contains(k)) return true;
        return false;
    }

    private static String hash(String salt, String pin) {
        try {
            byte[] b = (salt + pin).getBytes("UTF-8");
            for (int i = 0; i < 20000; i++) b = MessageDigest.getInstance("SHA-256").digest(b);
            StringBuilder s = new StringBuilder();
            for (byte x : b) s.append(String.format("%02x", x));
            return s.toString();
        } catch (Exception e) {
            throw new IllegalStateException(e); // SHA-256 har Android me hai
        }
    }

    static void set(Context c, String pin) {
        String salt = Long.toHexString(new SecureRandom().nextLong());
        UpdateJob.prefs(c).edit().putString("pin", salt + ":" + hash(salt, pin)).putBoolean("kids", true).apply();
    }

    static boolean right(Context c, String pin) {
        String[] s = UpdateJob.prefs(c).getString("pin", ":").split(":", 2);
        return s.length == 2 && hash(s[0], pin).equals(s[1]);
    }

    static void off(Context c) { UpdateJob.prefs(c).edit().remove("pin").putBoolean("kids", false).apply(); }

    /** Bachchon ka mode band ho to seedha; warna sahi PIN par hi. */
    static void ask(BaseActivity a, Runnable ok) {
        if (!on(a)) { ok.run(); return; }
        android.content.SharedPreferences p = UpdateJob.prefs(a);
        long wait = p.getLong("pin_until", 0) - System.currentTimeMillis(); // app band karke bhi ginti nahi mitti
        if (wait > 0 && wait <= 30000) { Installer.toast(a.getApplicationContext(), Lang.f("%d second baad try karo", wait / 1000 + 1)); return; }
        dialog(a, "PIN daalo", "Bachchon ka mode on hai", "Khol do", true, pin -> {
            if (right(a, pin)) { p.edit().remove("pin_wrong").remove("pin_until").apply(); ok.run(); return; }
            int wrong = p.getInt("pin_wrong", 0) + 1;
            p.edit().putInt("pin_wrong", wrong).putLong("pin_until", wrong % 5 == 0 ? System.currentTimeMillis() + 30000 : 0).commit();
            Installer.toast(a.getApplicationContext(), Lang.t("PIN galat hai"));
        });
    }

    static void make(BaseActivity a, Runnable done) {
        dialog(a, "Naya PIN banao", "4 ank ka PIN. Bhool jao to phone ke lock se hatega.", "Chalu karo", false, pin -> {
            set(a, pin);
            Catalog.again(a);
            Diary.note("SETTING", "kids = true");
            done.run();
        });
    }

    private static void dialog(BaseActivity a, String title, String text, String go, boolean forgot, java.util.function.Consumer<String> got) {
        LinearLayout c = a.column();
        c.setPadding(a.dp(24), a.dp(8), a.dp(24), 0);
        c.addView(a.text(text, 14, R.color.muted, false));
        EditText e = new EditText(a);
        e.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_VARIATION_PASSWORD);
        e.setFilters(new InputFilter[] {new InputFilter.LengthFilter(4)});
        e.setTextSize(28);
        e.setGravity(Gravity.CENTER);
        e.setTextColor(a.col(R.color.ink));
        e.setLetterSpacing(.4f);
        e.setContentDescription("PIN");
        c.addView(e, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 12, 0, 0));
        AlertDialog.Builder b = new AlertDialog.Builder(a).setTitle(Lang.t(title)).setView(c)
                .setNegativeButton(Lang.t("Cancel"), null).setPositiveButton(Lang.t(go), null);
        if (forgot && a.getSystemService(android.app.KeyguardManager.class).isDeviceSecure())
            b.setNeutralButton(Lang.t("PIN bhool gaye?"), (d, w) -> a.askPhone(() -> { off(a); Catalog.again(a); MainActivity.relook(); a.recreate(); }));
        AlertDialog d = b.show();
        d.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v -> {
            String pin = e.getText().toString();
            if (pin.length() < 4) { e.setError(Lang.t("4 ank likho")); return; }
            d.dismiss();
            got.accept(pin);
        });
        e.requestFocus();
        d.getWindow().setSoftInputMode(android.view.WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE);
    }

    private Kids() {}
}
