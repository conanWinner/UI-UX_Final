package com.vku.shieldnet

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.animation.ValueAnimator
import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.view.animation.OvershootInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView

/**
 * A custom, persistent notification banner used to display "Safe" scan results.
 * Drops down from the top of the screen like a native system notification,
 * stays visible for a few seconds, and then slides back up.
 * 
 * This replaces the ephemeral Toast which disappears too quickly and looks inconsistent.
 */
class SafeScanFeedbackOverlay(private val context: Context) {

    companion object {
        private const val TAG = "SafeFeedbackOverlay"
        private const val DISPLAY_DURATION_MS = 4000L // Banner stays visible for 4 seconds
        private const val ANIMATION_DURATION_MS = 400L
    }

    private var overlayView: FrameLayout? = null
    private var windowManager: WindowManager? = null
    private var isShowing = false
    private val handler = Handler(Looper.getMainLooper())

    private val autoDismissRunnable = Runnable {
        dismiss()
    }

    /**
     * Show the safe scan success banner.
     * Safe to call from any thread.
     */
    fun show() {
        if (isShowing) return
        
        handler.post {
            try {
                val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
                windowManager = wm

                val view = createBannerView()
                overlayView = view

                // Measure height for animation
                view.measure(
                    View.MeasureSpec.makeMeasureSpec(context.resources.displayMetrics.widthPixels, View.MeasureSpec.EXACTLY),
                    View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED)
                )
                val bannerHeight = view.measuredHeight.toFloat()
                
                // Start hidden (above screen)
                view.translationY = -bannerHeight - dpToPx(50f)

                val params = WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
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
                ).apply {
                    gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
                    // Adjust top margin to clear status bar
                    y = dpToPx(40f).toInt() 
                }

                wm.addView(view, params)
                isShowing = true
                
                // Slide in animation (overshoot bounce)
                ValueAnimator.ofFloat(view.translationY, 0f).apply {
                    duration = ANIMATION_DURATION_MS
                    interpolator = OvershootInterpolator(1.2f)
                    addUpdateListener { animator ->
                        view.translationY = animator.animatedValue as Float
                    }
                    start()
                }

                // Schedule auto-dismiss
                handler.removeCallbacks(autoDismissRunnable)
                handler.postDelayed(autoDismissRunnable, DISPLAY_DURATION_MS)
                
                Log.d(TAG, "✅ Safe scan feedback banner shown")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Failed to show banner: ${e.message}", e)
            }
        }
    }

    /**
     * Dismiss the banner with a slide-up animation.
     * Safe to call from any thread.
     */
    fun dismiss() {
        if (!isShowing) return
        
        handler.removeCallbacks(autoDismissRunnable)
        
        handler.post {
            val view = overlayView ?: return@post
            
            try {
                // Slide out animation
                val bannerHeight = view.height.toFloat()
                ValueAnimator.ofFloat(view.translationY, -bannerHeight - dpToPx(50f)).apply {
                    duration = ANIMATION_DURATION_MS
                    interpolator = DecelerateInterpolator()
                    addUpdateListener { animator ->
                        view.translationY = animator.animatedValue as Float
                    }
                    addListener(object : AnimatorListenerAdapter() {
                        override fun onAnimationEnd(animation: Animator) {
                            try {
                                windowManager?.removeView(view)
                                overlayView = null
                                isShowing = false
                                Log.d(TAG, "✅ Safe scan feedback banner dismissed")
                            } catch (e: Exception) {
                                // View might already be detached
                            }
                        }
                    })
                    start()
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Failed to animate dismiss: ${e.message}", e)
                try {
                    windowManager?.removeView(view)
                } catch (e2: Exception) {
                    // Ignore
                }
                overlayView = null
                isShowing = false
            }
        }
    }

    /**
     * Creates a beautiful, native-looking notification banner view.
     */
    private fun createBannerView(): FrameLayout {
        val root = FrameLayout(context).apply {
            setPadding(dpToPx(16f).toInt(), dpToPx(16f).toInt(), dpToPx(16f).toInt(), dpToPx(16f).toInt())
        }

        // Card container (dark theme style)
        val card = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dpToPx(16f).toInt(), dpToPx(12f).toInt(), dpToPx(16f).toInt(), dpToPx(12f).toInt())
            
            // Subtle dark background with green stroke/glow effect
            val bgDrawable = android.graphics.drawable.GradientDrawable().apply {
                setColor(0xEE1E1E1E.toInt()) // Very dark grey, slightly translucent
                cornerRadius = dpToPx(12f)
                setStroke(dpToPx(1.5f).toInt(), 0x804CAF50.toInt()) // Semi-transparent green border
            }
            background = bgDrawable
            
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                // Elevate slightly (using shadow layer on a custom view normally, but solid bg here is fine)
            }
        }

        // Green Checkmark Icon
        val checkIcon = ImageView(context).apply {
            setImageResource(android.R.drawable.presence_online) // Built-in green dot/check equivalent
            
            // Create a custom checkmark using a generic shape/tint if specific asset isn't available
            // For universal compatibility, we'll draw a green circle baseline
            val iconDrawable = context.getDrawable(android.R.drawable.ic_dialog_info)?.mutate()
            iconDrawable?.setTint(Color.parseColor("#4CAF50")) // Material Green
            setImageDrawable(iconDrawable)
            
            layoutParams = LinearLayout.LayoutParams(dpToPx(24f).toInt(), dpToPx(24f).toInt()).apply {
                marginEnd = dpToPx(12f).toInt()
            }
        }

        // Text content
        val textContainer = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                0,
                LinearLayout.LayoutParams.WRAP_CONTENT,
                1f // Weight 1 to take remaining space
            )
        }

        val titleText = TextView(context).apply {
            text = "An toàn"
            setTextColor(Color.parseColor("#4CAF50")) // Material Green
            textSize = 16f
            setTypeface(null, Typeface.BOLD)
        }

        val descText = TextView(context).apply {
            text = "Không phát hiện đường link độc hại."
            setTextColor(Color.parseColor("#B3FFFFFF")) // 70% White
            textSize = 14f
            setPadding(0, dpToPx(2f).toInt(), 0, 0)
        }

        textContainer.addView(titleText)
        textContainer.addView(descText)

        card.addView(checkIcon)
        card.addView(textContainer)
        
        // Add card to root with shadow/margins
        root.addView(card)
        
        return root
    }

    private fun dpToPx(dp: Float): Float {
        return TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, dp, context.resources.displayMetrics)
    }
}
