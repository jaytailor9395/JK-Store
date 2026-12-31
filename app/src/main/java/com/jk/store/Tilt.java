package com.jk.store;

import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.view.View;

/** Phone jhukao to banner thoda ghoomta hai aur uska icon aage uthta hai. */
final class Tilt implements SensorEventListener {
    static Tilt now;
    private final SensorManager m;
    private final Sensor s;
    private float restX, restY, x, y; // aadat ki pakad, aur usse kitna jhuka (-1..1)
    private boolean first = true;
    private View[] cards = {};

    Tilt(Context c) {
        m = c.getSystemService(SensorManager.class);
        s = m == null ? null : m.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
    }

    void on() { if (s != null) m.registerListener(this, s, SensorManager.SENSOR_DELAY_GAME); }
    void off() { if (s != null) m.unregisterListener(this); }
    void cards(View... v) { cards = v; }

    @Override public void onSensorChanged(SensorEvent e) {
        float ax = e.values[0] / 9.8f, ay = e.values[1] / 9.8f;
        if (first) { restX = ax; restY = ay; first = false; }
        restX += (ax - restX) * .01f; // naya pakadne ka tareeka dheere-dheere seedha maana jaata hai
        restY += (ay - restY) * .01f;
        x += (Math.max(-1, Math.min(1, (ax - restX) * 2.2f)) - x) * .16f;
        y += (Math.max(-1, Math.min(1, (ay - restY) * 2.2f)) - y) * .16f;
        for (View v : cards) { apply(v, x, y); if (v instanceof IdCard) ((IdCard) v).lean(x); }
    }

    static void apply(View v, float x, float y) {
        float d = v.getResources().getDisplayMetrics().density;
        v.setCameraDistance(9000 * d);
        v.setRotationY(-x * 11);
        v.setRotationX(-y * 8);
        View up = v.findViewWithTag("deep");
        if (up == null) return;
        up.setTranslationX(-x * 12 * d);
        up.setTranslationY(y * 9 * d);
    }

    @Override public void onAccuracyChanged(Sensor s, int a) {}
}
