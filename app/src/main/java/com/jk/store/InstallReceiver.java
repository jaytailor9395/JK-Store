package com.jk.store;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInstaller;

/** Android batata hai ki install ka kya hua. */
public final class InstallReceiver extends BroadcastReceiver {
    /** Jin apps par Android ko user se poochna hai, line me. Ek baar me ek hi popup, aur har app ka ek hi baar. */
    private static final java.util.LinkedHashMap<String, Intent> ASKS = new java.util.LinkedHashMap<>();
    private static String open;     // jiska popup abhi kholne ko kaha
    private static boolean shown;   // wo sach me upar aa gaya
    private static int tries;
    static final int ASK = 78;

    /** Line ka agla popup. Store saamne ho tabhi. */
    static void next(BaseActivity a) {
        if (a == null || a != BaseActivity.top || open != null) return;
        while (!ASKS.isEmpty()) {
            String pkg = ASKS.keySet().iterator().next();
            if (Installer.state(pkg) != Installer.INSTALLING) { ASKS.remove(pkg); continue; }
            open = pkg;
            shown = false;
            Notify.clear(a, pkg);
            try {
                a.startActivityForResult(new Intent(ASKS.get(pkg)), ASK);
            } catch (RuntimeException e) {
                Diary.fail("ask", e);
                ASKS.remove(pkg);
                open = null;
                Installer.set(pkg, Installer.IDLE);
                continue;
            }
            return;
        }
    }

    /** Store ke upar kuch aaya: popup dikh gaya, ab ye dobara kabhi nahi khulega. */
    static void covered() {
        if (open == null || shown) return;
        shown = true;
        tries = 0;
        ASKS.remove(open);
    }

    /** Store wapas saamne: pichla popup nipat gaya. */
    static void back(BaseActivity a) {
        if (shown) open = null;
        next(a);
    }

    /** Ghoomte button par dabaya: popup baaki ho to kholo; bahut der se koi jawab hi na ho to button chhudao. */
    static void nudge(BaseActivity a, App app) {
        if (!ASKS.containsKey(app.pkg) && Installer.stuck(a, app.pkg)) { if (app.pkg.equals(open)) open = null; Installer.set(app.pkg, Installer.IDLE); }
        next(a);
    }

    /** Popup khule bina hi jawab aa gaya, yaani Android ne use roka (app badalte waqt hota hai): zara ruk kar phir. */
    static void refused(BaseActivity a) {
        if (open == null || shown) return;
        open = null;
        if (++tries < 5) a.getWindow().getDecorView().postDelayed(() -> next(a), 800); else tries = 0; // button dabane par phir khulega
    }

    @Override public void onReceive(Context c, Intent i) {
        Lang.load(c);
        String pkg = i.getStringExtra("pkg"), name = i.getStringExtra("name");
        boolean quiet = i.getBooleanExtra("quiet", false);
        int st = i.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE);
        // Isi app ki purani, chhodi hui koshish ka jawab: nayi wali ko mat chhedo
        if (st != PackageInstaller.STATUS_SUCCESS && !Installer.mine(pkg, i.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1))) return;
        if (st == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            if (quiet) {
                // Khud hone wala update popup maang raha hai: user ke beech me nahi aana, bas khabar.
                Installer.abandon(c, i.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1));
                Installer.set(pkg, Installer.IDLE);
                UpdateJob.askFirst(c, pkg, i.getLongExtra("code", -1), true);
                Notify.confirm(c, pkg, name);
                return;
            }
            Intent ask = i.getParcelableExtra(Intent.EXTRA_INTENT);
            if (ask != null) {
                ASKS.put(pkg, ask);
                if (BaseActivity.visible()) next(BaseActivity.top); else Notify.confirm(c, pkg, name);
                return;
            }
        }
        Installer.set(pkg, Installer.IDLE);
        Context app = c.getApplicationContext();
        Diary.start(app);
        Diary.note(st == PackageInstaller.STATUS_SUCCESS || st == PackageInstaller.STATUS_FAILURE_ABORTED ? "INSTALL" : Diary.BAD,
                pkg + (st == PackageInstaller.STATUS_SUCCESS ? " lag gaya" : " nahi laga, code " + st + " " + i.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)));
        String from = i.getStringExtra("from");
        if (st == PackageInstaller.STATUS_SUCCESS) {
            Shelf.installed(app, pkg, name, from, i.getStringExtra("to"));
            Ledger.installed(app, from == null || from.isEmpty(), i.getLongExtra("size", 0));
            if (BaseActivity.visible()) Sound.play(app, from == null || from.isEmpty() ? Sound.DONE : Sound.UPDATE);
            HomeWidget.refresh(app);
            Installer.clean(app, pkg);
        }
        if (st == PackageInstaller.STATUS_SUCCESS && from != null && !from.isEmpty() && !from.equals(i.getStringExtra("to"))) { // My apps me "1.0 se 2.0" dikhane ke liye
            UpdateJob.prefs(app).edit().putString("was_" + pkg, from + "\n" + i.getStringExtra("to") + "\n" + System.currentTimeMillis()).apply();
        }
        ASKS.remove(pkg);
        if (pkg.equals(open)) open = null;
        if (st == PackageInstaller.STATUS_SUCCESS || st == PackageInstaller.STATUS_FAILURE_INVALID) Installer.drop(app, pkg, i.getLongExtra("code", -1));
        Catalog.UI.postDelayed(() -> next(BaseActivity.top), 400);
        if (quiet) {
            if (st == PackageInstaller.STATUS_SUCCESS) Notify.updated(app, pkg, name);
            else UpdateJob.askFirst(app, pkg, i.getLongExtra("code", -1), false);
            return;
        }
        if (st == PackageInstaller.STATUS_SUCCESS) Notify.clear(app, pkg);
        switch (st) {
            case PackageInstaller.STATUS_SUCCESS:
                Installer.toast(app, Lang.f("%s install ho gaya", name));
                break;
            case PackageInstaller.STATUS_FAILURE_ABORTED:
                break; // user ne khud cancel kiya
            case PackageInstaller.STATUS_FAILURE_CONFLICT:
                Installer.toast(app, Lang.f("%s: purani app alag key se bani hai. Use uninstall karke dobara install karo.", name));
                break;
            case PackageInstaller.STATUS_FAILURE_STORAGE:
                Installer.toast(app, Lang.t("Phone me jagah kam hai."));
                break;
            case PackageInstaller.STATUS_FAILURE_INCOMPATIBLE:
                Installer.toast(app, Lang.f("%s is phone par nahi chalegi.", name));
                break;
            default:
                Installer.toast(app, Lang.f("%s install nahi ho paya.", name));
        }
    }
}
