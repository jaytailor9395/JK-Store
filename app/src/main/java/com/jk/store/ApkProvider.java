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
    private static boolean isCard(Uri u) { return "JK-Rewind.png".equals(u.getLastPathSegment()); }

    private static boolean isLog(Uri u) { return Diary.FILE.equals(u.getLastPathSegment()); }
    private File file(Uri u) {
        java.util.List<String> s = u.getPathSegments();
        if (s.size() == 2 && s.get(0).equals("app") && s.get(1).endsWith(".apk")) try {
            return new File(getContext().getPackageManager().getApplicationInfo(s.get(1).substring(0, s.get(1).length() - 4), 0).sourceDir);
        } catch (android.content.pm.PackageManager.NameNotFoundException e) {
            return new File(getContext().getFilesDir(), "nahi");
        }
        if (isCard(u)) return new File(getContext().getCacheDir(), "rewind.png");
        return isLog(u) ? Diary.made(getContext()) : new File(getContext().getApplicationInfo().sourceDir);
    }

    @Override public boolean onCreate() { return true; }
    @Override public String getType(Uri u) { return isLog(u) ? "text/plain" : isCard(u) ? "image/png" : TYPE; }

    @Override public Cursor query(Uri u, String[] cols, String s, String[] a, String o) {
        MatrixCursor c = new MatrixCursor(new String[] {OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE});
        c.addRow(new Object[] {isLog(u) ? Diary.FILE : u.getLastPathSegment(), file(u).length()});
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
