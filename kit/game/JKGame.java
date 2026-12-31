package com.jk.yourapp; // apna package likho

import android.content.ContentProvider;
import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import org.json.JSONObject;

/**
 * Game ka card: level, rank, pichhle match. JK Store ki Profile aur doosri JK games ise padhti hain (sirf padhna, badalna nahi).
 * Har match ke baad JKGame.save(context, json) bulao. Doosri game ka card: JKGame.read(context, "com.jk.volleyball").
 */
public final class JKGame extends ContentProvider {
    private static final String[] FRIENDS = {"com.jk.store", "com.jk.cricket", "com.jk.ludo", "com.jk.cargame", "com.jk.volleyball"};

    public static void save(Context c, JSONObject card) { c.getSharedPreferences("jkgame", 0).edit().putString("card", card.toString()).apply(); }

    /** null = wo game phone me nahi, ya abhi card nahi deti. Background thread par bulao. */
    public static JSONObject read(Context c, String pkg) {
        try (Cursor q = c.getContentResolver().query(Uri.parse("content://" + pkg + ".jk/profile"), null, null, null, null)) {
            return q == null || !q.moveToFirst() ? null : new JSONObject(q.getString(0));
        } catch (Exception e) {
            return null;
        }
    }

    @Override public boolean onCreate() { return true; }

    @Override public Cursor query(Uri u, String[] p, String s, String[] a, String o) {
        String who = getCallingPackage();
        boolean ok = false;
        for (String f : FRIENDS) if (f.equals(who)) ok = true;
        if (!ok || !"profile".equals(u.getLastPathSegment())) return null;
        String card = getContext().getSharedPreferences("jkgame", 0).getString("card", null);
        MatrixCursor m = new MatrixCursor(new String[] {"json"}, 1);
        if (card != null) m.addRow(new Object[] {card});
        return m;
    }

    @Override public String getType(Uri u) { return "vnd.android.cursor.item/jk-card"; }
    @Override public Uri insert(Uri u, ContentValues v) { return null; }
    @Override public int delete(Uri u, String s, String[] a) { return 0; }
    @Override public int update(Uri u, ContentValues v, String s, String[] a) { return 0; }
}
