package com.vku.shieldnet

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.provider.Settings
import android.content.Context
import android.content.BroadcastReceiver
import android.content.IntentFilter
import android.app.NotificationManager
import android.app.NotificationChannel
import android.app.ActivityManager
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.ProgressBar
import android.widget.TextView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val bubbleChannel = "shieldnet_bubble"
    private val linkScannerChannel = "com.vku.shieldnet/link_scanner"
    private val REQ_NOTIFICATION_PERMISSION = 1002
    private val dangerousLinksChannel = "shieldnet_dangerous_links"
    private val linkInterceptorChannel = "shieldnet_link_interceptor"
    private var bubbleMethodChannel: MethodChannel? = null
    private var linkScannerMethodChannel: MethodChannel? = null
    private var dangerousLinksMethodChannel: MethodChannel? = null
    private var linkInterceptorMethodChannel: MethodChannel? = null
    private lateinit var dangerousLinkDatabase: DangerousLinkDatabase

    // OCR / MediaProjection
    private val REQ_MEDIA_PROJECTION = 1001
    private val ocrProcessor by lazy { OcrProcessor() }
    private var currentBitmap: Bitmap? = null
    private var pendingOcrResult: MethodChannel.Result? = null



    // Broadcast receiver for text scan events
    private val textScanReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                "com.vku.shieldnet.TEXT_SCANNED" -> {
                    val text = intent.getStringExtra("text")
                    android.util.Log.d("MainActivity", "📥 TEXT_SCANNED received, channel null? ${bubbleMethodChannel == null}")

                    if (!text.isNullOrBlank()) {
                        runOnUiThread {
                            android.util.Log.d("MainActivity", "🔄 Invoking onTextScanned on Flutter...")
                            bubbleMethodChannel?.invokeMethod(
                                "onTextScanned", text,
                                object : MethodChannel.Result {
                                    override fun success(result: Any?) {
                                        android.util.Log.d("MainActivity", "✅ Flutter onTextScanned completed")
                                    }
                                    override fun error(code: String, msg: String?, details: Any?) {
                                        android.util.Log.e("MainActivity", "❌ Flutter onTextScanned error: $code - $msg")
                                    }
                                    override fun notImplemented() {
                                        android.util.Log.w("MainActivity", "⚠️ Flutter onTextScanned not implemented")
                                    }
                                }
                            )
                        }
                    }
                }
                "com.vku.shieldnet.LINKS_SCANNED" -> {
                    val linksJson = intent.getStringExtra("links")
                    android.util.Log.d("MainActivity", "📥 Received links scan broadcast: $linksJson")

                    if (!linksJson.isNullOrBlank()) {
                        try {
                            linkScannerMethodChannel?.invokeMethod("onLinksScanned", linksJson)
                            android.util.Log.d("MainActivity", "✅ Links forwarded to Flutter")
                        } catch (e: Exception) {
                            android.util.Log.e("MainActivity", "❌ Error invoking links method: ${e.message}", e)
                        }
                    }
                }
                "com.vku.shieldnet.NO_LINKS_FOUND" -> {
                    android.util.Log.d("MainActivity", "📥 No links found broadcast")
                    try {
                        linkScannerMethodChannel?.invokeMethod("onNoLinksFound", null)
                        android.util.Log.d("MainActivity", "✅ No links notification sent to Flutter")
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error invoking no links method: ${e.message}", e)
                    }
                }
                "com.vku.shieldnet.SHOW_LINKS_DETAILS" -> {
                    android.util.Log.d("MainActivity", "📥 Show links details broadcast")
                    try {
                        linkScannerMethodChannel?.invokeMethod("showLinksDetails", null)
                        android.util.Log.d("MainActivity", "✅ Show links details sent to Flutter")
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error invoking show details method: ${e.message}", e)
                    }
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize dangerous links database
        dangerousLinkDatabase = DangerousLinkDatabase(this)

        // Create notification channel for Android 8+
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "scan_channel",
                "Scan Notifications",
                NotificationManager.IMPORTANCE_HIGH
            )
            channel.description = "Notifications for text scanning"
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager?.createNotificationChannel(channel)
            android.util.Log.d("MainActivity", "✅ Notification channel created")
        }

        // Register broadcast receiver
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            registerReceiver(
                textScanReceiver,
                IntentFilter().apply {
                    addAction("com.vku.shieldnet.TEXT_SCANNED")
                    addAction("com.vku.shieldnet.LINKS_SCANNED")
                    addAction("com.vku.shieldnet.NO_LINKS_FOUND")
                    addAction("com.vku.shieldnet.SHOW_LINKS_DETAILS")
                },
                Context.RECEIVER_EXPORTED
            )
        } else {
            registerReceiver(
                textScanReceiver,
                IntentFilter().apply {
                    addAction("com.vku.shieldnet.TEXT_SCANNED")
                    addAction("com.vku.shieldnet.LINKS_SCANNED")
                    addAction("com.vku.shieldnet.NO_LINKS_FOUND")
                    addAction("com.vku.shieldnet.SHOW_LINKS_DETAILS")
                }
            )
        }
        android.util.Log.d("MainActivity", "✅ Text scan receiver registered")

        // Register OCR scan request receiver (from FloatingBubbleService)
        val ocrFilter = IntentFilter("com.vku.shieldnet.START_OCR_SCAN")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(ocrScanRequestReceiver, ocrFilter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(ocrScanRequestReceiver, ocrFilter)
        }
        android.util.Log.d("MainActivity", "✅ OCR scan request receiver registered")

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.vku.shieldnet/app_monitor")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setProtectedApps" -> {
                        val apps = call.argument<List<String>>("apps") ?: emptyList()
                        android.util.Log.d("MainActivity", "📥 Received protected apps from Flutter: $apps")

                        val pref = getSharedPreferences("com.vku.shieldnet", MODE_PRIVATE)
                        pref.edit().putStringSet("protectedApps", apps.toSet()).apply()

                        val intent = Intent("com.vku.shieldnet.PROTECTED_APPS_UPDATED")
                        intent.putStringArrayListExtra("apps", ArrayList(apps))
                        sendBroadcast(intent)

                        android.util.Log.d("MainActivity", "✅ Saved protected apps to SharedPreferences: $apps")
                        android.util.Log.d("MainActivity", "📤 Broadcast sent: PROTECTED_APPS_UPDATED")
                        result.success(null)
                    }
                    "getInstalledApps" -> {
                        // No special permission needed — PackageManager is public API
                        Thread {
                            try {
                                val pm = packageManager
                                val launchIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
                                val activities = pm.queryIntentActivities(launchIntent, 0)

                                val apps = activities
                                    .filter { it.activityInfo.packageName != packageName } // exclude ShieldNet itself
                                    .map { info ->
                                        val appInfo = info.activityInfo.applicationInfo
                                        val icon = try {
                                            val drawable = pm.getApplicationIcon(appInfo.packageName)
                                            val bmp = android.graphics.Bitmap.createBitmap(
                                                drawable.intrinsicWidth.coerceAtLeast(1),
                                                drawable.intrinsicHeight.coerceAtLeast(1),
                                                android.graphics.Bitmap.Config.ARGB_8888
                                            )
                                            val canvas = android.graphics.Canvas(bmp)
                                            drawable.setBounds(0, 0, canvas.width, canvas.height)
                                            drawable.draw(canvas)
                                            val stream = java.io.ByteArrayOutputStream()
                                            bmp.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, stream)
                                            bmp.recycle()
                                            stream.toByteArray()
                                        } catch (e: Exception) { null }

                                        mapOf(
                                            "appName" to (pm.getApplicationLabel(appInfo).toString()),
                                            "packageName" to appInfo.packageName,
                                            "icon" to icon
                                        )
                                    }
                                    .sortedBy { it["appName"] as String }

                                runOnUiThread { result.success(apps) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("ERROR", e.message, null) }
                            }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }

        // Bubble control
        bubbleMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, bubbleChannel)
        android.util.Log.d("MainActivity", "✅ Bubble method channel created")

        bubbleMethodChannel?.setMethodCallHandler { call, result ->
            android.util.Log.d("MainActivity", "📱 Received method call from Flutter: ${call.method}")

            when (call.method) {
                "hasOverlayPermission" -> {
                    result.success(Settings.canDrawOverlays(this))
                }
                "hasUsageStatsPermission" -> {
                    result.success(isUsageStatsPermissionGranted())
                }
                "hasNotificationPermission" -> {
                    val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) ==
                            android.content.pm.PackageManager.PERMISSION_GRANTED
                    } else {
                        true // Android < 13: notifications always allowed
                    }
                    result.success(granted)
                }
                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        requestPermissions(
                            arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                            REQ_NOTIFICATION_PERMISSION
                        )
                    }
                    result.success(null)
                }
                "openAppNotificationSettings" -> {
                    val intent = Intent().apply {
                        action = Settings.ACTION_APP_NOTIFICATION_SETTINGS
                        putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    }
                    startActivity(intent)
                    result.success(null)
                }
                "openAppSettings" -> {
                    val intent = Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.parse("package:$packageName")
                    )
                    startActivity(intent)
                    result.success(null)
                }
                "openOverlaySettings" -> {
                    // Điều hướng thẳng đến trang "Hiển thị trên ứng dụng khác" của app
                    val intent = Intent(
                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:$packageName")
                    )
                    startActivity(intent)
                    result.success(null)
                }
                "openUsageAccessSettings" -> {
                    // Điều hướng thẳng đến trang "Quyền truy cập dữ liệu sử dụng"
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                    // Android 10+ hỗ trợ deep link thẳng vào app
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        intent.data = Uri.parse("package:$packageName")
                    }
                    startActivity(intent)
                    result.success(null)
                }
                "requestOverlayPermission" -> {
                    requestOverlayPermission()
                    result.success(null)
                }
                "requestUsageStatsPermission" -> {
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                    startActivity(intent)
                    result.success(null)
                }
                "startBubble" -> {
                    startBubbleService()
                    result.success(null)
                }
                "stopBubble" -> {
                    stopBubbleService()
                    result.success(null)
                }
                "isBubbleRunning" -> {
                    result.success(isBubbleServiceRunning())
                }
                "showScanResult" -> {
                    // Receive scan result from Flutter, forward to FloatingBubbleService via broadcast
                    // then call showScanDialog on Flutter via bubbleMethodChannel
                    val data = call.arguments as? Map<*, *>
                    android.util.Log.d("MainActivity", "📥 Received scan result from Flutter: $data")

                    if (data != null) {
                        val isSafe         = data["isSafe"] as? Boolean ?: true
                        val label          = data["label"] as? String ?: ""
                        val evidence       = ArrayList(data["evidence"] as? List<String> ?: emptyList())
                        val recommendation = ArrayList(data["recommendation"] as? List<String> ?: emptyList())
                        val textLabel      = data["textLabel"] as? String ?: ""
                        val textType       = (data["textType"] as? Int) ?: -1
                        val textModel      = data["textModel"] as? String ?: ""
                        val textScanned    = data["textScanned"] as? Boolean ?: false
                        val urlResultsJson = try {
                            val urlResults = data["urlResults"]
                            if (urlResults != null) org.json.JSONArray(urlResults as List<*>).toString() else ""
                        } catch (e: Exception) { "" }

                        // Broadcast to FloatingBubbleService to unlock bubble + dismiss notification + show popup
                        val broadcastIntent = Intent("com.vku.shieldnet.SHOW_SCAN_RESULT")
                        broadcastIntent.setPackage(packageName)
                        broadcastIntent.putExtra("isSafe", isSafe)
                        broadcastIntent.putExtra("label", label)
                        broadcastIntent.putExtra("evidence", evidence)
                        broadcastIntent.putExtra("recommendation", recommendation)
                        broadcastIntent.putExtra("textLabel", textLabel)
                        broadcastIntent.putExtra("textType", textType)
                        broadcastIntent.putExtra("textModel", textModel)
                        broadcastIntent.putExtra("textScanned", textScanned)
                        broadcastIntent.putExtra("urlResultsJson", urlResultsJson)
                        sendBroadcast(broadcastIntent)
                        android.util.Log.d("MainActivity", "✅ Broadcast sent to FloatingBubbleService")
                    }

                    result.success(null)
                }
                "moveToBackground" -> {
                    // Move MainActivity to background so user returns to their original app
                    android.util.Log.d("MainActivity", "📱 Moving MainActivity to background (no animation)...")
                    try {
                        moveTaskToBack(true)
                        // Suppress exit animation to prevent home screen flash
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            overrideActivityTransition(OVERRIDE_TRANSITION_CLOSE, 0, 0)
                        } else {
                            @Suppress("DEPRECATION")
                            overridePendingTransition(0, 0)
                        }
                        android.util.Log.d("MainActivity", "✅ MainActivity moved to background")
                        result.success(true)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error moving to background: ${e.message}", e)
                        result.error("MOVE_ERROR", e.message, null)
                    }
                }
                "initialize" -> {
                    // Initialize bubble system
                    try {
                        // Start the bubble service if not already running
                        if (!isBubbleServiceRunning()) {
                            startBubbleService()
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error initializing bubble: ${e.message}", e)
                        result.success(false)
                    }
                }
                "showBubble" -> {
                    // Show bubble - handled by FloatingBubbleService automatically based on protected apps
                    result.success(true)
                }
                "hideBubble" -> {
                    // Hide bubble - handled by FloatingBubbleService automatically
                    result.success(true)
                }
                "updatePosition" -> {
                    // Position updates handled by FloatingBubbleService internally
                    result.success(true)
                }
                "updateBubbleState" -> {
                    // State updates handled by FloatingBubbleService internally
                    result.success(true)
                }
                "getCurrentForegroundApp" -> {
                    result.success(null)
                }
                "isProtectedApp" -> {
                    val packageName = call.argument<String>("packageName") ?: ""
                    val protectedApps = getSharedPreferences("com.vku.shieldnet", MODE_PRIVATE)
                        .getStringSet("protectedApps", emptySet()) ?: emptySet()
                    result.success(protectedApps.contains(packageName))
                }
                "disableBrowserMonitoring" -> {
                    result.success(true)
                }
                "startOcrScan" -> {
                    try {
                        val projectionManager =
                            getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
                        pendingOcrResult = result
                        startActivityForResult(
                            projectionManager.createScreenCaptureIntent(),
                            REQ_MEDIA_PROJECTION
                        )
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ startOcrScan error: ${e.message}", e)
                        result.error("OCR_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // --- Other Setup ---

        // Dangerous Links Database control
        dangerousLinksMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, dangerousLinksChannel)
        android.util.Log.d("MainActivity", "✅ Dangerous Links method channel created")

        dangerousLinksMethodChannel?.setMethodCallHandler { call, result ->
            android.util.Log.d("MainActivity", "📱 Dangerous Links method call: ${call.method}")

            when (call.method) {
                "getDangerousLinksWithStats" -> {
                    try {
                        val dangerousLinks = dangerousLinkDatabase.getDangerousLinks()
                        val statistics = dangerousLinkDatabase.getStatistics()
                        
                        // Convert to maps for Flutter
                        val linksData = dangerousLinks.map { record ->
                            mapOf(
                                "id" to record.id,
                                "url" to record.url,
                                "context" to record.context,
                                "riskLevel" to record.riskLevel,
                                "detectedAt" to record.detectedAt,
                                "appPackage" to record.appPackage,
                                "reason" to record.reason
                            )
                        }
                        
                        val statsData = mapOf(
                            "totalDangerousLinks" to statistics.totalDangerousLinks,
                            "totalWarningLinks" to statistics.totalWarningLinks,
                            "totalScans" to statistics.totalScans,
                            "lastScanDate" to statistics.lastScanDate,
                            "topDangerousDomains" to statistics.topDangerousDomains
                        )
                        
                        val responseData = mapOf(
                            "links" to linksData,
                            "statistics" to statsData
                        )
                        
                        result.success(responseData)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error getting dangerous links: ${e.message}", e)
                        result.error("DATABASE_ERROR", e.message, null)
                    }
                }
                "deleteDangerousLink" -> {
                    try {
                        val linkId = call.argument<String>("linkId") ?: ""
                        dangerousLinkDatabase.deleteDangerousLink(linkId)
                        result.success(null)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error deleting dangerous link: ${e.message}", e)
                        result.error("DATABASE_ERROR", e.message, null)
                    }
                }
                "clearAllDangerousLinks" -> {
                    try {
                        dangerousLinkDatabase.clearAllDangerousLinks()
                        result.success(null)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error clearing dangerous links: ${e.message}", e)
                        result.error("DATABASE_ERROR", e.message, null)
                    }
                }
                "saveDemoLink" -> {
                    try {
                        val linkData = call.arguments as? Map<String, String> ?: mapOf()
                        val url = linkData["url"] ?: ""
                        val context = linkData["context"] ?: ""
                        val riskLevel = linkData["riskLevel"] ?: "dangerous"
                        val reason = linkData["reason"] ?: ""
                        
                        // Tạo mock LinkScanResult
                        val mockResult = LinkScanResult(
                            url = url,
                            context = context,
                            isSafe = false,
                            riskLevel = riskLevel
                        )
                        
                        // Lưu vào database
                        dangerousLinkDatabase.saveDangerousLinks(listOf(mockResult), "demo")
                        result.success(null)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error saving demo link: ${e.message}", e)
                        result.error("DATABASE_ERROR", e.message, null)
                    }
                }
                "saveScanResults" -> {
                    try {
                        // Method để lưu kết quả quét thực tế từ bubble
                        val resultsJson = call.argument<String>("results") ?: "[]"
                        val appPackage = call.argument<String>("appPackage") ?: ""
                        
                        android.util.Log.d("MainActivity", "💾 Saving scan results from bubble: $resultsJson")
                        
                        // Parse JSON và tạo LinkScanResult objects
                        val scanResults = parseScanResults(resultsJson)
                        
                        // Lưu vào database (chỉ link nguy hiểm)
                        dangerousLinkDatabase.saveDangerousLinks(scanResults, appPackage)
                        
                        android.util.Log.d("MainActivity", "✅ Saved ${scanResults.size} scan results to database")
                        result.success(null)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error saving scan results: ${e.message}", e)
                        result.error("DATABASE_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

    }

    override fun onDestroy() {
        super.onDestroy()
        try {
            unregisterReceiver(textScanReceiver)
        } catch (e: Exception) {
            // Receiver not registered
        }
        try {
            unregisterReceiver(ocrScanRequestReceiver)
        } catch (e: Exception) {
            // Receiver not registered
        }
        currentBitmap?.recycle()
        currentBitmap = null
    }

    // ── OCR / MediaProjection ────────────────────────────────────────────────

    /** Receives START_OCR_SCAN from FloatingBubbleService and triggers Flutter startOcrScan. */
    private val ocrScanRequestReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == "com.vku.shieldnet.START_OCR_SCAN") {
                android.util.Log.d("MainActivity", "📥 START_OCR_SCAN received — invoking Flutter startOcrScan")
                runOnUiThread {
                    bubbleMethodChannel?.invokeMethod("startOcrScan", null)
                }
            }
        }
    }

    override fun onResume() {
        super.onResume()
        android.util.Log.d("MainActivity", "📱 onResume() called")
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val action = intent.getStringExtra("action")
        android.util.Log.d("MainActivity", "📱 onNewIntent() action: $action")
    }

    @Suppress("OVERRIDE_DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == REQ_MEDIA_PROJECTION) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                android.util.Log.d("MainActivity", "✅ MediaProjection permission granted — delegating capture to service")
                // Send token to FloatingBubbleService so it captures while in background
                val captureIntent = Intent("com.vku.shieldnet.DO_SCREEN_CAPTURE")
                captureIntent.setPackage(packageName)
                captureIntent.putExtra("resultCode", resultCode)
                captureIntent.putExtra("data", data)
                sendBroadcast(captureIntent)
            } else {
                android.util.Log.w("MainActivity", "⚠️ MediaProjection permission denied")
                pendingOcrResult?.error("PERMISSION_DENIED", "MediaProjection permission denied", null)
                pendingOcrResult = null
                sendBroadcast(Intent("com.vku.shieldnet.SCREEN_CAPTURE_DENIED").setPackage(packageName))
            }
        }
    }

    private fun performCapture(resultCode: Int, data: Intent) {
        val captureIntent = Intent("com.vku.shieldnet.DO_SCREEN_CAPTURE")
        captureIntent.setPackage(packageName)
        captureIntent.putExtra("resultCode", resultCode)
        captureIntent.putExtra("data", data)
        sendBroadcast(captureIntent)
    }

    private fun requestOverlayPermission() {
        if (!Settings.canDrawOverlays(this)) {
            val intent = Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M)
                startActivity(intent)
        }
    }

    private fun startBubbleService() {
        if (Settings.canDrawOverlays(this)) {
            val intent = Intent(this, FloatingBubbleService::class.java)
            startService(intent)
        } else {
            requestOverlayPermission()
        }
    }

    private fun stopBubbleService() {
        val intent = Intent(this, FloatingBubbleService::class.java)
        stopService(intent)
    }

    private fun isBubbleServiceRunning(): Boolean {
        val manager = getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager
        @Suppress("DEPRECATION")
        for (service in manager.getRunningServices(Integer.MAX_VALUE)) {
            if (FloatingBubbleService::class.java.name == service.service.className) {
                android.util.Log.d("MainActivity", "✅ FloatingBubbleService is running")
                return true
            }
        }
        android.util.Log.d("MainActivity", "❌ FloatingBubbleService is NOT running")
        return false
    }

    // ==========================================
    // Unified Service Methods (UsageStats primarily)
    // ==========================================
    
    private fun isUsageStatsPermissionGranted(): Boolean {
        return try {
            val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as android.app.usage.UsageStatsManager
            val now = System.currentTimeMillis()
            val stats = usageStatsManager.queryUsageStats(
                android.app.usage.UsageStatsManager.INTERVAL_DAILY, now - 1000 * 60, now
            )
            stats != null && stats.isNotEmpty()
        } catch (e: Exception) {
            false
        }
    }

    private fun parseScanResults(resultsJson: String): List<LinkScanResult> {
        val results = mutableListOf<LinkScanResult>()
        
        try {
            val jsonArray = org.json.JSONArray(resultsJson)
            
            for (i in 0 until jsonArray.length()) {
                val jsonObject = jsonArray.getJSONObject(i)
                
                val url = jsonObject.optString("url", "")
                val context = jsonObject.optString("context", "")
                val isSafe = jsonObject.optBoolean("isSafe", true)
                val riskLevel = jsonObject.optString("riskLevel", "safe")
                
                // Chỉ lưu link không an toàn
                if (!isSafe && (riskLevel == "dangerous" || riskLevel == "warning")) {
                    val result = LinkScanResult(
                        url = url,
                        context = context,
                        isSafe = isSafe,
                        riskLevel = riskLevel
                    )
                    results.add(result)
                    android.util.Log.d("MainActivity", "📝 Parsed dangerous link: $url ($riskLevel)")
                }
            }
            
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "❌ Error parsing scan results JSON: ${e.message}", e)
        }
        
        return results
    }
}
