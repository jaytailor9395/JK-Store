package com.jk.store;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInstaller;

/** Android batata hai ki install ka kya hua. */
public final class InstallReceiver extends BroadcastReceiver {
    private static Intent waiting; // app band thi, popup abhi baaki
    private static String forPkg;

    /** Install popup kholo. Android kabhi app badalte waqt use chupchaap rok deta hai, isliye dekh kar 4 baar tak koshish. */
    static void resume(BaseActivity a, int left) {
        if (waiting == null) return;
        if (Installer.state(forPkg) != Installer.INSTALLING) { waiting = null; return; }
        a.startActivity(new Intent(waiting));
        a.getWindow().getDecorView().postDelayed(() -> {
            if (a != BaseActivity.top) { if (BaseActivity.visible() || android.os.Build.VERSION.SDK_INT < 29) waiting = null; return; } // popup upar aa gaya; app band hui to agli baar
            if (left > 0) resume(a, left - 1); else waiting = null;
        }, 2000);
    }

    @Override public void onReceive(Context c, Intent i) {
        Lang.load(c);
        String pkg = i.getStringExtra("pkg"), name = i.getStringExtra("name");
        boolean quiet = i.getBooleanExtra("quiet", false);
        int st = i.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE);
        if (st == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            if (quiet && !BaseActivity.visible()) {
                // Android popup maang raha hai par app band hai: notification pehle hi ja chuki hai.
                try {
                    c.getPackageManager().getPackageInstaller()
                            .abandonSession(i.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1));
                } catch (RuntimeException ignored) {
                    // session pehle hi khatm
                }
                Installer.set(pkg, Installer.IDLE);
                UpdateJob.askFirst(c, pkg, i.getLongExtra("code", -1), true);
                Notify.confirm(c, pkg, name, new Intent(c, DetailActivity.class).putExtra("pkg", pkg));
                return;
            }
            Intent ask = i.getParcelableExtra(Intent.EXTRA_INTENT);
            if (ask != null && !BaseActivity.visible()) {
                waiting = ask;
                forPkg = pkg;
                Notify.confirm(c, pkg, name, new Intent(ask));
                return;
            }
            if (ask != null && BaseActivity.top != null) {
                waiting = ask;
                forPkg = pkg;
                resume(BaseActivity.top, 3);
                return;
            }
            if (ask != null) {
                c.startActivity(ask.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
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
        if (pkg.equals(forPkg)) waiting = null;
        if (quiet) {
            if (st == PackageInstaller.STATUS_SUCCESS) { Installer.drop(app, pkg, i.getLongExtra("code", -1)); Notify.updated(app, pkg, name); }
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
