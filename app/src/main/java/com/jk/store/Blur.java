package com.jk.store;

import android.graphics.Canvas;
import android.graphics.RecordingCanvas;
import android.graphics.RenderEffect;
import android.graphics.RenderNode;
import android.graphics.Shader;
import android.view.View;

/** Android 12+: peeche ki list ka dhundhla roop. Isse purane Android par ye class load hi nahi hoti. */
final class Blur {
    private final RenderNode node = new RenderNode("glass");

    /** src ka wo hissa jo hamare peeche hai; x, y = src hamse kitna daayein aur neeche. */
    void draw(Canvas c, View src, int x, int y, int w, int h, float r) {
        node.setPosition(0, 0, w, h);
        node.setRenderEffect(RenderEffect.createBlurEffect(r, r, Shader.TileMode.CLAMP));
        RecordingCanvas k = node.beginRecording(w, h);
        try {
            k.translate(x, y);
            src.draw(k);
        } finally {
            node.endRecording();
        }
        c.drawRenderNode(node);
    }
}
