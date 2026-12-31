package com.jk.store;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageInstaller;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;

/** Naye Android versions ke API yahin ek jagah. */
final class Compat {
    static final int MUTABLE = Build.VERSION.SDK_INT >= 31 ? android.app.PendingIntent.FLAG_MUTABLE : 0;

    static boolean canInstall(Context c) {
        if (Build.VERSION.SDK_INT >= 26) return c.getPackageManager().canRequestPackageInstalls();
        return Settings.Secure.getInt(c.getContentResolver(), Settings.Secure.INSTALL_NON_MARKET_APPS, 0) == 1;
    }

    static Intent allowInstallScreen(Context c) {
        if (Build.VERSION.SDK_INT < 26) return new Intent(Settings.ACTION_SECURITY_SETTINGS);
        return new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:" + c.getPackageName()));
    }

    static long versionCode(PackageInfo p) {
        return Build.VERSION.SDK_INT >= 28 ? p.getLongVersionCode() : p.versionCode;
    }

    /** JK Store se install hui app ka update Android 12+ par bina popup ke ho sakta hai. */
    static void quietUpdate(PackageInstaller.SessionParams p) {
        if (Build.VERSION.SDK_INT >= 31)
            p.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED);
    }

    static boolean calm; // Settings: Animation kam karo

    static boolean animationsOn() {
        return !calm && (Build.VERSION.SDK_INT < 26 || android.animation.ValueAnimator.areAnimatorsEnabled());
    }

    static void noNavScrim(android.view.Window w) {
        if (Build.VERSION.SDK_INT >= 29) w.setNavigationBarContrastEnforced(false);
        // Android 8.0 tak nav ke button hamesha safed hote hain, isliye peeche halka andhera.
        if (Build.VERSION.SDK_INT < 27) w.setNavigationBarColor(0x66000000);
    }

    /** Status bar, nav bar, camera notch aur keyboard ki jagah: left, top, right, bottom. */
    static int[] insets(android.view.WindowInsets i) {
        if (Build.VERSION.SDK_INT >= 30) {
            android.graphics.Insets x = i.getInsets(android.view.WindowInsets.Type.systemBars()
                    | android.view.WindowInsets.Type.displayCutout() | android.view.WindowInsets.Type.ime());
            return new int[] {x.left, x.top, x.right, x.bottom};
        }
        return new int[] {i.getSystemWindowInsetLeft(), i.getSystemWindowInsetTop(),
                i.getSystemWindowInsetRight(), i.getSystemWindowInsetBottom()};
    }

    /** Neeche ke back/home/recent button ki unchai; ungli ke ishare wale phone me 0. Keyboard isme nahi. */
    static int buttons(android.view.WindowInsets i) {
        if (Build.VERSION.SDK_INT >= 30) return i.getInsets(android.view.WindowInsets.Type.tappableElement()).bottom == 0 ? 0 : i.getInsets(android.view.WindowInsets.Type.navigationBars()).bottom;
        if (Build.VERSION.SDK_INT == 29 && i.getTappableElementInsets().bottom == 0) return 0;
        int b = i.getStableInsetBottom(), now = i.getSystemWindowInsetBottom();
        return b > 0 ? b : now < 90 * android.content.res.Resources.getSystem().getDisplayMetrics().density ? now : 0; // zyada = keyboard
    }

    /** Android 12+ ka system splash hatte hi, uske icon ke size ke saath. */
    static void onSplashGone(android.app.Activity a, java.util.function.IntConsumer go) {
        if (Build.VERSION.SDK_INT >= 31)
            a.getSplashScreen().setOnExitAnimationListener(v -> {
                int size = v.getIconView() == null ? 0 : v.getIconView().getWidth();
                go.accept(size);
                v.remove();
            });
    }

    /** Phone ke icon ka aakaar (gol, squircle…), 100x100 me: splash isi tile se khulta hai. */
    static android.graphics.Path iconMask() {
        if (Build.VERSION.SDK_INT >= 31) return new android.graphics.Path(new android.graphics.drawable.AdaptiveIconDrawable(null, null).getIconMask());
        android.graphics.Path p = new android.graphics.Path();
        p.addCircle(50, 50, 50, android.graphics.Path.Direction.CW);
        return p;
    }

    static android.app.Notification.Builder notification(Context c) {
        if (Build.VERSION.SDK_INT < 26) return new android.app.Notification.Builder(c);
        c.getSystemService(android.app.NotificationManager.class).createNotificationChannel(
                new android.app.NotificationChannel("updates", "Updates aur nayi apps",
                        android.app.NotificationManager.IMPORTANCE_DEFAULT));
        return new android.app.Notification.Builder(c, "updates");
    }

    /** Chalta download: bina awaaz, bina popup. */
    static android.app.Notification.Builder loading(Context c) {
        if (Build.VERSION.SDK_INT < 26) return new android.app.Notification.Builder(c).setPriority(android.app.Notification.PRIORITY_LOW);
        c.getSystemService(android.app.NotificationManager.class).createNotificationChannel(
                new android.app.NotificationChannel("downloads", "Chalte download", android.app.NotificationManager.IMPORTANCE_LOW));
        android.app.Notification.Builder b = new android.app.Notification.Builder(c, "downloads");
        if (Build.VERSION.SDK_INT >= 31) b.setForegroundServiceBehavior(android.app.Notification.FOREGROUND_SERVICE_IMMEDIATE);
        return b;
    }

    static void startLoads(Context c, Intent i) { if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i); else c.startService(i); }

    static android.app.PendingIntent loadsIntent(Context c, int id, Intent i) {
        int f = android.app.PendingIntent.FLAG_UPDATE_CURRENT | android.app.PendingIntent.FLAG_IMMUTABLE;
        return Build.VERSION.SDK_INT >= 26 ? android.app.PendingIntent.getForegroundService(c, id, i, f) : android.app.PendingIntent.getService(c, id, i, f);
    }

    static void foreground(android.app.Service s, int id, android.app.Notification n) {
        if (Build.VERSION.SDK_INT >= 29) s.startForeground(id, n, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC); else s.startForeground(id, n);
    }

    /** Android 13+ par notification ki permission maangni padti hai. */
    static void askNotifications(android.app.Activity a) {
        if (Build.VERSION.SDK_INT >= 33
                && a.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED)
            a.requestPermissions(new String[] {android.Manifest.permission.POST_NOTIFICATIONS}, 7);
    }

    /** Bina popup update sirf Android 12+ par, aur sirf un apps ka jo JK Store ne khud install ki. */
    static boolean quietPossible(Context c, String pkg) {
        if (Build.VERSION.SDK_INT < 31) return false;
        try {
            return c.getPackageName().equals(c.getPackageManager().getInstallSourceInfo(pkg).getInstallingPackageName());
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    /** hide: recent apps me andar ka na dikhe. noShots: screenshot aur screen recording hi band. */
    static void privacy(android.app.Activity a, boolean hide, boolean noShots) {
        if (Build.VERSION.SDK_INT >= 33) a.setRecentsScreenshotEnabled(!hide);
        int f = android.view.WindowManager.LayoutParams.FLAG_SECURE;
        if (noShots || hide && Build.VERSION.SDK_INT < 33) a.getWindow().addFlags(f); else a.getWindow().clearFlags(f);
    }

    // ---------------------------------------------------------------- icon, shortcut, widget

    private static final String[] FACES = {"com.jk.store.IconRed", "com.jk.store.IconBlack", "com.jk.store.IconFlag"};

    /** Chuna hua icon, chahe abhi laga na ho. */
    static int face(Context c) {
        int want = UpdateJob.prefs(c).getInt("icon_want", -1);
        return want >= 0 && want < FACES.length ? want : faceNow(c);
    }

    private static int faceNow(Context c) {
        for (int i = 1; i < FACES.length; i++)
            if (c.getPackageManager().getComponentEnabledSetting(new android.content.ComponentName(c, FACES[i])) == PackageManager.COMPONENT_ENABLED_STATE_ENABLED) return i;
        return 0;
    }

    /** App khuli ho tab icon badla to Android use band kar deta hai. Isliye sirf yaad rakho; app se bahar jaate hi lagega. */
    static void face(Context c, int n) { UpdateJob.prefs(c).edit().putInt("icon_want", n).apply(); }

    /** Bahar gaye: 4 second baad bhi app band ho aur koi download na chal raha ho to icon lagao. */
    static void faceLater(Context x, boolean coming) {
        Context c = x.getApplicationContext();
        if (coming || !UpdateJob.prefs(c).contains("icon_want")) return;
        Catalog.UI.postDelayed(() -> faceSet(c), 4000);
    }

    static void faceSet(Context c) {
        int n = UpdateJob.prefs(c).getInt("icon_want", -1);
        if (n < 0 || n >= FACES.length || BaseActivity.visible() || !Installer.jobs().isEmpty()) return;
        UpdateJob.prefs(c).edit().remove("icon_want").apply();
        if (n != faceNow(c)) faceDo(c, n);
    }

    /** Pehle naya chalu, phir baaki band: icon kabhi gayab na ho. */
    private static void faceDo(Context c, int n) {
        for (int k = 0; k < 2; k++) for (int i = 0; i < FACES.length; i++) {
            if ((i == n) != (k == 0)) continue;
            c.getPackageManager().setComponentEnabledSetting(new android.content.ComponentName(c, FACES[i]),
                    i == n ? PackageManager.COMPONENT_ENABLED_STATE_ENABLED : PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP);
        }
        shortcuts(c);
    }

    /** Icon dabaye rakhne par: Search, My apps, Update all, APK check. */
    static void shortcuts(Context c) {
        if (Build.VERSION.SDK_INT < 25) return;
        android.content.pm.ShortcutManager m = c.getSystemService(android.content.pm.ShortcutManager.class);
        if (m == null) return;
        String[] to = {"search", "mine", "all", "file"}, name = {"Search", "My apps", "Update all", "APK check"};
        int[] icon = {R.drawable.ic_s_search, R.drawable.ic_s_apps, R.drawable.ic_s_update, R.drawable.ic_s_check};
        java.util.List<android.content.pm.ShortcutInfo> all = new java.util.ArrayList<>();
        for (int i = 0; i < to.length; i++) all.add(new android.content.pm.ShortcutInfo.Builder(c, to[i]).setShortLabel(Lang.t(name[i])).setRank(i)
                .setActivity(new android.content.ComponentName(c, FACES[faceNow(c)])).setIcon(android.graphics.drawable.Icon.createWithResource(c, icon[i]))
                .setIntent(new Intent(Intent.ACTION_VIEW).setClass(c, JumpActivity.class).putExtra("to", to[i])).build());
        try {
            m.setDynamicShortcuts(all);
        } catch (RuntimeException e) { // icon abhi-abhi badla ho ya launcher mana kare
            Diary.fail("shortcut", e);
        }
    }

    /** Wallpaper ke rang (Android 12+): accent, naram, uske upar ka text, brand. */
    static int[] wallpaper(Context c, boolean night) {
        if (Build.VERSION.SDK_INT < 31) return null;
        return night ? new int[] {c.getColor(android.R.color.system_accent1_200), c.getColor(android.R.color.system_accent1_800), c.getColor(android.R.color.system_accent1_900), c.getColor(android.R.color.system_accent1_600)}
                : new int[] {c.getColor(android.R.color.system_accent1_600), c.getColor(android.R.color.system_accent1_100), 0xFFFFFFFF, c.getColor(android.R.color.system_accent1_600)};
    }

    /** Keyboard ya remote se list par focus aaye to poori list kaali na pade; andar ke button ka nishan rehta hai. */
    static void noShade(android.view.View v) { if (Build.VERSION.SDK_INT >= 26) v.setDefaultFocusHighlightEnabled(false); }

    /** Is view par kinare se khiskana Android ka "back" na ban jaaye (ghisna, lakeer khiskana). */
    static void noBack(android.view.View v) {
        if (Build.VERSION.SDK_INT >= 29) v.setSystemGestureExclusionRects(java.util.Collections.singletonList(new android.graphics.Rect(0, 0, v.getWidth(), v.getHeight())));
    }

    /** Android ka apna record: app pichhli baar kyun band hui. {samay, wajah, tafseel}; Android 11 se. null = is Android me nahi. */
    static java.util.List<String[]> exits(Context c) {
        if (Build.VERSION.SDK_INT < 30) return null;
        java.util.List<String[]> out = new java.util.ArrayList<>();
        for (android.app.ApplicationExitInfo e : c.getSystemService(android.app.ActivityManager.class).getHistoricalProcessExitReasons(null, 0, 30)) {
            int r = e.getReason();
            String k = r == android.app.ApplicationExitInfo.REASON_CRASH ? "crash" : r == android.app.ApplicationExitInfo.REASON_CRASH_NATIVE ? "native" : r == android.app.ApplicationExitInfo.REASON_ANR ? "anr"
                    : r == android.app.ApplicationExitInfo.REASON_LOW_MEMORY ? "memory" : r == android.app.ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE ? "resource" : r == android.app.ApplicationExitInfo.REASON_INITIALIZATION_FAILURE ? "init" : "";
            if (!k.isEmpty()) out.add(new String[] {String.valueOf(e.getTimestamp()), k, String.valueOf(e.getDescription())});
        }
        return out;
    }

    /** Peeche chalne par rok: null = is Android me pata nahi chalta. */
    static Boolean restricted(Context c) { return Build.VERSION.SDK_INT < 28 ? null : c.getSystemService(android.app.ActivityManager.class).isBackgroundRestricted(); }

    static Boolean privateDns(Context c) {
        if (Build.VERSION.SDK_INT < 28) return null;
        android.net.ConnectivityManager m = c.getSystemService(android.net.ConnectivityManager.class);
        android.net.LinkProperties l = m.getLinkProperties(m.getActiveNetwork());
        return l == null ? null : l.isPrivateDnsActive();
    }

    static String installer(Context c) {
        try {
            String s = Build.VERSION.SDK_INT >= 30 ? c.getPackageManager().getInstallSourceInfo(c.getPackageName()).getInstallingPackageName() : c.getPackageManager().getInstallerPackageName(c.getPackageName());
            return s == null ? "" : s;
        } catch (PackageManager.NameNotFoundException | IllegalArgumentException e) {
            return "";
        }
    }

    static boolean canPin(Context c) {
        return Build.VERSION.SDK_INT >= 26 && c.getSystemService(android.appwidget.AppWidgetManager.class) != null
                && c.getSystemService(android.appwidget.AppWidgetManager.class).isRequestPinAppWidgetSupported();
    }

    static boolean pin(Context c) {
        return canPin(c) && c.getSystemService(android.appwidget.AppWidgetManager.class).requestPinAppWidget(new android.content.ComponentName(c, HomeWidget.class), null, null);
    }

    private Compat() {}
}
