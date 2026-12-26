package com.jk.store;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.TextView;

/** kit/splash ka namoona: girti gendein. */
public class KitActivity extends Activity {
    private JKSplash splash;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        FrameLayout f = new FrameLayout(this);
        int d = (int) getResources().getDisplayMetrics().density;
        View logo = new Bag.Logo(this);
        FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(40 * d, 40 * d);
        p.setMargins(20 * d, 60 * d, 0, 0);
        f.addView(logo, p);
        TextView t = new TextView(this);
        t.setText("KIT HOME");
        f.addView(t, new FrameLayout.LayoutParams(-2, -2, Gravity.CENTER));
        setContentView(f);
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        Paint q = new Paint(Paint.ANTI_ALIAS_FLAG);
        JKSplash.Scene s = (Canvas c, RectF box, float time, float in, boolean dark) -> {
            for (int i = 0; i < 5; i++) {
                q.setColor(i % 2 == 0 ? 0xFF0E7C86 : 0xFFC8321A);
                q.setAlpha((int) (255 * in));
                float g = Math.max(0, Math.min(1, time * 1.4f - i * .22f));
                c.drawCircle(box.left + box.width() * (i + 1) / 6, box.top + box.height() * (.1f + .75f * g * g), box.width() * .06f, q);
            }
        };
        if (b == null) splash = JKSplash.show(this, logo, s, privacy -> startActivity(new Intent(this, InfoActivity.class).putExtra("page", privacy ? InfoActivity.PRIVACY : InfoActivity.TERMS)), () -> splash = null);
    }

    @Override protected void onResume() { super.onResume(); if (splash != null) splash.resume(); }
}
