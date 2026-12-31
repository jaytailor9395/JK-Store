package com.jk.store;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.OpenableColumns;
import java.io.File;
import java.io.FileNotFoundException;

/** "Share" ke liye sirf do file deta hai: JK Store ki apni APK aur banaya hua app log. */
public final class ApkProvider extends ContentProvider {
    static final String TYPE = "application/vnd.android.package-archive";

    static Uri uri(android.content.Context c) { return Uri.parse("content://" + c.getPackageName() + ".share/JK-Store.apk"); }

    static Uri log(android.content.Context c) { return Uri.parse("content://" + c.getPackageName() + ".share/" + Diary.FILE); }

    /** Store ki kisi app ki wahi file jo is phone me lagi hai. */
    static Uri app(android.content.Context c, App a) { return Uri.parse("content://" + c.getPackageName() + ".share/app/" + a.pkg + ".apk"); }
    static Uri card(android.content.Context c) { return Uri.parse("content://" + c.getPackageName() + ".share/JK-Rewind.png"); }
    static Uri poster(android.content.Context c) { return Uri.parse("content://" + c.getPackageName() + ".share/" + PosterActivity.FILE); }
    private static boolean isPoster(Uri u) { return PosterActivity.FILE.equals(u.getLastPathSegment()); }
    static Uri me(android.content.Context c) { return Uri.parse("content://" + c.getPackageName() + ".share/" + ProfileActivity.FILE); }
    private static boolean isMe(Uri u) { return ProfileActivity.FILE.equals(u.getLastPathSegment()); }
    static Uri pdf(android.content.Context c) { return Uri.parse("content://" + c.getPackageName() + ".share/" + GuardReport.FILE); }
    private static boolean isPdf(Uri u) { return GuardReport.FILE.equals(u.getLastPathSegment()); }

    /** Kaunsi file milegi, bas isi se tay hota hai; Security scan bhi yahi raasta aazmata hai. */
    static final class Look {
        private final android.content.Context c;
        Look(android.content.Context c) { this.c = c; }

        /** Sirf JK Store ki list wali app ki file bahar jaati hai, phone ki koi aur nahi. */
        private boolean ours(String pkg) {
            if (Catalog.all().isEmpty()) Catalog.loadSaved(c);
            for (App a : Catalog.all()) if (a.pkg.equals(pkg)) return true;
            return false;
        }

        File at(Uri u) {
            java.util.List<String> s = u.getPathSegments();
            File none = new File(c.getFilesDir(), "nahi");
            if (s.size() == 2 && s.get(0).equals("app") && s.get(1).endsWith(".apk")) {
                String pkg = s.get(1).substring(0, s.get(1).length() - 4);
                if (!App.safe(pkg) || !ours(pkg)) return none;
                try { return new File(c.getPackageManager().getApplicationInfo(pkg, 0).sourceDir); } catch (android.content.pm.PackageManager.NameNotFoundException e) { return none; }
            }
            if (isPdf(u)) return new File(c.getCacheDir(), GuardReport.FILE);
            if (isMe(u)) return new File(c.getCacheDir(), ProfileActivity.FILE);
            if (isPoster(u)) return new File(c.getCacheDir(), PosterActivity.FILE);
            if (isCard(u)) return new File(c.getCacheDir(), "rewind.png");
            if (isLog(u)) return Diary.made(c);
            return s.size() == 1 && s.get(0).equals("JK-Store.apk") ? new File(c.getApplicationInfo().sourceDir) : none;
        }
    }

    private static boolean isCard(Uri u) { return "JK-Rewind.png".equals(u.getLastPathSegment()); }

    private static boolean isLog(Uri u) { return Diary.FILE.equals(u.getLastPathSegment()); }
    private File file(Uri u) { return new Look(getContext()).at(u); }

    /** Dost ko "com.jk.x.apk" nahi, app ka naam dikhe. */
    private String named(Uri u) {
        String s = u.getLastPathSegment();
        if (u.getPathSegments().size() != 2 || s == null || !s.endsWith(".apk")) return s;
        for (App a : Catalog.all()) if (s.equals(a.pkg + ".apk")) return a.name.replaceAll("[^\\p{L}\\p{M}\\p{N} ._-]", "").trim() + ".apk";
        return s;
    }

    @Override public boolean onCreate() { return true; }
    @Override public String getType(Uri u) { return isLog(u) ? "text/plain" : isCard(u) || isPoster(u) || isMe(u) ? "image/png" : isPdf(u) ? "application/pdf" : TYPE; }

    @Override public Cursor query(Uri u, String[] cols, String s, String[] a, String o) {
        MatrixCursor c = new MatrixCursor(new String[] {OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE});
        c.addRow(new Object[] {isLog(u) ? Diary.FILE : named(u), file(u).length()});
        return c;
    }

    @Override public ParcelFileDescriptor openFile(Uri u, String mode) throws FileNotFoundException {
        if (!"r".equals(mode)) throw new FileNotFoundException("read only");
        return ParcelFileDescriptor.open(file(u), ParcelFileDescriptor.MODE_READ_ONLY);
    }

    @Override public Uri insert(Uri u, ContentValues v) { throw new UnsupportedOperationException(); }
    @Override public int delete(Uri u, String s, String[] a) { throw new UnsupportedOperationException(); }
    @Override public int update(Uri u, ContentValues v, String s, String[] a) { throw new UnsupportedOperationException(); }
}
