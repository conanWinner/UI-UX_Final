package com.vku.shieldnet

import android.app.Service
import android.app.usage.UsageStatsManager
import android.app.ActivityManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.PixelFormat
import android.graphics.Rect
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.*
import android.view.animation.AnimationUtils
import android.widget.Button
import android.widget.ImageView
import android.widget.LinearLayout
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.widget.ProgressBar

class FloatingBubbleService : Service() {

    private lateinit var windowManager: WindowManager
    private var bubbleView: View? = null
    private var popupView: View? = null
    private var isPopupShowing = false
    private var isDismissing = false // Track dismiss state to prevent multiple calls
    private var isBubbleVisible = false
    private var bubbleParams: WindowManager.LayoutParams? = null
    private val handler = Handler(Looper.getMainLooper())

    // Optimization: Track last known state to avoid unnecessary checks
    private var lastKnownPackage: String? = null
    private var lastKnownProtectedApps: Set<String> = setOf()
    private var lastCheckTime: Long = 0

    // Debounce: Prevent rapid hide/show during multiple window events
    private var pendingCheckRunnable: Runnable? = null
    private val debounceDelay = 100L // 100ms debounce (faster response)

    // Background monitoring check interval
    private var fallbackCheckRunnable: Runnable? = null
    private val FALLBACK_CHECK_INTERVAL = 5000L  // 5 seconds

    // Scan state: Prevent spam clicking
    private var isScanning = false

    // Current scan session data
    private var currentScanResults: List<LinkScanResult> = emptyList()
    private var lastScanTime: Long = 0

    // Double tap detection
    private var lastTapTime: Long = 0
    private val doubleTapTimeout = 500L // 500ms window for double tap

    // Configuration
    private val enableSnapToEdge = false // Set to false to disable snap to edge
    
    // Long-press progress animation
    private var longPressProgressAnimator: ValueAnimator? = null
    private var progressOverlayView: View? = null
    
    private lateinit var notificationManager: ScanNotificationManager
    private lateinit var scanResultPopup: ScanResultPopup
    private lateinit var scanResultHandler: ScanResultHandler
    private lateinit var dangerousLinkDatabase: DangerousLinkDatabase

    // Receiver for protected apps updates
    private val protectedAppsReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == "com.vku.shieldnet.PROTECTED_APPS_UPDATED") {
                android.util.Log.d("FloatingBubble", "🔔 Protected apps updated via broadcast!")
                // Force immediate re-check
                lastKnownProtectedApps = setOf() // Reset cache to force update
                checkAndUpdateBubbleVisibilityDebounced()
            }
        }
    }

    // Receiver for scan results
    private val scanResultReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            android.util.Log.d("FloatingBubble", "🔔 Broadcast received: ${intent?.action}")
            
            if (intent?.action == "com.vku.shieldnet.SHOW_SCAN_RESULT") {
                android.util.Log.d("FloatingBubble", "✅ SHOW_SCAN_RESULT received from Flutter!")

                val isSafe = intent.getBooleanExtra("isSafe", false)
                val label = intent.getStringExtra("label") ?: ""
                val evidence = intent.getStringArrayListExtra("evidence") ?: arrayListOf()
                val recommendation = intent.getStringArrayListExtra("recommendation") ?: arrayListOf()
                val textLabel = intent.getStringExtra("textLabel") ?: ""
                val textType = intent.getIntExtra("textType", -1)
                val textModel = intent.getStringExtra("textModel") ?: ""
                val textScanned = intent.getBooleanExtra("textScanned", false)
                val urlResultsJson = intent.getStringExtra("urlResultsJson") ?: ""

                android.util.Log.d("FloatingBubble", "📊 Result: isSafe=$isSafe, label=$label, textScanned=$textScanned, urls=${urlResultsJson.length}chars")

                // Unlock bubble for next scan
                isScanning = false
                android.util.Log.d("FloatingBubble", "🔓 Scan completed, bubble unlocked")

                if (isSafe) {
                    // ✅ SAFE result: mini feedback only (no disruptive popup)
                    android.util.Log.d("FloatingBubble", "✅ Safe result — showing mini feedback")
                    
                    // Haptic: gentle confirm
                    bubbleView?.performHapticFeedback(
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
                            android.view.HapticFeedbackConstants.CONFIRM
                        else android.view.HapticFeedbackConstants.CONTEXT_CLICK
                    )
                    
                    // Animate bubble green glow + checkmark
                    showSafeResultMiniFeedback()
                    
                    // Show custom persistent notification banner instead of toast
                    SafeScanFeedbackOverlay(this@FloatingBubbleService).show()
                } else {
                    // ⚠️ DANGEROUS result: show full popup with details
                    android.util.Log.d("FloatingBubble", "⚠️ Dangerous result — showing full popup")
                    
                    // Haptic: strong warning
                    bubbleView?.performHapticFeedback(
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
                            android.view.HapticFeedbackConstants.REJECT
                        else android.view.HapticFeedbackConstants.LONG_PRESS
                    )
                    
                    try {
                        scanResultPopup.show(
                            isSafe = isSafe,
                            label = label,
                            evidence = evidence,
                            recommendation = recommendation,
                            textLabel = textLabel,
                            textType = textType,
                            textModel = textModel,
                            textScanned = textScanned,
                            urlResultsJson = urlResultsJson
                        )
                    } catch (e: Exception) {
                        android.util.Log.e("FloatingBubble", "❌ Error showing popup: ${e.message}", e)
                    }
                }
            }
        }
    }

    // Receiver for scan cancellation
    private val scanCancelledReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == "com.vku.shieldnet.SCAN_CANCELLED") {
                android.util.Log.d("FloatingBubble", "🚫 Scan was cancelled - no content found")
                // Animation overlay is dismissed by ScreenCaptureService
                unlockScanning()
            }
        }
    }

    /**
     * Receives DO_SCREEN_CAPTURE from MainActivity with MediaProjection token.
     * Starts ScreenCaptureService (foreground, type=mediaProjection) to do the actual capture.
     * Note: Animation overlay is now handled by ScreenCaptureService itself.
     */
    private val doScreenCaptureReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action != "com.vku.shieldnet.DO_SCREEN_CAPTURE") return

            val resultCode = intent.getIntExtra("resultCode", 0)
            @Suppress("DEPRECATION")
            val data = intent.getParcelableExtra<Intent>("data") ?: return

            android.util.Log.d("FloatingBubble", "📸 DO_SCREEN_CAPTURE — starting ScreenCaptureService")
            val serviceIntent = ScreenCaptureService.newIntent(this@FloatingBubbleService, resultCode, data)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }
            // Animation overlay is now managed by ScreenCaptureService
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        try {
            val notification = notificationManager.createInitialNotification()
            startForeground(1, notification)
            android.util.Log.d("FloatingBubble", "✅ Started as foreground service")
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error starting foreground service: ${e.message}", e)
        }
        return START_STICKY
    }

    override fun onCreate() {
        super.onCreate()
        android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        android.util.Log.d("FloatingBubble", "🚀 FloatingBubbleService.onCreate() called")
        android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        android.util.Log.d("FloatingBubble", "✅ WindowManager obtained")

        // Initialize managers
        notificationManager = ScanNotificationManager(this)
        scanResultPopup = ScanResultPopup(this, windowManager)
        dangerousLinkDatabase = DangerousLinkDatabase(this)
        scanResultHandler = ScanResultHandler(this, dangerousLinkDatabase)
        android.util.Log.d("FloatingBubble", "✅ Managers initialized")

        val inflater = LayoutInflater.from(this)
        bubbleView = inflater.inflate(R.layout.view_bubble, null)
        android.util.Log.d("FloatingBubble", "✅ Bubble view inflated: $bubbleView")

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }

        bubbleParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )

        bubbleParams?.apply {
            gravity = Gravity.TOP or Gravity.START
            x = 0
            y = 200
        }
        android.util.Log.d("FloatingBubble", "✅ Bubble params configured: gravity=${bubbleParams?.gravity}, x=${bubbleParams?.x}, y=${bubbleParams?.y}")

        bubbleView?.apply {
            // Combined touch listener for drag and long press
            var longPressTimer: Runnable? = null
            val handler = Handler(Looper.getMainLooper())
            var initialX = 0
            var initialY = 0
            var initialTouchX = 0f
            var initialTouchY = 0f
            var isDragging = false
            var hasMoved = false
            
            setOnTouchListener { v, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        // Store initial positions
                        initialX = bubbleParams?.x ?: 0
                        initialY = bubbleParams?.y ?: 0
                        initialTouchX = event.rawX
                        initialTouchY = event.rawY
                        isDragging = false
                        hasMoved = false
                        
                        android.util.Log.d("FloatingBubble", "👇 ACTION_DOWN: initialX=$initialX, initialY=$initialY, touchX=$initialTouchX, touchY=$initialTouchY")
                        
                        // Start long press timer
                        longPressTimer = Runnable {
                            if (!hasMoved && !isDragging) {
                                android.util.Log.d("FloatingBubble", "🟢 Long press detected!")
                                // Haptic feedback: CONFIRM when long press completes
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                                    v.performHapticFeedback(android.view.HapticFeedbackConstants.CONFIRM)
                                } else {
                                    v.performHapticFeedback(android.view.HapticFeedbackConstants.CONTEXT_CLICK)
                                }
                                handleLongPress()
                            }
                        }
                        handler.postDelayed(longPressTimer!!, 3000) // 3 seconds
                        
                        // Start circular progress animation after 200ms (confirms user intent)
                        handler.postDelayed({
                            if (!hasMoved && !isDragging) {
                                // Haptic feedback: subtle tick when hold intent detected
                                v.performHapticFeedback(android.view.HapticFeedbackConstants.LONG_PRESS)
                                startLongPressProgressAnimation()
                            }
                        }, 200)
                        true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val deltaX = event.rawX - initialTouchX
                        val deltaY = event.rawY - initialTouchY
                        val distance = kotlin.math.sqrt(deltaX * deltaX + deltaY * deltaY)
                        
                        android.util.Log.d("FloatingBubble", "🔄 ACTION_MOVE: deltaX=$deltaX, deltaY=$deltaY, distance=$distance")
                        
                        if (distance > 20f && !hasMoved) { // Drag threshold
                            hasMoved = true
                            isDragging = true
                            // Cancel long press and progress animation
                            longPressTimer?.let { handler.removeCallbacks(it) }
                            cancelLongPressProgressAnimation()
                            android.util.Log.d("FloatingBubble", "🔄 Drag started")
                        }
                        
                        if (isDragging) {
                            // Update position using initial position + delta
                            bubbleParams?.let { params ->
                                val screenWidth = resources.displayMetrics.widthPixels
                                val screenHeight = resources.displayMetrics.heightPixels
                                val bubbleSize = (88 * resources.displayMetrics.density).toInt()
                                
                                // Calculate new position
                                val newX = initialX + deltaX.toInt()
                                val newY = initialY + deltaY.toInt()
                                
                                // Constrain to screen bounds to prevent disappearing
                                val constrainedX = newX.coerceIn(0, screenWidth - bubbleSize)
                                val constrainedY = newY.coerceIn(0, screenHeight - bubbleSize)
                                
                                android.util.Log.d("FloatingBubble", "📍 Drag: newX=$newX->$constrainedX, newY=$newY->$constrainedY")
                                
                                params.x = constrainedX
                                params.y = constrainedY
                                
                                try {
                                    windowManager.updateViewLayout(bubbleView, params)
                                } catch (e: Exception) {
                                    android.util.Log.e("FloatingBubble", "❌ Error updating position during drag: ${e.message}")
                                }
                            }
                        }
                        true
                    }
                    MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                        android.util.Log.d("FloatingBubble", "👆 ACTION_UP: isDragging=$isDragging, hasMoved=$hasMoved")
                        
                        // Cancel long press timer and progress animation
                        longPressTimer?.let { handler.removeCallbacks(it) }
                        cancelLongPressProgressAnimation()
                        
                        if (isDragging) {
                            // Snap to edge after drag (optional)
                            if (enableSnapToEdge) {
                                snapToEdge()
                            }
                        } else if (!hasMoved) {
                            // Detect double tap
                            val currentTime = System.currentTimeMillis()
                            val timeSinceLastTap = currentTime - lastTapTime
                            
                            if (timeSinceLastTap < doubleTapTimeout) {
                                // Double tap detected - show links details
                                android.util.Log.d("FloatingBubble", "🔵🔵 ========== DOUBLE TAP DETECTED ==========")
                                android.util.Log.d("FloatingBubble", "🔵🔵 Time since last tap: ${timeSinceLastTap}ms")
                                android.util.Log.d("FloatingBubble", "🔵🔵 Double tap timeout: ${doubleTapTimeout}ms")
                                android.util.Log.d("FloatingBubble", "🔵🔵 Calling showLinksDetailsPopup()...")
                                
                                // Visual feedback for double tap
                                bubbleView?.findViewById<ImageView>(R.id.bubble_icon)?.apply {
                                    animate()
                                        .scaleX(1.2f)
                                        .scaleY(1.2f)
                                        .setDuration(100)
                                        .withEndAction {
                                            animate()
                                                .scaleX(1f)
                                                .scaleY(1f)
                                                .setDuration(100)
                                                .start()
                                        }
                                        .start()
                                }
                                
                                showLinksDetailsPopup()
                                lastTapTime = 0 // Reset to prevent triple tap
                            } else {
                                // First tap - just record time and show subtle feedback
                                android.util.Log.d("FloatingBubble", "🔵 ========== FIRST TAP DETECTED ==========")
                                android.util.Log.d("FloatingBubble", "🔵 Current time: $currentTime")
                                android.util.Log.d("FloatingBubble", "🔵 Last tap time: $lastTapTime")
                                android.util.Log.d("FloatingBubble", "🔵 Time since last tap: $timeSinceLastTap")
                                android.util.Log.d("FloatingBubble", "🔵 Waiting for second tap within ${doubleTapTimeout}ms...")
                                lastTapTime = currentTime
                                
                                // Subtle visual feedback for first tap
                                bubbleView?.findViewById<ImageView>(R.id.bubble_icon)?.apply {
                                    animate()
                                        .scaleX(1.1f)
                                        .scaleY(1.1f)
                                        .setDuration(150)
                                        .withEndAction {
                                            animate()
                                                .scaleX(1f)
                                                .scaleY(1f)
                                                .setDuration(150)
                                                .start()
                                        }
                                        .start()
                                }
                                
                                // Subtle visual feedback for first tap (no Toast — per user request)
                            }
                        }
                        
                        // Reset state
                        isDragging = false
                        hasMoved = false
                        true
                    }
                    else -> false
                }
            }
            
            // Set custom icon
            findViewById<ImageView>(R.id.bubble_icon)?.setImageResource(R.drawable.ic_radar_scan)
        }
        android.util.Log.d("FloatingBubble", "✅ Bubble click listener configured")

        // Register receiver for protected apps updates
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            registerReceiver(protectedAppsReceiver, IntentFilter("com.vku.shieldnet.PROTECTED_APPS_UPDATED"), Context.RECEIVER_EXPORTED)
            registerReceiver(scanResultReceiver, IntentFilter("com.vku.shieldnet.SHOW_SCAN_RESULT"), Context.RECEIVER_EXPORTED)
            registerReceiver(scanCancelledReceiver, IntentFilter("com.vku.shieldnet.SCAN_CANCELLED"), Context.RECEIVER_EXPORTED)
            registerReceiver(doScreenCaptureReceiver, IntentFilter("com.vku.shieldnet.DO_SCREEN_CAPTURE"), Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(protectedAppsReceiver, IntentFilter("com.vku.shieldnet.PROTECTED_APPS_UPDATED"))
            registerReceiver(scanResultReceiver, IntentFilter("com.vku.shieldnet.SHOW_SCAN_RESULT"))
            registerReceiver(scanCancelledReceiver, IntentFilter("com.vku.shieldnet.SCAN_CANCELLED"))
            registerReceiver(doScreenCaptureReceiver, IntentFilter("com.vku.shieldnet.DO_SCREEN_CAPTURE"))
        }
        android.util.Log.d("FloatingBubble", "✅ Broadcast receivers registered")

        // Start monitoring foreground app
        startMonitoringForegroundApp()
        android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        android.util.Log.d("FloatingBubble", "✅ FloatingBubbleService initialization complete")
        android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    }

    override fun onDestroy() {
        super.onDestroy()
        stopMonitoringForegroundApp()
        scanResultPopup.dismiss()
        dismissPopup()
        hideBubble()
        bubbleView = null

        try {
            unregisterReceiver(protectedAppsReceiver)
            unregisterReceiver(scanResultReceiver)
            unregisterReceiver(scanCancelledReceiver)
            unregisterReceiver(doScreenCaptureReceiver)
        } catch (e: Exception) {
            // Receiver not registered
        }
    }

    /**
     * Start monitoring foreground app
     * Primary: UsageStatsManager polling every 1.5s
     * Fallback: ActivityManager.getRunningTasks (deprecated but works without extra permission)
     */
    private fun startMonitoringForegroundApp() {
        // Poll UsageStats every 1.5 seconds to detect foreground app changes
        fallbackCheckRunnable = object : Runnable {
            override fun run() {
                checkAndUpdateBubbleVisibilityDebounced()
                handler.postDelayed(this, 1500L)
            }
        }
        handler.post(fallbackCheckRunnable!!)
        android.util.Log.d("FloatingBubble", "✅ Monitoring started: Primary=UsageStats polling (1.5s)")
    }

    /**
     * Stop monitoring
     */
    private fun stopMonitoringForegroundApp() {
        handler.removeCallbacksAndMessages(null)
        fallbackCheckRunnable?.let { handler.removeCallbacks(it) }
        android.util.Log.d("FloatingBubble", "🛑 Monitoring stopped")
    }

    /**
     * Debounced version to avoid excessive checks during rapid window events
     */
    private fun checkAndUpdateBubbleVisibilityDebounced() {
        // Cancel pending check if exists
        pendingCheckRunnable?.let { handler.removeCallbacks(it) }

        // Schedule new check after debounce delay
        pendingCheckRunnable = Runnable {
            checkAndUpdateBubbleVisibility()
        }
        handler.postDelayed(pendingCheckRunnable!!, debounceDelay)
    }

    /**
     * Check and update bubble visibility
     * Skip if app and protected list unchanged
     */
    private fun checkAndUpdateBubbleVisibility() {
        Thread {
            try {
                lastCheckTime = System.currentTimeMillis()

                // Prioritize UsageStats for foreground app detection
                val currentPackage = getAppFromUsageStats()
                    ?: getCurrentForegroundApp() // Fallback to ActivityManager

                val protectedApps = getProtectedAppsFromStorage()

                // Skip if nothing changed AND bubble is already in correct state
                val shouldShow = protectedApps.isNotEmpty() && protectedApps.contains(currentPackage)
                val bubbleInCorrectState = (shouldShow && isBubbleVisible) || (!shouldShow && !isBubbleVisible)
                
                if (currentPackage == lastKnownPackage && protectedApps == lastKnownProtectedApps && bubbleInCorrectState) {
                    android.util.Log.d("FloatingBubble", "⏭️ No change detected and bubble in correct state, skipping update")
                    return@Thread
                } else if (currentPackage == lastKnownPackage && protectedApps == lastKnownProtectedApps) {
                    android.util.Log.d("FloatingBubble", "🔄 Same app but bubble state incorrect, forcing update")
                }

                // Update cache
                lastKnownPackage = currentPackage
                lastKnownProtectedApps = protectedApps

                android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
                android.util.Log.d("FloatingBubble", "🔍 Current app: $currentPackage")
                android.util.Log.d("FloatingBubble", "📋 Protected apps (${protectedApps.size}):")
                protectedApps.forEachIndexed { index, app ->
                    android.util.Log.d("FloatingBubble", "   ${index + 1}. $app")
                }

                if (currentPackage == null) {
                    android.util.Log.d("FloatingBubble", "⚠️ Current app is null → keeping current state")
                    return@Thread
                }

                // Only hide bubble when user actually opens ShieldNet app
                // Don't hide for temporary overlays (bubble, dialog, notification)
                if (currentPackage == packageName) {
                    // Keep bubble visible if already showing (user might be interacting with bubble)
                    if (isBubbleVisible) {
                        android.util.Log.d("FloatingBubble", "🏠 ShieldNet overlay detected but keeping bubble visible")
                        return@Thread
                    }
                    // Don't show bubble if not already visible
                    android.util.Log.d("FloatingBubble", "🏠 In ShieldNet app → not showing bubble")
                    return@Thread
                }

                val shouldShowBubble = protectedApps.isNotEmpty() && protectedApps.contains(currentPackage)

                if (protectedApps.isEmpty()) {
                    android.util.Log.d("FloatingBubble", "⚠️ Protected list is EMPTY → hiding bubble")
                } else if (shouldShowBubble) {
                    android.util.Log.d("FloatingBubble", "✅ App in protected list → showing bubble")
                } else {
                    android.util.Log.d("FloatingBubble", "❌ App NOT in protected list → hiding bubble")
                }
                android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

                Handler(Looper.getMainLooper()).post {
                    if (shouldShowBubble) {
                        showBubble()
                    } else {
                        hideBubble()
                        // Clear scan results when hiding bubble (switching to different app)
                        if (currentScanResults.isNotEmpty()) {
                            clearScanResults()
                        }
                    }
                }
            } catch (e: Exception) {
                android.util.Log.e("FloatingBubble", "❌ Error checking visibility: ${e.message}", e)
            }
        }.start()
    }

    /**
     * Show bubble
     */
    private fun showBubble() {
        if (isBubbleVisible) {
            android.util.Log.d("FloatingBubble", "⚠️ Bubble already visible, skipping")
            return
        }

        try {
            bubbleView?.let {
                android.util.Log.d("FloatingBubble", "🔵 Adding bubble view to WindowManager...")
                android.util.Log.d("FloatingBubble", "   - View: $it")
                android.util.Log.d("FloatingBubble", "   - Params: x=${bubbleParams?.x}, y=${bubbleParams?.y}")
                windowManager.addView(it, bubbleParams)
                isBubbleVisible = true
                android.util.Log.d("FloatingBubble", "✅ Bubble shown successfully")
                
                // Start subtle pulsing animation to indicate long press is needed
                startPulsingAnimation()
            } ?: run {
                android.util.Log.e("FloatingBubble", "❌ bubbleView is NULL!")
            }
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error showing bubble: ${e.message}", e)
            e.printStackTrace()
        }
    }

    /**
     * Start subtle pulsing animation to indicate interaction
     */
    private fun startPulsingAnimation() {
        bubbleView?.findViewById<ImageView>(R.id.bubble_icon)?.apply {
            // Different animation based on scan results
            if (currentScanResults.isNotEmpty()) {
                // Green pulsing if has scan results
                animate()
                    .scaleX(1.1f)
                    .scaleY(1.1f)
                    .setDuration(800)
                    .withEndAction {
                        animate()
                            .scaleX(1f)
                            .scaleY(1f)
                            .setDuration(800)
                            .withEndAction {
                                // Repeat if bubble is still visible and not scanning
                                if (isBubbleVisible && !isScanning) {
                                    Handler(Looper.getMainLooper()).postDelayed({
                                        startPulsingAnimation()
                                    }, 1500) // Wait 1.5 seconds before next pulse
                                }
                            }
                            .start()
                    }
                    .start()
            } else {
                // Subtle pulsing if no scan results yet
                animate()
                    .scaleX(1.05f)
                    .scaleY(1.05f)
                    .setDuration(1000)
                    .withEndAction {
                        animate()
                            .scaleX(1f)
                            .scaleY(1f)
                            .setDuration(1000)
                            .withEndAction {
                                // Repeat if bubble is still visible and not scanning
                                if (isBubbleVisible && !isScanning) {
                                    Handler(Looper.getMainLooper()).postDelayed({
                                        startPulsingAnimation()
                                    }, 2000) // Wait 2 seconds before next pulse
                                }
                            }
                            .start()
                    }
                    .start()
            }
        }
    }

    /**
     * Start circular progress animation around the bubble during long-press.
     * Shows a ring filling from 0% → 100% over 2800ms (3s total - 200ms initial delay).
     */
    private fun startLongPressProgressAnimation() {
        android.util.Log.d("FloatingBubble", "🔄 Starting long-press progress animation")
        
        val bubbleIcon = bubbleView?.findViewById<ImageView>(R.id.bubble_icon) ?: return
        val progressRing = bubbleView?.findViewById<ProgressBar>(R.id.long_press_progress)
        
        // Show the progress ring
        progressRing?.visibility = View.VISIBLE
        progressRing?.progress = 0
        
        // Scale up bubble slightly to indicate "active hold"
        bubbleIcon.animate()
            .scaleX(1.15f)
            .scaleY(1.15f)
            .setDuration(200)
            .start()
        
        // Animate progress from 0 → 100 over 2800ms
        longPressProgressAnimator?.cancel()
        longPressProgressAnimator = ValueAnimator.ofInt(0, 100).apply {
            duration = 2800 // 3000ms total - 200ms initial delay
            addUpdateListener { animator ->
                val progress = animator.animatedValue as Int
                progressRing?.progress = progress
            }
            addListener(object : android.animation.AnimatorListenerAdapter() {
                override fun onAnimationEnd(animation: android.animation.Animator) {
                    // Progress complete — pulse effect
                    progressRing?.progress = 100
                    bubbleIcon.animate()
                        .scaleX(1.25f)
                        .scaleY(1.25f)
                        .setDuration(100)
                        .withEndAction {
                            bubbleIcon.animate()
                                .scaleX(1f)
                                .scaleY(1f)
                                .setDuration(150)
                                .start()
                        }
                        .start()
                    // Hide progress ring after completion pulse
                    handler.postDelayed({
                        progressRing?.visibility = View.GONE
                        progressRing?.progress = 0
                    }, 300)
                }
            })
            start()
        }
    }

    /**
     * Cancel the long-press progress animation (user released early or started dragging).
     */
    private fun cancelLongPressProgressAnimation() {
        longPressProgressAnimator?.cancel()
        longPressProgressAnimator = null
        
        val bubbleIcon = bubbleView?.findViewById<ImageView>(R.id.bubble_icon)
        val progressRing = bubbleView?.findViewById<ProgressBar>(R.id.long_press_progress)
        
        // Smoothly reset scale
        bubbleIcon?.animate()
            ?.scaleX(1f)
            ?.scaleY(1f)
            ?.setDuration(150)
            ?.start()
        
        // Hide and reset progress
        progressRing?.visibility = View.GONE
        progressRing?.progress = 0
    }

    /**
     * Hide bubble
     */
    private fun hideBubble() {
        if (!isBubbleVisible) return

        try {
            bubbleView?.let {
                // Stop any ongoing animations
                it.findViewById<ImageView>(R.id.bubble_icon)?.clearAnimation()
                
                windowManager.removeView(it)
                isBubbleVisible = false
                android.util.Log.d("FloatingBubble", "🔒 Bubble hidden")
            }
            // Also dismiss popup if showing
            dismissPopup()
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error hiding bubble: ${e.message}", e)
        }
    }

    /**
     * Handle long press gesture - scan all links on screen
     */
    private fun handleLongPress() {
        // Prevent spam clicking
        if (isScanning) {
            android.util.Log.d("FloatingBubble", "⚠️ Already scanning, ignoring long press")
            return
        }

        android.util.Log.d("FloatingBubble", "👆 Long press detected, checking app protection...")
        
        // Small delay to ensure app package is updated if user just switched apps
        Handler(Looper.getMainLooper()).postDelayed({
            checkAppProtectionAndStartScan()
        }, 100) // 100ms delay to ensure app detection is accurate
    }
    
    /**
     * Check if current app is protected and start scan if allowed
     */
    private fun checkAppProtectionAndStartScan() {
        // Force refresh current app package to ensure accuracy
        android.util.Log.d("FloatingBubble", "🔄 Checking current app protection status...")
        
        // Check if current app is in protected apps list before starting scan
        val currentAppPackage = getCurrentAppPackage()
        val protectedApps = getProtectedAppsFromStorage()
        
        android.util.Log.d("FloatingBubble", "🔍 Protection check details:")
        android.util.Log.d("FloatingBubble", "   Current app: '$currentAppPackage'")
        android.util.Log.d("FloatingBubble", "   Protected apps count: ${protectedApps.size}")
        android.util.Log.d("FloatingBubble", "   Protected apps: ${protectedApps.joinToString(", ")}")
        
        if (protectedApps.isEmpty()) {
            android.util.Log.w("FloatingBubble", "⚠️ No protected apps configured - ignoring scan request")
            return
        }
        
        if (!protectedApps.contains(currentAppPackage)) {
            android.util.Log.i("FloatingBubble", "ℹ️ Current app '$currentAppPackage' is not protected - ignoring scan request")
            
            // Show brief visual feedback that app is not protected
            showAppNotProtectedFeedback()
            return
        }

        // App is protected, proceed with scan
        isScanning = true
        android.util.Log.d("FloatingBubble", "🔒 Scan started, bubble locked")

        // Safety timeout: nếu sau 20s vẫn chưa nhận được kết quả → tự unlock
        handler.postDelayed({
            if (isScanning) {
                android.util.Log.e("FloatingBubble", "⏰ TIMEOUT: No result from Flutter after 20s - force unlocking")
                android.util.Log.e("FloatingBubble", "⏰ Possible causes: MainActivity in background, API timeout, Flutter exception")
                unlockScanning()
            }
        }, 20_000L)

        // Clear previous results
        currentScanResults = emptyList()
        lastScanTime = 0

        // Animation for long press
        animateBubbleClick()

        // Hide bubble BEFORE screen capture so it doesn't appear in screenshot
        hideBubble()
        android.util.Log.d("FloatingBubble", "🔵 Bubble hidden for screen capture")

        // Start OCR scan process
        Handler(Looper.getMainLooper()).postDelayed({
            performOcrScan()
        }, 300) // 300ms delay (enough for animation, reduced from 1000ms)
    }

    /**
     * Trigger OCR scan by launching the transparent MediaProjectionRequestActivity.
     * That activity shows the permission dialog without covering the target app,
     * then starts ScreenCaptureService which captures the correct screen.
     */
    private fun performOcrScan() {
        android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        android.util.Log.d("FloatingBubble", "📸 STARTING OCR SCAN FLOW")
        android.util.Log.d("FloatingBubble", "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        android.util.Log.d("FloatingBubble", "Step 1: Launching MediaProjectionRequestActivity...")
        MediaProjectionRequestActivity.start(this)
        android.util.Log.d("FloatingBubble", "Step 1: ✅ Activity launch intent sent")
    }
    /**
     * Unlock scanning state and dismiss notification
     */
    private fun unlockScanning() {
        isScanning = false
        // Animation overlay is dismissed by ScreenCaptureService
        android.util.Log.d("FloatingBubble", "🔓 Scanning unlocked")
        // Re-show bubble after scan completes
        Handler(Looper.getMainLooper()).post {
            showBubble()
            android.util.Log.d("FloatingBubble", "🔵 Bubble re-shown after scan")
        }
    }
    
    /**
     * Show links details popup when bubble is clicked
     */
    private fun showLinksDetailsPopup() {
        try {
            android.util.Log.d("FloatingBubble", "🔵 ========== SHOWING LINKS DETAILS POPUP ==========")
            android.util.Log.d("FloatingBubble", "🔵 Current scan results count: ${currentScanResults.size}")
            android.util.Log.d("FloatingBubble", "🔵 Is popup already showing: $isPopupShowing")
            
            if (currentScanResults.isNotEmpty()) {
                android.util.Log.d("FloatingBubble", "📋 Showing REAL scan results: ${currentScanResults.size} links")
                
                // Show immediate feedback
                android.widget.Toast.makeText(
                    this@FloatingBubbleService,
                    "Hiển thị ${currentScanResults.size} liên kết đã quét",
                    android.widget.Toast.LENGTH_SHORT
                ).show()
                
                // Show real scan results
                showDetailedLinksPopup(currentScanResults)
                
            } else {
                android.util.Log.d("FloatingBubble", "⚠️ No scan results available - need to scan first")
                
                // Show message to scan first
                android.widget.Toast.makeText(
                    this@FloatingBubbleService,
                    "Chưa có kết quả quét. Nhấn giữ 3 giây để quét link trước.",
                    android.widget.Toast.LENGTH_LONG
                ).show()
                
                // Don't show popup if no real data
                return
            }
            
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error showing links details: ${e.message}", e)
            e.printStackTrace()
            
            // Show error toast
            android.widget.Toast.makeText(
                this@FloatingBubbleService,
                "Error: ${e.message}",
                android.widget.Toast.LENGTH_LONG
            ).show()
        }
    }
    
    /**
     * Show detailed popup with links analysis
     */
    private fun showDetailedLinksPopup(links: List<LinkScanResult>) {
        try {
            android.util.Log.d("FloatingBubble", "🎨 ========== CREATING DETAILED LINKS POPUP ==========")
            android.util.Log.d("FloatingBubble", "🎨 Links count: ${links.size}")
            android.util.Log.d("FloatingBubble", "🎨 Is popup already showing: $isPopupShowing")
            
            // Improved: Clean up existing popup first with proper synchronization
            if (isPopupShowing && popupView != null) {
                android.util.Log.d("FloatingBubble", "🧹 Dismissing existing popup first...")
                
                // Set flag to prevent new popup creation during dismiss
                val wasShowing = isPopupShowing
                isPopupShowing = false
                isDismissing = false // Reset dismiss state
                
                // Clear existing popup immediately without animation for faster transition
                try {
                    popupView?.let { view ->
                        if (view.parent != null) {
                            windowManager.removeView(view)
                        }
                    }
                    popupView = null
                    android.util.Log.d("FloatingBubble", "✅ Existing popup cleared immediately")
                } catch (e: Exception) {
                    android.util.Log.e("FloatingBubble", "❌ Error clearing existing popup: ${e.message}")
                }
                
                // Small delay to ensure cleanup is complete
                Handler(Looper.getMainLooper()).postDelayed({
                    showDetailedLinksPopupInternal(links)
                }, 50) // Reduced delay for faster response
            } else {
                showDetailedLinksPopupInternal(links)
            }
            
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error in showDetailedLinksPopup: ${e.message}", e)
            e.printStackTrace()
        }
    }
    
    private fun showDetailedLinksPopupInternal(links: List<LinkScanResult>) {
        try {
            android.util.Log.d("FloatingBubble", "🎨 Creating popup layout...")
            
            val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                WindowManager.LayoutParams.TYPE_PHONE
            }

            // Standard width for popup, dynamic height but max 80% screen
            val params = WindowManager.LayoutParams(
                (resources.displayMetrics.widthPixels * 0.9).toInt(),
                WindowManager.LayoutParams.WRAP_CONTENT,
                type,
                WindowManager.LayoutParams.FLAG_DIM_BEHIND or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
                PixelFormat.TRANSLUCENT
            )

            params.gravity = Gravity.CENTER
            params.dimAmount = 0.5f
            
            android.util.Log.d("FloatingBubble", "✅ Window params created")
            
            // Fix: Use ContextThemeWrapper to ensure styles (like ?attr/selectableItemBackground) work
            // Using a standard theme that should be available
            val contextThemeWrapper = android.view.ContextThemeWrapper(this, android.R.style.Theme_DeviceDefault_Light_Dialog)
            val inflater = LayoutInflater.from(contextThemeWrapper)
            
            android.util.Log.d("FloatingBubble", "🎨 Inflating popup layout...")
            
            try {
                popupView = inflater.inflate(R.layout.popup_scan_results, null)
                android.util.Log.d("FloatingBubble", "✅ Layout inflated successfully with wrapper")
            } catch (e: Exception) {
                android.util.Log.e("FloatingBubble", "❌ Error inflating popup layout with wrapper: ${e.message}. Trying without wrapper.", e)
                // Fallback to default inflater if wrapper fails
                val defaultInflater = LayoutInflater.from(this)
                popupView = defaultInflater.inflate(R.layout.popup_scan_results, null)
                android.util.Log.d("FloatingBubble", "✅ Layout inflated successfully without wrapper")
            }
            
            android.util.Log.d("FloatingBubble", "🎨 Setting up popup content...")
            
            // Setup Close Button with debounce to prevent multiple rapid clicks
            val closeButton = popupView?.findViewById<android.view.View>(R.id.btn_close_popup)
            android.util.Log.d("FloatingBubble", "🔘 Close button found: ${closeButton != null}")
            
            var lastClickTime = 0L
            closeButton?.setOnClickListener {
                val currentTime = System.currentTimeMillis()
                if (currentTime - lastClickTime > 500) { // 500ms debounce
                    lastClickTime = currentTime
                    android.util.Log.d("FloatingBubble", "❌ Close button clicked")
                    dismissPopup()
                } else {
                    android.util.Log.d("FloatingBubble", "⚠️ Close button click ignored (debounce)")
                }
            }
            
            // Setup Summary Cards
            val safeCount = links.count { it.isSafe }
            val dangerousCount = links.count { !it.isSafe }
            val warningCount = links.count { !it.isSafe && it.riskLevel == LinkScanResult.RISK_WARNING }
            val dangerRealCount = dangerousCount - warningCount
            
            // Update individual count cards
            popupView?.findViewById<android.widget.TextView>(R.id.tv_safe_count)?.text = safeCount.toString()
            popupView?.findViewById<android.widget.TextView>(R.id.tv_warning_count)?.text = warningCount.toString()
            popupView?.findViewById<android.widget.TextView>(R.id.tv_danger_count)?.text = dangerRealCount.toString()
            
            // Update total summary
            val tvSummary = popupView?.findViewById<android.widget.TextView>(R.id.tv_scan_summary)
            val summaryText = "Tổng cộng: ${links.size} liên kết được quét"
            tvSummary?.text = summaryText
            android.util.Log.d("FloatingBubble", "📊 Summary set: $summaryText")
            
            // Setup List
            val linksContainer = popupView?.findViewById<android.widget.LinearLayout>(R.id.layout_links_list)
            android.util.Log.d("FloatingBubble", "📋 Links container found: ${linksContainer != null}")
            linksContainer?.removeAllViews() // Clear any existing
            
            android.util.Log.d("FloatingBubble", "🔄 Adding ${links.size} link items...")
            links.forEachIndexed { index, link ->
                try {
                    val linkView = createLinkItemView(contextThemeWrapper, link, index + 1)
                    linksContainer?.addView(linkView)
                    android.util.Log.d("FloatingBubble", "✅ Added link ${index + 1}: ${link.url}")
                } catch (e: Exception) {
                    android.util.Log.e("FloatingBubble", "❌ Error creating link item ${index + 1}: ${e.message}", e)
                }
            }

            android.util.Log.d("FloatingBubble", "📱 Adding popup to WindowManager...")
            windowManager.addView(popupView, params)
            isPopupShowing = true
            isDismissing = false // Reset dismiss state
            android.util.Log.d("FloatingBubble", "✅ Popup added to WindowManager successfully")
            
            // Smooth entry animation
            popupView?.apply {
                alpha = 0f
                scaleX = 0.9f
                scaleY = 0.9f
                
                animate()
                    ?.alpha(1f)
                    ?.scaleX(1f)
                    ?.scaleY(1f)
                    ?.setDuration(300)
                    ?.setInterpolator(android.view.animation.OvershootInterpolator(0.8f))
                    ?.start()
            }
            android.util.Log.d("FloatingBubble", "🎬 Smooth entry animation started")

            // Auto dismiss after 30 seconds
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                if (isPopupShowing) { // Check if still showing before auto dismiss
                    android.util.Log.d("FloatingBubble", "⏰ Auto dismissing popup after 30s")
                    dismissPopup()
                }
            }, 30000)
            
            android.util.Log.d("FloatingBubble", "🎨 ========== POPUP CREATION COMPLETED ==========")
            
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error in showDetailedLinksPopupInternal: ${e.message}", e)
            e.printStackTrace()
            
            // Show error toast
            android.widget.Toast.makeText(
                this@FloatingBubbleService,
                "Popup error: ${e.message}",
                android.widget.Toast.LENGTH_LONG
            ).show()
        }
    }
    
    /**
     * Create individual link item view with modern design
     */
    private fun createLinkItemView(context: Context, link: LinkScanResult, index: Int): android.view.View {
        val inflater = LayoutInflater.from(context)
        val itemView = inflater.inflate(R.layout.item_scan_result, null)
        
        // Set status badge background and colors based on risk
        val statusBadge = itemView.findViewById<LinearLayout>(R.id.layout_status_badge)
        val tvIcon = itemView.findViewById<android.widget.TextView>(R.id.tv_item_icon)
        val tvStatus = itemView.findViewById<android.widget.TextView>(R.id.tv_item_status)
        
        when (link.riskLevel) {
            LinkScanResult.RISK_SAFE -> {
                statusBadge?.background = androidx.core.content.ContextCompat.getDrawable(context, R.drawable.status_badge_safe)
                tvIcon?.text = "✅"
                tvStatus?.text = "AN TOÀN"
                tvStatus?.setTextColor(0xFF40C58B.toInt()) // App success color
            }
            LinkScanResult.RISK_WARNING -> {
                statusBadge?.background = androidx.core.content.ContextCompat.getDrawable(context, R.drawable.status_badge_warning)
                tvIcon?.text = "⚠️"
                tvStatus?.text = "CẢNH BÁO"
                tvStatus?.setTextColor(0xFFF9BB00.toInt()) // App warning color
            }
            LinkScanResult.RISK_DANGEROUS -> {
                statusBadge?.background = androidx.core.content.ContextCompat.getDrawable(context, R.drawable.status_badge_danger)
                tvIcon?.text = "🚨"
                tvStatus?.text = "NGUY HIỂM"
                tvStatus?.setTextColor(0xFFE14747.toInt()) // App danger color
            }
            else -> {
                statusBadge?.background = androidx.core.content.ContextCompat.getDrawable(context, R.drawable.status_badge_safe)
                tvIcon?.text = "❓"
                tvStatus?.text = "KHÔNG RÕ"
                tvStatus?.setTextColor(0xFF9E9E9E.toInt()) // App neutral60
            }
        }

        // Index number
        itemView.findViewById<android.widget.TextView>(R.id.tv_item_index)?.text = index.toString()

        // URL
        itemView.findViewById<android.widget.TextView>(R.id.tv_item_url)?.text = link.url

        // Context
        val tvContext = itemView.findViewById<android.widget.TextView>(R.id.tv_item_context)
        if (link.context.isNotEmpty()) {
            tvContext?.text = "📝 Ngữ cảnh: ${link.context}"
            tvContext?.visibility = android.view.View.VISIBLE
        } else {
            tvContext?.visibility = android.view.View.GONE
        }

        // Analysis
        itemView.findViewById<android.widget.TextView>(R.id.tv_item_analysis)?.text = getAnalysisDetails(link)

        return itemView
    }
    
    /**
     * Get detailed analysis for a link
     */
    private fun getAnalysisDetails(link: LinkScanResult): String {
        return when (link.riskLevel) {
            LinkScanResult.RISK_SAFE -> {
                "🔒 HTTPS bảo mật • ✅ Domain uy tín • 🛡️ Không phát hiện mối đe dọa"
            }
            LinkScanResult.RISK_WARNING -> {
                "⚠️ HTTP không bảo mật • 🔍 Cần thận trọng khi truy cập"
            }
            LinkScanResult.RISK_DANGEROUS -> {
                "🚨 Phát hiện dấu hiệu lừa đảo • ❌ Domain đáng nghi • 🚫 Không nên truy cập"
            }
            else -> {
                "❓ Chưa thể phân tích đầy đủ • 🔍 Khuyến nghị kiểm tra thủ công"
            }
        }
    }

    /**
     * Snap bubble to nearest edge for better UX
     * Ensures bubble stays visible and doesn't disappear
     */
    private fun snapToEdge() {
        bubbleParams?.let { params ->
            val screenWidth = resources.displayMetrics.widthPixels
            val screenHeight = resources.displayMetrics.heightPixels
            val bubbleSize = (88 * resources.displayMetrics.density).toInt() // 88dp in pixels
            
            // Safe margins to ensure bubble stays visible
            val sideMargin = 10 // Small margin from edges
            val topMargin = 100 // Margin from top (status bar + some space)
            val bottomMargin = 150 // Margin from bottom (navigation bar + some space)
            
            android.util.Log.d("FloatingBubble", "📏 Screen: ${screenWidth}x${screenHeight}, BubbleSize: $bubbleSize")
            android.util.Log.d("FloatingBubble", "📍 Current position: X=${params.x}, Y=${params.y}")
            
            // Calculate distances to edges
            val distanceToLeft = params.x
            val distanceToRight = screenWidth - params.x - bubbleSize
            
            android.util.Log.d("FloatingBubble", "📏 Distances - Left: $distanceToLeft, Right: $distanceToRight")
            
            // Snap to nearest horizontal edge (left or right) but keep visible
            val targetX = if (distanceToLeft < distanceToRight) {
                sideMargin // Snap to left with small margin
            } else {
                screenWidth - bubbleSize - sideMargin // Snap to right with small margin
            }
            
            // Keep current Y but ensure it's within safe bounds
            val targetY = params.y.coerceIn(
                topMargin, // Top safe margin
                screenHeight - bubbleSize - bottomMargin // Bottom safe margin
            )
            
            android.util.Log.d("FloatingBubble", "🎯 Target position: X=$targetX, Y=$targetY")
            
            // Validate target position is within screen bounds
            val safeTargetX = targetX.coerceIn(0, screenWidth - bubbleSize)
            val safeTargetY = targetY.coerceIn(0, screenHeight - bubbleSize)
            
            android.util.Log.d("FloatingBubble", "✅ Safe target position: X=$safeTargetX, Y=$safeTargetY")
            
            // Update params immediately to prevent disappearing
            params.x = safeTargetX
            params.y = safeTargetY
            
            try {
                windowManager.updateViewLayout(bubbleView, params)
                android.util.Log.d("FloatingBubble", "✅ Bubble snapped to edge successfully")
            } catch (e: Exception) {
                android.util.Log.e("FloatingBubble", "❌ Error updating bubble position: ${e.message}", e)
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    /**
     * Animation when bubble is long pressed
     */
    private fun animateBubbleClick() {
        bubbleView?.findViewById<ImageView>(R.id.bubble_icon)?.apply {
            // Long press animation - more dramatic
            animate()
                .scaleX(0.8f)
                .scaleY(0.8f)
                .setDuration(150)
                .withEndAction {
                    animate()
                        .scaleX(1.2f)
                        .scaleY(1.2f)
                        .setDuration(150)
                        .withEndAction {
                            animate()
                                .scaleX(1f)
                                .scaleY(1f)
                                .setDuration(200)
                                .start()
                        }
                        .start()
                }
                .start()

            // Rotation animation - multiple spins for long press
            animate()
                .rotation(rotation + 720f) // 2 full rotations
                .setDuration(500)
                .start()
        }
    }

    /**
     * Show scan popup mockup
     */
    private fun showScanPopup() {
        android.util.Log.d("FloatingBubble", "🔵 showScanPopup called, isPopupShowing: $isPopupShowing")

        if (isPopupShowing) {
            android.util.Log.d("FloatingBubble", "⚠️ Popup already showing, skipping")
            return
        }

        try {
            val inflater = LayoutInflater.from(this)
            popupView = inflater.inflate(R.layout.popup_scan_mockup, null)
            android.util.Log.d("FloatingBubble", "✅ Popup view inflated")

            val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                WindowManager.LayoutParams.TYPE_PHONE
            }

            val params = WindowManager.LayoutParams(
                (resources.displayMetrics.widthPixels * 0.9).toInt(), // 90% screen width
                WindowManager.LayoutParams.WRAP_CONTENT,
                type,
                WindowManager.LayoutParams.FLAG_DIM_BEHIND,
                PixelFormat.TRANSLUCENT
            )

            params.gravity = Gravity.CENTER
            params.dimAmount = 0.6f // Dim background
            params.windowAnimations = android.R.style.Animation_Dialog

            // Setup button listeners
            popupView?.apply {
                // Make popup clickable and focusable
                isFocusable = true
                isClickable = true

                findViewById<ImageView>(R.id.btn_close)?.setOnClickListener {
                    dismissPopup()
                }

                findViewById<Button>(R.id.btn_cancel)?.setOnClickListener {
                    dismissPopup()
                }

                findViewById<Button>(R.id.btn_view_details)?.setOnClickListener {
                    dismissPopup()
                    // TODO: Open details in Flutter
                }

                // Set initial state before animation
                alpha = 0f
                translationY = 100f
            }

            windowManager.addView(popupView, params)
            isPopupShowing = true
            android.util.Log.d("FloatingBubble", "✅ Popup added to window manager")

            // Run animation
            popupView?.animate()
                ?.alpha(1f)
                ?.translationY(0f)
                ?.setDuration(300)
                ?.start()

            // Auto dismiss after 5 seconds (mockup behavior)
            Handler(Looper.getMainLooper()).postDelayed({
                android.util.Log.d("FloatingBubble", "⏰ Auto dismissing popup")
                dismissPopup()
            }, 5000)
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error showing popup: ${e.message}", e)
        }
    }

    /**
     * Close popup with smooth animation
     */
    private fun dismissPopup() {
        android.util.Log.d("FloatingBubble", "🗑️ ========== DISMISSING POPUP ==========")
        android.util.Log.d("FloatingBubble", "🗑️ Is popup showing: $isPopupShowing, Is dismissing: $isDismissing")
        android.util.Log.d("FloatingBubble", "🗑️ Popup view: $popupView")
        
        if (!isPopupShowing || popupView == null || isDismissing) {
            android.util.Log.d("FloatingBubble", "⚠️ Popup not showing, view is null, or already dismissing - nothing to do")
            return
        }

        // Prevent multiple dismiss calls
        isDismissing = true
        isPopupShowing = false
        
        // Use main thread handler for smooth animation
        Handler(Looper.getMainLooper()).post {
            try {
                android.util.Log.d("FloatingBubble", "🎬 Starting smooth dismiss animation...")
                
                val currentPopupView = popupView
                if (currentPopupView == null) {
                    android.util.Log.d("FloatingBubble", "⚠️ Popup view became null during dismiss")
                    isDismissing = false
                    return@post
                }
                
                // Clear any existing animations to prevent conflicts
                currentPopupView.clearAnimation()
                
                // Smooth fade out animation
                currentPopupView.animate()
                    ?.alpha(0f)
                    ?.scaleX(0.95f)
                    ?.scaleY(0.95f)
                    ?.setDuration(250) // Slightly longer for smoother animation
                    ?.setInterpolator(android.view.animation.DecelerateInterpolator())
                    ?.withEndAction {
                        // Use another handler post to ensure smooth removal
                        Handler(Looper.getMainLooper()).post {
                            try {
                                android.util.Log.d("FloatingBubble", "🗑️ Removing popup view from WindowManager...")
                                
                                if (currentPopupView.parent != null) {
                                    windowManager.removeView(currentPopupView)
                                    android.util.Log.d("FloatingBubble", "✅ Popup view removed successfully")
                                } else {
                                    android.util.Log.d("FloatingBubble", "ℹ️ Popup view already removed from parent")
                                }
                                
                                popupView = null
                                isDismissing = false
                                android.util.Log.d("FloatingBubble", "✅ Popup dismissed completely")
                                
                            } catch (e: Exception) {
                                android.util.Log.e("FloatingBubble", "❌ Error removing popup view: ${e.message}", e)
                                // Reset state anyway
                                popupView = null
                                isDismissing = false
                            }
                        }
                    }
                    ?.start()
                    
            } catch (e: Exception) {
                android.util.Log.e("FloatingBubble", "❌ Error in dismiss animation: ${e.message}", e)
                
                // Force cleanup with delay to avoid conflicts
                Handler(Looper.getMainLooper()).postDelayed({
                    try {
                        popupView?.let { view ->
                            if (view.parent != null) {
                                windowManager.removeView(view)
                            }
                        }
                    } catch (e2: Exception) {
                        android.util.Log.e("FloatingBubble", "❌ Error in force cleanup: ${e2.message}")
                    } finally {
                        popupView = null
                        isDismissing = false
                    }
                }, 100) // Small delay to avoid conflicts
            }
        }
    }

    /**
     * Get protected apps from SharedPreferences
     * Android SharedPreferences only supports getStringSet, not getStringList
     */
    private fun getProtectedAppsFromStorage(): Set<String> {
        try {
            val prefs = getSharedPreferences("com.vku.shieldnet", Context.MODE_PRIVATE)

            // Android only supports StringSet (Flutter saves List, becomes Set via MethodChannel)
            val apps = prefs.getStringSet("protectedApps", null) ?: setOf()

            if (!apps.isNullOrEmpty()) {
                android.util.Log.d("FloatingBubble", "✅ Found protected apps (${apps.size}): $apps")
                return apps
            }

            android.util.Log.d("FloatingBubble", "⚠️ No protected apps in SharedPreferences")
            return setOf()
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error reading SharedPreferences: ${e.message}", e)
            return setOf()
        }
    }

    /**
     * Parse JSON array string like ["com.app1", "com.app2"]
     */
    private fun parseJsonArray(jsonStr: String): Set<String> {
        return try {
            jsonStr
                .removeSurrounding("[", "]")
                .split(",")
                .map { it.trim().removeSurrounding("\"") }
                .filter { it.isNotEmpty() }
                .toSet()
        } catch (e: Exception) {
            setOf()
        }
    }

    /**
     * Get package name of currently running app (top activity)
     * This is the app user sees on screen
     */
    private fun getCurrentForegroundApp(): String? {
        return try {
            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                ?: return null

            @Suppress("DEPRECATION")
            val runningTasks = activityManager.getRunningTasks(1)

            if (runningTasks.isNotEmpty()) {
                val topApp = runningTasks[0].topActivity?.packageName
                android.util.Log.d("FloatingBubble", "📱 Top Activity (app on screen): $topApp")
                return topApp
            }

            android.util.Log.d("FloatingBubble", "⚠️ Could not get top activity")
            null
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error getting top activity: ${e.message}")
            null
        }
    }

    private fun getAppFromUsageStats(): String? {
        return try {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) {
                return null
            }

            val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
                ?: return null

            val now = System.currentTimeMillis()
            val timeInterval = 1000 * 30 // 30 seconds

            val stats = usageStatsManager.queryUsageStats(
                UsageStatsManager.INTERVAL_BEST,
                now - timeInterval,
                now
            )

            // Find most recently used app (excluding ShieldNet)
            val currentApp = stats
                .filter { it.packageName != packageName }
                .maxByOrNull { it.lastTimeUsed }
                ?.packageName

            android.util.Log.d("FloatingBubble", "📱 UsageStats app: $currentApp")
            return currentApp
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ UsageStatsManager error: ${e.message}")
            null
        }
    }
    
    /**
     * Lưu kết quả quét vào database để LinkInterceptor có thể sử dụng
     */
    private fun saveScanResultsToDatabase(results: List<LinkScanResult>) {
        try {
            android.util.Log.d("FloatingBubble", "💾 Saving ${results.size} scan results to database...")
            
            // Lọc chỉ lấy link nguy hiểm và cảnh báo
            val dangerousResults = results.filter { 
                !it.isSafe && (it.riskLevel == "dangerous" || it.riskLevel == "warning")
            }
            
            if (dangerousResults.isNotEmpty()) {
                // Lưu vào database
                dangerousLinkDatabase.saveDangerousLinks(dangerousResults, getCurrentAppPackage())
                android.util.Log.d("FloatingBubble", "✅ Saved ${dangerousResults.size} dangerous links to database")
                
                // Log chi tiết các link đã lưu
                dangerousResults.forEach { result ->
                    android.util.Log.d("FloatingBubble", "📝 Saved: ${result.url} (${result.riskLevel})")
                }
            } else {
                android.util.Log.d("FloatingBubble", "ℹ️ No dangerous links to save")
            }
            
        } catch (e: Exception) {
            android.util.Log.e("FloatingBubble", "❌ Error saving scan results to database: ${e.message}", e)
        }
    }
    
    /**
     * Show brief visual feedback when user tries to scan unprotected app
     */
    private fun showAppNotProtectedFeedback() {
        try {
            // Brief animation to show user action was recognized
            animateBubbleClick()
            
            // Show brief toast-like notification (very short duration)
            Handler(Looper.getMainLooper()).post {
                try {
                    android.widget.Toast.makeText(
                        this,
                        "App này chưa được bảo vệ",
                        android.widget.Toast.LENGTH_SHORT
                    ).show()
                } catch (e: Exception) {
                    android.util.Log.w("FloatingBubble", "Could not show feedback toast: ${e.message}")
                }
            }
            
            android.util.Log.d("FloatingBubble", "💬 Showed 'app not protected' feedback to user")
            
        } catch (e: Exception) {
            android.util.Log.w("FloatingBubble", "Error showing app not protected feedback: ${e.message}")
        }
    }
    
    /**
     * Show mini feedback when scan result is SAFE (no threats found).
     * Tints the bubble green for 3 seconds instead of showing a disruptive popup.
     */
    private fun showSafeResultMiniFeedback() {
        try {
            val bubbleIcon = bubbleView?.findViewById<ImageView>(R.id.bubble_icon) ?: return
            
            android.util.Log.d("FloatingBubble", "✅ Showing safe result mini feedback")
            
            // Animate: scale up briefly, tint green
            bubbleIcon.animate()
                .scaleX(1.2f)
                .scaleY(1.2f)
                .setDuration(200)
                .withEndAction {
                    bubbleIcon.animate()
                        .scaleX(1f)
                        .scaleY(1f)
                        .setDuration(200)
                        .start()
                }
                .start()
            
            // Apply green tint overlay
            bubbleIcon.setColorFilter(
                android.graphics.Color.parseColor("#40C58B"),
                android.graphics.PorterDuff.Mode.SRC_ATOP
            )
            
            // Revert after 3 seconds
            handler.postDelayed({
                try {
                    bubbleIcon.clearColorFilter()
                    android.util.Log.d("FloatingBubble", "✅ Safe feedback reverted to normal")
                } catch (e: Exception) {
                    android.util.Log.w("FloatingBubble", "Error reverting safe feedback: ${e.message}")
                }
            }, 3000)
            
        } catch (e: Exception) {
            android.util.Log.w("FloatingBubble", "Error showing safe result feedback: ${e.message}")
        }
    }
    
    /**
     * Lấy package name của app hiện tại
     * Sử dụng cùng logic với checkAndUpdateBubbleVisibilityDebounced để đảm bảo consistency
     */
    private fun getCurrentAppPackage(): String {
        return try {
            // Prioritize UsageStats (doesn't require Accessibility to be active)
            val currentPackage = getAppFromUsageStats()
                ?: getCurrentForegroundApp()
                ?: "unknown"
            android.util.Log.d("FloatingBubble", "📱 Current app package: $currentPackage")
            return currentPackage
        } catch (e: Exception) {
            android.util.Log.w("FloatingBubble", "Could not get current app package: ${e.message}")
            "unknown"
        }
    }
    
    /**
     * Clear current scan results (useful when switching apps)
     */
    private fun clearScanResults() {
        currentScanResults = emptyList()
        lastScanTime = 0
        android.util.Log.d("FloatingBubble", "🧹 Scan results cleared")
    }
    
    /**
     * Check if scan results are still valid (not too old)
     */
    private fun areScanResultsValid(): Boolean {
        val maxAge = 5 * 60 * 1000L // 5 minutes
        val age = System.currentTimeMillis() - lastScanTime
        return currentScanResults.isNotEmpty() && age < maxAge
    }

}
