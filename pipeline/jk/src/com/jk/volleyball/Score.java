package com.jk.volleyball;
import android.appwidget.*; import android.content.*;
public class Score extends AppWidgetProvider { public void onUpdate(Context c, AppWidgetManager m, int[] ids){ JK.draw(c); } }
