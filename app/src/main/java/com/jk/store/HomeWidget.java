package com.jk.store;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.view.View;
import android.widget.RemoteViews;

/** Phone ki home screen par: aaj ki app aur kitne update baaki. */
public final class HomeWidget extends AppWidgetProvider {
    @Override public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
        PendingResult wait = goAsync();
        new Thread(() -> { try { draw(c.getApplicationContext()); } finally { wait.finish(); } }, "widget").start();
    }

    static void refresh(Context context) {
        Context c = context.getApplicationContext();
        if (AppWidgetManager.getInstance(c) == null || ids(c).length == 0) return;
        new Thread(() -> draw(c), "widget").start();
    }

    private static int[] ids(Context c) { return AppWidgetManager.getInstance(c).getAppWidgetIds(new ComponentName(c, HomeWidget.class)); }

    private static PendingIntent jump(Context c, int id, String to) {
        return PendingIntent.getActivity(c, id, new Intent(c, JumpActivity.class).putExtra("to", to).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private static synchronized void draw(Context c) {
        Lang.load(c);
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(c);
        App a = Shelf.today();
        int n = 0;
        for (App x : Catalog.apps) if (x.hasUpdate(c)) n++;
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget);
        v.setTextViewText(R.id.label, a == null ? "JK Store" : Lang.t("Aaj ki app"));
        v.setTextViewText(R.id.name, a == null ? Lang.t("Dekhne ke liye dabao.") : a.name);
        v.setTextViewText(R.id.updates, n > 9 ? "9+" : String.valueOf(n));
        v.setContentDescription(R.id.updates, Lang.f("%d update baaki", n));
        v.setViewVisibility(R.id.updates, n > 0 ? View.VISIBLE : View.GONE);
        v.setImageViewResource(R.id.icon, R.mipmap.ic_launcher);
        if (a != null) {
            try {
                v.setImageViewBitmap(R.id.icon, Images.load(c, a.icon, 144));
            } catch (Exception e) {
                Diary.fail("widget icon", e);
            }
        }
        v.setOnClickPendingIntent(R.id.root, jump(c, 91, a == null ? "home" : "app:" + a.pkg));
        v.setOnClickPendingIntent(R.id.updates, jump(c, 92, "mine"));
        AppWidgetManager.getInstance(c).updateAppWidget(new ComponentName(c, HomeWidget.class), v);
    }
}
