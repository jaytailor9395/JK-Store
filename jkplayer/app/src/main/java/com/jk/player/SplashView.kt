package com.jk.player

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.BlurMaskFilter
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.provider.Settings
import android.view.View
import android.view.animation.LinearInterpolator
import kotlin.math.min
import kotlin.math.sin

/**
 * Splash scene drawn entirely in code (no video, no sound):
 * - dark theatre bg with 3 soft moving teal light beams
 * - "JK Player" title near the top
 * - the launcher icon opens: small tile (where the system splash icon sat) grows into the
 *   big centered teal tile + play triangle
 * - a progress line fills left to right with an amber dot riding the edge
 * - a row of 4 colour bars moves up and down beneath it
 *
 * The footer ("from JK Store ... Verified" + Terms/Privacy) is real overlaid Views in
 * SplashActivity, not drawn here, so they stay tappable and TalkBack/TV-focusable.
 */
class SplashView(context: Context, private val onDone: () -> Unit) : View(context) {

    private val reduceMotion: Boolean = try {
        Settings.Global.getFloat(context.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f
    } catch (e: Exception) { false }

    private var t = if (reduceMotion) 1f else 0f // overall progress 0..1

    private val bgPaint = Paint().apply { color = Color.parseColor("#10131F") }
    private val beamPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#1E8A93")
        alpha = 46
        maskFilter = BlurMaskFilter(60f, BlurMaskFilter.Blur.NORMAL)
    }
    private val titlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        typeface = Typeface.DEFAULT_BOLD
        textAlign = Paint.Align.CENTER
    }
    private val tilePaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val trianglePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
    private val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#46557A"); strokeCap = Paint.Cap.ROUND
    }
    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#C8321A"); strokeCap = Paint.Cap.ROUND
    }
    private val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#F5A524") }
    private val barColors = intArrayOf(Color.parseColor("#C8321A"), Color.parseColor("#F5A524"), Color.parseColor("#0E7C86"), Color.WHITE)
    private val barPaint = Paint(Paint.ANTI_ALIAS_FLAG)

    private var animator: ValueAnimator? = null

    init {
        setLayerType(LAYER_TYPE_SOFTWARE, null) // BlurMaskFilter needs a software layer
        if (reduceMotion) {
            postDelayed({ onDone() }, 550L)
        } else {
            start()
        }
    }

    private fun start() {
        val a = ValueAnimator.ofFloat(0f, 1f)
        a.duration = 2600L
        a.interpolator = LinearInterpolator()
        a.addUpdateListener { t = it.animatedValue as Float; invalidate() }
        a.addListener(object : android.animation.AnimatorListenerAdapter() {
            override fun onAnimationEnd(animation: android.animation.Animator) { onDone() }
        })
        animator = a
        a.start()
    }

    /** Terms/Privacy link tapped: pause, caller resumes us via resume(). */
    fun pause() = animator?.pause()
    fun resume() = animator?.resume()

    /** Tap anywhere: skip straight to the end. */
    fun skip() {
        animator?.cancel()
        onDone()
    }

    override fun onDraw(canvas: Canvas) {
        val w = width.toFloat(); val h = height.toFloat()
        canvas.drawRect(0f, 0f, w, h, bgPaint)

        // --- 3 soft teal light beams, slowly drifting down from the top ---
        val beamT = (t * 0.6f) % 1f
        for (i in 0..2) {
            val bx = w * (0.22f + i * 0.28f)
            val phase = (beamT + i * 0.33f) % 1f
            val by = -h * 0.3f + phase * h * 1.6f
            canvas.save()
            canvas.rotate(-18f, bx, by)
            canvas.drawRoundRect(RectF(bx - w * 0.09f, by - h * 0.5f, bx + w * 0.09f, by + h * 0.5f), w * 0.09f, w * 0.09f, beamPaint)
            canvas.restore()
        }

        // --- title ---
        titlePaint.textSize = w * 0.09f
        canvas.drawText("JK Player", w / 2f, h * 0.14f, titlePaint)

        // --- icon opening: small (where the system splash icon sat, centre of screen) ---
        // growing into the big tile, settling in the upper-middle area ---
        val openT = min(1f, t / 0.3f)
        val ease = 1f - (1f - openT) * (1f - openT) // ease-out
        val smallSize = min(w, h) * 0.22f
        val bigSize = min(w, h) * 0.34f
        val size = smallSize + (bigSize - smallSize) * ease
        val startCy = h * 0.5f
        val endCy = h * 0.38f
        val cy = startCy + (endCy - startCy) * ease
        val cx = w / 2f

        // white tile fades out as the teal content grows (the icon "opens")
        val whiteAlpha = ((1f - ease) * 255).toInt().coerceIn(0, 255)
        if (whiteAlpha > 0) {
            tilePaint.color = Color.WHITE; tilePaint.alpha = whiteAlpha
            val wSize = smallSize * 1.12f
            canvas.drawRoundRect(RectF(cx - wSize / 2, cy - wSize / 2, cx + wSize / 2, cy + wSize / 2), wSize * 0.22f, wSize * 0.22f, tilePaint)
        }
        tilePaint.color = Color.parseColor("#0E7C86"); tilePaint.alpha = 255
        canvas.drawRoundRect(RectF(cx - size / 2, cy - size / 2, cx + size / 2, cy + size / 2), size * 0.22f, size * 0.22f, tilePaint)
        val triSize = size * 0.34f
        val path = android.graphics.Path().apply {
            moveTo(cx - triSize * 0.4f, cy - triSize)
            lineTo(cx + triSize * 0.75f, cy)
            lineTo(cx - triSize * 0.4f, cy + triSize)
            close()
        }
        canvas.drawPath(path, trianglePaint)

        // --- progress line + amber dot (after the icon has opened) ---
        if (t > 0.3f) {
            val pT = ((t - 0.3f) / 0.55f).coerceIn(0f, 1f)
            val lineY = h * 0.60f
            val lx1 = w * 0.18f; val lx2 = w * 0.82f
            val strokeW = h * 0.012f
            trackPaint.strokeWidth = strokeW; fillPaint.strokeWidth = strokeW
            canvas.drawLine(lx1, lineY, lx2, lineY, trackPaint)
            val fillX = lx1 + (lx2 - lx1) * (pT * 0.7f)
            canvas.drawLine(lx1, lineY, fillX, lineY, fillPaint)
            canvas.drawCircle(fillX, lineY, strokeW * 1.8f, dotPaint)

            // --- 4 colour bars moving up/down ---
            val barY = h * 0.68f
            val barW = w * 0.025f
            val gap = w * 0.04f
            val totalW = barColors.size * barW + (barColors.size - 1) * gap
            var bx = cx - totalW / 2
            for (i in barColors.indices) {
                barPaint.color = barColors[i]
                val amp = h * 0.03f
                val bh = h * 0.05f + amp * (0.5f + 0.5f * sin((t * 9f + i * 1.4f).toDouble()).toFloat())
                canvas.drawRoundRect(RectF(bx, barY - bh / 2, bx + barW, barY + bh / 2), barW / 2, barW / 2, barPaint)
                bx += barW + gap
            }
        }
    }
}
