package com.jk.store;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.os.Build;
import java.io.File;
import java.security.MessageDigest;

/** App kahan se lagi hai, aur haath me aayi APK file asli hai ya nahi. */
final class Origin {
    /** JK ki signing key ke fingerprint. Nayi key se bani app yahan jodo, tab wo bina internet bhi pehchani jayegi. */
    private static final String[] KEYS = {Tests.CERT, "c26a4e7653e0cba91874250a8a8cb79d253ec3010a6cbba4f3cc779dabf29211",
        "d370664d814bb3709e3697f66425d5c8c2313cdabb9b8e62595e42f9af98456c" /* JK Ludo */,
        "c3f002f14464e3034cd0d6bd709bdbf5c56aae5374b9c16e99d77710efcdb81d" /* JK Player */,
        "31dd0daca150db210e21c36ca17c6f5b6815957cbff6e749a1af5c9c2f7c755a" /* JK Calculator */};

    static final int OK = 0, BROKEN = 1, FOREIGN = 2, FAKE = 3, UNKNOWN = 4;

    /** Kisi file ki jaanch ka nateeja. */
    static final class Result {
        final int code;
        final App app;       // OK: yahi lagegi
        final String name;   // file ke andar ka naam
        Result(int code, App app, String name) { this.code = code; this.app = app; this.name = name; }
    }

    static boolean present(Context c, String pkg) {
        try { return c.getPackageManager().getPackageInfo(pkg, 0) != null; } catch (PackageManager.NameNotFoundException e) { return false; }
    }

    static String installer(Context c, String pkg) {
        try {
            String s = Build.VERSION.SDK_INT >= 30 ? c.getPackageManager().getInstallSourceInfo(pkg).getInstallingPackageName() : c.getPackageManager().getInstallerPackageName(pkg);
            return s == null ? "" : s;
        } catch (PackageManager.NameNotFoundException | IllegalArgumentException e) {
            return "";
        }
    }

    /** Phone me yahi version hai par JK Store se nahi laga: ek baar JK Store se lagana chahiye. */
    static boolean needs(Context c, App a) {
        return !a.pkg.equals(c.getPackageName()) && a.installed(c) == a.versionCode && !c.getPackageName().equals(installer(c, a.pkg));
    }

    /** Phone wali file hi list wali file ho sakti hai: phir download ki zaroorat nahi. */
    static File here(Context c, App a) {
        if (a.installed(c) != a.versionCode) return null;
        try {
            File f = new File(c.getPackageManager().getApplicationInfo(a.pkg, 0).sourceDir);
            return a.size > 0 && f.length() == a.size ? f : null;
        } catch (PackageManager.NameNotFoundException e) {
            return null;
        }
    }

    /** List me isi fingerprint wala version. */
    private static App listed(String pkg, String sha) {
        for (App a : Catalog.all()) {
            if (!a.pkg.equals(pkg)) continue;
            if (sha.equalsIgnoreCase(a.sha256)) return a;
            if (a.beta != null && sha.equalsIgnoreCase(a.beta.sha256)) return a.beta;
            for (App o : a.older) if (o != null && sha.equalsIgnoreCase(o.sha256)) return o;
        }
        return null;
    }

    private static App any(String pkg) {
        for (App a : Catalog.all()) if (a.pkg.equals(pkg)) return a;
        return null;
    }

    /** Peeche wale thread par. Pehle list ka SHA-256, warna JK ki key. Dono me se ek bhi na mile to install nahi. */
    static Result look(Context c, File f) throws Exception {
        PackageManager pm = c.getPackageManager();
        PackageInfo p = pm.getPackageArchiveInfo(f.getPath(), PackageManager.GET_SIGNATURES);
        if (p == null) p = pm.getPackageArchiveInfo(f.getPath(), 0);
        if (p == null || !App.safe(p.packageName)) return new Result(BROKEN, null, "");
        p.applicationInfo.sourceDir = p.applicationInfo.publicSourceDir = f.getPath();
        CharSequence l = pm.getApplicationLabel(p.applicationInfo);
        String name = l == null ? p.packageName : l.toString(), sha = Installer.hash(f);
        App a = listed(p.packageName, sha);
        if (a != null) return new Result(OK, a, a.name);
        App same = any(p.packageName);
        if (ours(p)) return new Result(OK, App.file(same, p.packageName, same == null ? name : same.name, p.versionName, Compat.versionCode(p), f.length(), sha, p.applicationInfo.minSdkVersion), name);
        if (same == null) return new Result(FOREIGN, null, name);
        // Store ki app hai par fingerprint nahi mila: ya to nakli, ya itni nayi ki purani list me nahi
        return new Result(Compat.versionCode(p) > same.versionCode ? UNKNOWN : FAKE, null, same.name);
    }

    private static boolean ours(PackageInfo p) throws Exception {
        if (p.signatures == null || p.signatures.length != 1) return false;
        StringBuilder x = new StringBuilder();
        for (byte v : MessageDigest.getInstance("SHA-256").digest(p.signatures[0].toByteArray())) x.append(String.format("%02x", v));
        for (String k : KEYS) if (k.contentEquals(x)) return true;
        return false;
    }

    /** Link JK Store ka hai? Sirf https, aur sirf JK ke GitHub ya website ka pata. Link khulta nahi. */
    static boolean ours(String link) {
        try {
            java.net.URI u = new java.net.URI(link.matches("(?i)[a-z][a-z0-9+.-]*:.*") ? link : "https://" + link);
            java.util.List<String> repo = android.net.Uri.parse(BuildConfig.BASE_URL).getPathSegments(); // naam, repo, main
            if (!"https".equalsIgnoreCase(u.getScheme()) || u.getHost() == null || u.getRawUserInfo() != null || u.getPort() != -1 || repo.size() < 2) return false;
            String host = u.getHost().toLowerCase(java.util.Locale.US), raw = u.getRawPath() == null ? "" : u.getRawPath(), mine = "/" + repo.get(0) + "/" + repo.get(1) + "/";
            if (raw.contains("%") || (raw + "/").contains("/../") || raw.contains("\\")) return false;
            if (host.equals(repo.get(0).toLowerCase(java.util.Locale.US) + ".github.io")) return true;
            return host.equals("github.com") && (raw + "/").startsWith(mine + "releases/") || host.equals("raw.githubusercontent.com") && raw.startsWith(mine + "main/");
        } catch (java.net.URISyntaxException e) {
            return false;
        }
    }

    private Origin() {}
}
