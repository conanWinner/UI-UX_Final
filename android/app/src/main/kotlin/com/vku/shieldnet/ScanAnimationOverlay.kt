package com.vku.shieldnet

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.*
import android.os.Build
import android.util.Log
import android.view.View
import android.view.WindowManager
import android.view.animation.LinearInterpolator
import android.view.animation.AccelerateDecelerateInterpolator

/**
 * Full-screen scan animation overlay using WindowManager.
 *
 * Combines two effects:
 * 1. Edge Glow Chase — a neon cyan/blue light that races around the screen edges
 * 2. Laser Scanner — a horizontal beam that sweeps top-to-bottom
 *
 * Shown AFTER screen capture (so it doesn't pollute the screenshot)
 * and dismissed when scan results are ready.
 */
class ScanAnimationOverlay(private val context: Context) {

    companion object {
        private const val TAG = "ScanOverlay"
        private const val EDGE_CHASE_DURATION = 2800L   // ms for one full loop (slower, more dramatic)
        private const val LASER_SWEEP_DURATION = 3500L  // ms for one top→bottom sweep (slower, smoother)
        private const val EDGE_GLOW_WIDTH = 8f          // dp — glow stroke (thicker, more visible)
        private const val LASER_HEIGHT_DP = 6f          // dp — laser beam thickness (thicker, more prominent)
        private const val DIM_ALPHA = 0x66              // ~40% black dim
    }

    private var overlayView: ScanOverlayView? = null
    private var windowManager: WindowManager? = null
    private var isShowing = false

    /** Show the overlay on top of everything. Safe to call from any thread. */
    fun show() {
        if (isShowing) return
        try {
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
            windowManager = wm

            val view = ScanOverlayView(context)
            overlayView = view

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                else
                    @Suppress("DEPRECATION")
                    WindowManager.LayoutParams.TYPE_PHONE,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                        WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                        WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.TRANSLUCENT
            )

            wm.addView(view, params)
            view.startAnimations()
            isShowing = true
            Log.d(TAG, "✅ Scan overlay shown")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Failed to show overlay: ${e.message}", e)
        }
    }

    /** Dismiss the overlay. Safe to call from any thread. */
    fun dismiss() {
        if (!isShowing) return
        try {
            overlayView?.stopAnimations()
            windowManager?.removeView(overlayView)
            overlayView = null
            isShowing = false
            Log.d(TAG, "✅ Scan overlay dismissed")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Failed to dismiss overlay: ${e.message}", e)
        }
    }

    // ══════════════════════════════════════════════════════════════════════
    //  Custom View that draws both effects
    // ══════════════════════════════════════════════════════════════════════

    private class ScanOverlayView(context: Context) : View(context) {

        // ── Edge chase ─────────────────────────────────────────────────
        private var edgeProgress = 0f   // 0..1 — position along perimeter
        private var edgeAnimator: ValueAnimator? = null

        // ── Laser sweep ────────────────────────────────────────────────
        private var laserY = 0f         // 0..1 — vertical position
        private var laserAnimator: ValueAnimator? = null

        // ── Fade-in ────────────────────────────────────────────────────
        private var overlayAlpha = 0f
        private var fadeAnimator: ValueAnimator? = null

        private val density = resources.displayMetrics.density

        // Paints (lazy-allocated so they don't allocate during draw)
        private val dimPaint = Paint().apply {
            color = Color.BLACK
            style = Paint.Style.FILL
        }

        private val edgeGlowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = EDGE_GLOW_WIDTH * density
            strokeCap = Paint.Cap.ROUND
        }

        private val laserPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
        }

        private val laserGlowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            maskFilter = BlurMaskFilter(12 * density, BlurMaskFilter.Blur.NORMAL)
        }

        // Corner radius for edge path
        private val cornerRadius = 0f  // 0 = sharp screen corners

        fun startAnimations() {
            // Fade in
            fadeAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
                duration = 350
                addUpdateListener { overlayAlpha = it.animatedValue as Float; invalidate() }
                start()
            }

            // Edge chase — loops forever
            edgeAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
                duration = EDGE_CHASE_DURATION
                repeatCount = ValueAnimator.INFINITE
                interpolator = LinearInterpolator()
                addUpdateListener { edgeProgress = it.animatedValue as Float; invalidate() }
                start()
            }

            // Laser sweep — loops forever (bounce)
            laserAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
                duration = LASER_SWEEP_DURATION
                repeatCount = ValueAnimator.INFINITE
                repeatMode = ValueAnimator.REVERSE
                interpolator = AccelerateDecelerateInterpolator()
                addUpdateListener { laserY = it.animatedValue as Float; invalidate() }
                start()
            }
        }

        fun stopAnimations() {
            fadeAnimator?.cancel()
            edgeAnimator?.cancel()
            laserAnimator?.cancel()
        }

        override fun onDraw(canvas: Canvas) {
            if (overlayAlpha <= 0f) return
            val w = width.toFloat()
            val h = height.toFloat()
            if (w <= 0 || h <= 0) return

            val saveCount = canvas.saveLayerAlpha(0f, 0f, w, h, (overlayAlpha * 255).toInt())

            // 1) Subtle dim
            dimPaint.alpha = DIM_ALPHA
            canvas.drawRect(0f, 0f, w, h, dimPaint)

            // 2) Edge glow chase
            drawEdgeChase(canvas, w, h)

            // 3) Laser sweep
            drawLaserSweep(canvas, w, h)

            canvas.restoreToCount(saveCount)
        }

        // ── Edge Glow Chase ────────────────────────────────────────────

        private fun drawEdgeChase(canvas: Canvas, w: Float, h: Float) {
            val perimeter = 2 * (w + h)
            val inset = EDGE_GLOW_WIDTH * density / 2f

            // Leading edge position along the perimeter
            val headDist = edgeProgress * perimeter
            // Trail length = 35% of perimeter
            val trailLen = perimeter * 0.35f
            val tailDist = headDist - trailLen

            // Neon cyan → transparent gradient along the trail
            val segments = 60
            for (i in 0 until segments) {
                val frac0 = i.toFloat() / segments
                val frac1 = (i + 1).toFloat() / segments
                val dist0 = tailDist + frac0 * trailLen
                val dist1 = tailDist + frac1 * trailLen

                val p0 = perimeterPoint(dist0, w, h, inset, perimeter)
                val p1 = perimeterPoint(dist1, w, h, inset, perimeter)

                // Alpha fades from 0 (tail) to 255 (head)
                val alpha = (frac1 * 255).toInt().coerceIn(0, 255)
                edgeGlowPaint.color = Color.argb(alpha, 0, 230, 255) // cyan
                edgeGlowPaint.shader = LinearGradient(
                    p0.x, p0.y, p1.x, p1.y,
                    Color.argb((alpha * 0.3f).toInt(), 0, 230, 255),
                    Color.argb(alpha, 0, 230, 255),
                    Shader.TileMode.CLAMP
                )
                canvas.drawLine(p0.x, p0.y, p1.x, p1.y, edgeGlowPaint)
            }
            edgeGlowPaint.shader = null
        }

        /** Map a distance along the perimeter to an (x, y) point. */
        private fun perimeterPoint(rawDist: Float, w: Float, h: Float, inset: Float, perim: Float): PointF {
            // Normalise to [0, perimeter)
            var d = rawDist % perim
            if (d < 0) d += perim

            return when {
                d < w       -> PointF(d, inset)                         // top edge →
                d < w + h   -> PointF(w - inset, d - w)                 // right edge ↓
                d < 2 * w + h -> PointF(w - (d - w - h), h - inset)    // bottom edge ←
                else        -> PointF(inset, h - (d - 2 * w - h))      // left edge ↑
            }
        }

        // ── Laser Sweep ────────────────────────────────────────────────

        private fun drawLaserSweep(canvas: Canvas, w: Float, h: Float) {
            val laserH = LASER_HEIGHT_DP * density
            val glowH = laserH * 8f  // glow extends beyond beam
            val cy = laserY * h

            // Glow behind the laser
            laserGlowPaint.shader = LinearGradient(
                0f, cy - glowH / 2, 0f, cy + glowH / 2,
                intArrayOf(
                    Color.argb(0, 0, 230, 255),
                    Color.argb(60, 0, 230, 255),
                    Color.argb(60, 0, 230, 255),
                    Color.argb(0, 0, 230, 255)
                ),
                floatArrayOf(0f, 0.4f, 0.6f, 1f),
                Shader.TileMode.CLAMP
            )
            canvas.drawRect(0f, cy - glowH / 2, w, cy + glowH / 2, laserGlowPaint)

            // Sharp laser line
            laserPaint.shader = LinearGradient(
                0f, 0f, w, 0f,
                intArrayOf(
                    Color.argb(0, 0, 230, 255),
                    Color.argb(220, 0, 230, 255),
                    Color.argb(255, 180, 255, 255),  // bright center
                    Color.argb(220, 0, 230, 255),
                    Color.argb(0, 0, 230, 255)
                ),
                floatArrayOf(0f, 0.15f, 0.5f, 0.85f, 1f),
                Shader.TileMode.CLAMP
            )
            canvas.drawRect(0f, cy - laserH / 2, w, cy + laserH / 2, laserPaint)
        }
    }
}
