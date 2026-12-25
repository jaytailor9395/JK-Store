package com.jk.store;

import android.content.Context;
import android.media.AudioAttributes;
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.AudioTrack;

/** Chhoti awaazein, yahin bani hui; koi file nahi. Phone silent ho to chup. */
final class Sound {
    static final int DONE = 0, UPDATE = 1, BADGE = 2, SCRATCH = 3, POP = 4;
    private static final int RATE = 22050;
    // har awaaz: sur (Hz) ek ke baad ek
    private static final float[][] NOTES = {{659, 988}, {784, 1047}, {523, 659, 784, 1047}, {880, 1175, 1568}, {740}};

    static short[] wave(int kind) {
        float[] n = NOTES[kind];
        int step = RATE / (kind == BADGE ? 9 : 11), tail = RATE / 3;
        float[] mix = new float[step * (n.length - 1) + tail];
        for (int k = 0; k < n.length; k++) for (int i = 0; i < tail; i++) {
            double t = i / (double) RATE, e = Math.min(1, t * 200) * Math.exp(-t * 13) * Math.min(1, (tail - i) / 300.0);
            mix[k * step + i] += (float) (e * (Math.sin(2 * Math.PI * n[k] * t) + .25 * Math.sin(4 * Math.PI * n[k] * t)));
        }
        short[] s = new short[mix.length];
        for (int i = 0; i < s.length; i++) s[i] = (short) Math.max(-32000, Math.min(32000, mix[i] * 6500));
        return s;
    }

    static void play(Context c, int kind) {
        if (!UpdateJob.prefs(c).getBoolean("sound", true)) return;
        AudioManager m = c.getSystemService(AudioManager.class);
        if (m == null || m.getRingerMode() != AudioManager.RINGER_MODE_NORMAL) return;
        new Thread(() -> {
            AudioTrack t = null;
            try {
                short[] s = wave(kind);
                t = new AudioTrack(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build(),
                        new AudioFormat.Builder().setSampleRate(RATE).setEncoding(AudioFormat.ENCODING_PCM_16BIT).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build(),
                        s.length * 2, AudioTrack.MODE_STATIC, AudioManager.AUDIO_SESSION_ID_GENERATE);
                t.write(s, 0, s.length);
                t.play();
                Thread.sleep(s.length * 1000L / RATE + 120);
            } catch (IllegalStateException | IllegalArgumentException | InterruptedException e) {
                Diary.fail("sound", e);
            } finally {
                if (t != null) t.release();
            }
        }, "sound").start();
    }

    private Sound() {}
}
