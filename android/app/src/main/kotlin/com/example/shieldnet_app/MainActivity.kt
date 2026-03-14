package com.example.shieldnet_app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import android.content.Context
import android.content.BroadcastReceiver
import android.content.IntentFilter
import android.app.NotificationManager
import android.app.NotificationChannel
import android.app.ActivityManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val bubbleChannel = "shieldnet_bubble"
    private val linkScannerChannel = "com.example.shieldnet_app/link_scanner"
    private val dangerousLinksChannel = "shieldnet_dangerous_links"
    private val linkInterceptorChannel = "shieldnet_link_interceptor"
    private var bubbleMethodChannel: MethodChannel? = null
    private var linkScannerMethodChannel: MethodChannel? = null
    private var dangerousLinksMethodChannel: MethodChannel? = null
    private var linkInterceptorMethodChannel: MethodChannel? = null
    private lateinit var dangerousLinkDatabase: DangerousLinkDatabase

    // Broadcast receiver for text scan events
    private val textScanReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                "com.example.shieldnet_app.TEXT_SCANNED" -> {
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
                "com.example.shieldnet_app.LINKS_SCANNED" -> {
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
                "com.example.shieldnet_app.NO_LINKS_FOUND" -> {
                    android.util.Log.d("MainActivity", "📥 No links found broadcast")
                    try {
                        linkScannerMethodChannel?.invokeMethod("onNoLinksFound", null)
                        android.util.Log.d("MainActivity", "✅ No links notification sent to Flutter")
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error invoking no links method: ${e.message}", e)
                    }
                }
                "com.example.shieldnet_app.SHOW_LINKS_DETAILS" -> {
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
                    addAction("com.example.shieldnet_app.TEXT_SCANNED")
                    addAction("com.example.shieldnet_app.LINKS_SCANNED")
                    addAction("com.example.shieldnet_app.NO_LINKS_FOUND")
                    addAction("com.example.shieldnet_app.SHOW_LINKS_DETAILS")
                },
                Context.RECEIVER_EXPORTED
            )
        } else {
            registerReceiver(
                textScanReceiver,
                IntentFilter().apply {
                    addAction("com.example.shieldnet_app.TEXT_SCANNED")
                    addAction("com.example.shieldnet_app.LINKS_SCANNED")
                    addAction("com.example.shieldnet_app.NO_LINKS_FOUND")
                    addAction("com.example.shieldnet_app.SHOW_LINKS_DETAILS")
                }
            )
        }
        android.util.Log.d("MainActivity", "✅ Text scan receiver registered")

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.example.shieldnet_app/app_monitor")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setProtectedApps" -> {
                        val apps = call.argument<List<String>>("apps") ?: emptyList()
                        android.util.Log.d("MainActivity", "📥 Received protected apps from Flutter: $apps")

                        val pref = getSharedPreferences("com.example.shieldnet_app", MODE_PRIVATE)
                        pref.edit().putStringSet("protectedApps", apps.toSet()).apply()

                        val intent = Intent("com.example.shieldnet_app.PROTECTED_APPS_UPDATED")
                        intent.putStringArrayListExtra("apps", ArrayList(apps))
                        sendBroadcast(intent)

                        android.util.Log.d("MainActivity", "✅ Saved protected apps to SharedPreferences: $apps")
                        android.util.Log.d("MainActivity", "📤 Broadcast sent: PROTECTED_APPS_UPDATED")
                        result.success(null)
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
                "hasAccessibilityPermission" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "requestOverlayPermission" -> {
                    requestOverlayPermission()
                    result.success(null)
                }
                "requestAccessibilityPermission" -> {
                    requestAccessibilityPermission()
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
                "scanContentAndLinks" -> {
                    // NEW METHOD: Scan screen for both content and links
                    try {
                        val linkScanManager = LinkScanManager(this)
                        val scanResult = linkScanManager.scanContentAndLinks()
                        android.util.Log.d("MainActivity", "✅ Combined scan completed for Flutter")
                        result.success(scanResult)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error in combined scan: ${e.message}", e)
                        result.success(mapOf(
                            "success" to false,
                            "error" to e.message,
                            "urls" to emptyList<String>(),
                            "content" to ""
                        ))
                    }
                }
                "scanScreenForUrls" -> {
                    // NEW METHOD: Scan screen for URLs only (no API checking)
                    try {
                        val linkScanManager = LinkScanManager(this)
                        val urls = linkScanManager.scanScreenForUrlsOnly()
                        android.util.Log.d("MainActivity", "✅ Scanned ${urls.size} URLs for Flutter")
                        result.success(urls)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error scanning URLs: ${e.message}", e)
                        result.success(emptyList<String>())
                    }
                }
                "performQuickScan" -> {
                    // DEPRECATED: Keep for backward compatibility
                    android.util.Log.w("MainActivity", "⚠️ performQuickScan is deprecated, use scanScreenForUrls instead")
                    try {
                        val linkScanManager = LinkScanManager(this)
                        val urls = linkScanManager.scanScreenForUrlsOnly()
                        
                        // Return in old format for compatibility
                        val scanResult = mapOf(
                            "hasThreats" to false, // Flutter will determine this
                            "threatCount" to 0,
                            "scannedUrlCount" to urls.size,
                            "urls" to urls
                        )
                        result.success(scanResult)
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error in performQuickScan: ${e.message}", e)
                        result.success(null)
                    }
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
                        val broadcastIntent = Intent("com.example.shieldnet_app.SHOW_SCAN_RESULT")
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
                "isAppMonitoringAvailable" -> {
                    result.success(isUnifiedAccessibilityServiceEnabled())
                }
                "getCurrentForegroundApp" -> {
                    // This would require additional implementation
                    result.success(null)
                }
                "isProtectedApp" -> {
                    val packageName = call.argument<String>("packageName") ?: ""
                    val protectedApps = getSharedPreferences("com.example.shieldnet_app", MODE_PRIVATE)
                        .getStringSet("protectedApps", emptySet()) ?: emptySet()
                    result.success(protectedApps.contains(packageName))
                }
                "enableBrowserMonitoring" -> {
                    // Browser monitoring is part of UnifiedAccessibilityService
                    result.success(isUnifiedAccessibilityServiceEnabled())
                }
                "disableBrowserMonitoring" -> {
                    // Browser monitoring is part of UnifiedAccessibilityService
                    result.success(true)
                }
                "isAccessibilityServiceEnabled" -> {
                    result.success(isUnifiedAccessibilityServiceEnabled())
                }
                else -> result.notImplemented()
            }
        }

        // Link Scanner control
        linkScannerMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, linkScannerChannel)
        android.util.Log.d("MainActivity", "✅ Link Scanner method channel created")

        linkScannerMethodChannel?.setMethodCallHandler { call, result ->
            android.util.Log.d("MainActivity", "📱 Link Scanner method call: ${call.method}")

            when (call.method) {
                "hasAccessibilityPermission" -> {
                    result.success(isLinkScannerServiceEnabled())
                }
                "requestAccessibilityPermission" -> {
                    requestAccessibilityPermission()
                    result.success(null)
                }
                "enableLinkScanning" -> {
                    enableLinkScanning()
                    result.success(null)
                }
                "disableLinkScanning" -> {
                    disableLinkScanning()
                    result.success(null)
                }
                "isLinkScanningActive" -> {
                    result.success(isLinkScannerServiceEnabled())
                }
                "scanUrl" -> {
                    val url = call.argument<String>("url") ?: ""
                    val scanResult = mockScanUrl(url)
                    result.success(scanResult)
                }
                else -> result.notImplemented()
            }
        }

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

        // Link Interceptor control
        linkInterceptorMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, linkInterceptorChannel)
        android.util.Log.d("MainActivity", "✅ Link Interceptor method channel created")

        linkInterceptorMethodChannel?.setMethodCallHandler { call, result ->
            android.util.Log.d("MainActivity", "📱 Link Interceptor method call: ${call.method}")

            when (call.method) {
                "isLinkInterceptorEnabled" -> {
                    result.success(isUnifiedAccessibilityServiceEnabled())
                }
                "requestAccessibilityPermission" -> {
                    requestAccessibilityPermission()
                    result.success(null)
                }
                "enableLinkInterceptor" -> {
                    enableLinkInterceptor()
                    result.success(null)
                }
                "disableLinkInterceptor" -> {
                    disableLinkInterceptor()
                    result.success(null)
                }
                "testLinkInterceptor" -> {
                    try {
                        val testUrl = call.argument<String>("url") ?: "http://phishing-bank-site.tk"
                        android.util.Log.d("MainActivity", "🧪 Testing LinkInterceptor with URL: $testUrl")
                        
                        // Kiểm tra service có chạy không
                        val unifiedService = UnifiedAccessibilityService.getInstance()
                        if (unifiedService != null) {
                            android.util.Log.d("MainActivity", "✅ UnifiedAccessibilityService is running")
                            // Service giờ chỉ log CLICKED_URL khi người dùng click/nhấn giữ vào link
                            result.success(mapOf(
                                "serviceRunning" to true,
                                "message" to "Service is running. Click/long-press a link to see CLICKED_URL logs.",
                                "testUrl" to testUrl
                            ))
                        } else {
                            android.util.Log.w("MainActivity", "❌ UnifiedAccessibilityService is NOT running")
                            result.success(mapOf(
                                "serviceRunning" to false,
                                "message" to "Service not running"
                            ))
                        }
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error testing LinkInterceptor: ${e.message}", e)
                        result.error("TEST_ERROR", e.message, null)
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

    private fun requestAccessibilityPermission() {
        // Open Accessibility Settings for user to enable our service
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        startActivity(intent)
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val accessibilityManager = getSystemService(Context.ACCESSIBILITY_SERVICE) as AccessibilityManager
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        )

        // Debug logging for accessibility service detection
        android.util.Log.d("MainActivity", "========== ACCESSIBILITY CHECK ==========")
        android.util.Log.d("MainActivity", "Package name: $packageName")
        android.util.Log.d("MainActivity", "Enabled services raw: '$enabledServices'")

        if (enabledServices.isNullOrEmpty()) {
            android.util.Log.d("MainActivity", "❌ No accessibility services enabled")
            return false
        }

        // Check for our service in both possible naming formats
        val serviceName1 = "${packageName}/.UnifiedAccessibilityService"
        val serviceName2 = "${packageName}/${packageName}.UnifiedAccessibilityService"

        android.util.Log.d("MainActivity", "Looking for format 1: '$serviceName1'")
        android.util.Log.d("MainActivity", "Looking for format 2: '$serviceName2'")

        // Split and check each service
        val servicesList = enabledServices.split(":")
        servicesList.forEachIndexed { index, service ->
            android.util.Log.d("MainActivity", "Service [$index]: '$service'")
        }

        // Check if our service is in the enabled services list (support both formats)
        val isEnabled = servicesList.any {
            val trimmed = it.trim()
            val matches = trimmed == serviceName1 || trimmed == serviceName2
            if (matches) {
                android.util.Log.d("MainActivity", "✅ MATCH FOUND: '$trimmed'")
            }
            matches
        }

        android.util.Log.d("MainActivity", "Final result: $isEnabled")
        android.util.Log.d("MainActivity", "=========================================")
        return isEnabled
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

    // Link Scanner methods - sử dụng UnifiedAccessibilityService thay vì LinkScannerAccessibilityService
    private fun isLinkScannerServiceEnabled(): Boolean {
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        )

        if (enabledServices.isNullOrEmpty()) {
            return false
        }

        val serviceName1 = "${packageName}/.UnifiedAccessibilityService"
        val serviceName2 = "${packageName}/${packageName}.UnifiedAccessibilityService"

        return enabledServices.split(":").any {
            val trimmed = it.trim()
            trimmed == serviceName1 || trimmed == serviceName2
        }
    }

    private fun enableLinkScanning() {
        // Check if overlay permission is granted
        if (!Settings.canDrawOverlays(this)) {
            android.util.Log.w("MainActivity", "⚠️ Overlay permission not granted, requesting...")
            requestOverlayPermission()
            return
        }
        
        val prefs = getSharedPreferences("link_scanner_prefs", MODE_PRIVATE)
        prefs.edit().putBoolean("enabled", true).apply()
        android.util.Log.d("MainActivity", "✅ Link scanning enabled")
    }

    private fun disableLinkScanning() {
        val prefs = getSharedPreferences("link_scanner_prefs", MODE_PRIVATE)
        prefs.edit().putBoolean("enabled", false).apply()
        android.util.Log.d("MainActivity", "✅ Link scanning disabled")
    }

    private fun mockScanUrl(url: String): Map<String, Any> {
        // Mock scan logic
        val status: String
        val threats: List<String>

        when {
            url.contains("clubvegaming.com") -> {
                status = "dangerous"
                threats = listOf("Phishing site", "Fake domain")
            }
            url.contains("promo") || url.contains("free") || url.contains("win") -> {
                status = "warning"
                threats = listOf("Suspicious content")
            }
            url.contains(".tk") || url.contains(".ml") || url.contains(".ga") -> {
                status = "dangerous"
                threats = listOf("High-risk domain")
            }
            else -> {
                status = "safe"
                threats = emptyList()
            }
        }

        return mapOf(
            "url" to url,
            "title" to "",
            "description" to "",
            "status" to status,
            "threats" to threats
        )
    }

    // Unified Accessibility Service methods
    private fun isUnifiedAccessibilityServiceEnabled(): Boolean {
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        )

        if (enabledServices.isNullOrEmpty()) {
            return false
        }

        val serviceName1 = "${packageName}/.UnifiedAccessibilityService"
        val serviceName2 = "${packageName}/${packageName}.UnifiedAccessibilityService"

        return enabledServices.split(":").any {
            val trimmed = it.trim()
            trimmed == serviceName1 || trimmed == serviceName2
        }
    }

    private fun enableLinkInterceptor() {
        val prefs = getSharedPreferences("link_interceptor_prefs", MODE_PRIVATE)
        prefs.edit().putBoolean("enabled", true).apply()
        android.util.Log.d("MainActivity", "✅ Link interceptor enabled")
    }

    private fun disableLinkInterceptor() {
        val prefs = getSharedPreferences("link_interceptor_prefs", MODE_PRIVATE)
        prefs.edit().putBoolean("enabled", false).apply()
        android.util.Log.d("MainActivity", "✅ Link interceptor disabled")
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
