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

    /** Android 12+ ka system splash hatte hi, uske icon ke size ke saath. */
    static void onSplashGone(android.app.Activity a, java.util.function.IntConsumer go) {
        if (Build.VERSION.SDK_INT >= 31)
            a.getSplashScreen().setOnExitAnimationListener(v -> {
                int size = v.getIconView() == null ? 0 : v.getIconView().getWidth();
                go.accept(size);
                v.remove();
            });
    }

    static android.app.Notification.Builder notification(Context c) {
        if (Build.VERSION.SDK_INT < 26) return new android.app.Notification.Builder(c);
        c.getSystemService(android.app.NotificationManager.class).createNotificationChannel(
                new android.app.NotificationChannel("updates", "Updates aur nayi apps",
                        android.app.NotificationManager.IMPORTANCE_DEFAULT));
        return new android.app.Notification.Builder(c, "updates");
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

    private Compat() {}
}
