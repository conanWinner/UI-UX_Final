package com.example.shieldnet_app

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import java.util.regex.Pattern

/**
 * Unified AccessibilityService combining:
 * 1. App switching detection (from AppSwitchAccessibilityService)
 * 2. Link interception (from LinkInterceptorService)
 */
class UnifiedAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "UnifiedAccessibility"
        private var instance: UnifiedAccessibilityService? = null
        private var onPackageChangeListener: ((String) -> Unit)? = null

        fun getInstance(): UnifiedAccessibilityService? = instance

        fun getCurrentPackage(): String? {
            return instance?.currentPackage
        }

        /**
         * Register listener for app change notifications
         */
        fun setOnPackageChangeListener(listener: (String) -> Unit) {
            onPackageChangeListener = listener
        }

        fun clearOnPackageChangeListener() {
            onPackageChangeListener = null
        }

        /**
         * Request to scan text from current screen
         */
        fun requestTextScan() {
            android.util.Log.d(TAG, "📝 Text scan requested - feature disabled")
            // Feature disabled - ScreenTextScanner removed
        }

        /**
         * Request to scan all links from current screen
         */
        fun requestLinksScan() {
            android.util.Log.d(TAG, "🔗 Links scan requested - feature disabled")
            // Feature disabled - ScreenTextScanner removed
        }
    }

    private var currentPackage: String? = null
    
    // URL patterns for link detection
    private val fullUrlPattern = Pattern.compile(
        "https?://[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}(?:/[^\\s]*)?",
        Pattern.CASE_INSENSITIVE
    )
    private val wwwPattern = Pattern.compile(
        "www\\.[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}(?:/[^\\s]*)?",
        Pattern.CASE_INSENSITIVE
    )
    private val domainPattern = Pattern.compile(
        "(?<![@\\w])[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\\.[a-zA-Z]{2,}(?:/[^\\s]*)?",
        Pattern.CASE_INSENSITIVE
    )
    
    /**
     * Get current app package name
     */
    fun getCurrentAppPackage(): String {
        return currentPackage ?: ""
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        android.util.Log.w(TAG, "✅ UnifiedAccessibilityService created")
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        
        // Configure accessibility service with combined functionality
        val info = AccessibilityServiceInfo().apply {
            // Combined event types for both app switching and link detection
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or 
                        AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED or
                        AccessibilityEvent.TYPE_WINDOWS_CHANGED or
                        AccessibilityEvent.TYPE_VIEW_FOCUSED or
                        AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED or
                        AccessibilityEvent.TYPE_VIEW_CLICKED or 
                        AccessibilityEvent.TYPE_VIEW_LONG_CLICKED or
                        AccessibilityEvent.TYPE_VIEW_SELECTED
                        
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            
            flags = AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS or
                   AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS or
                   AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS
                   
            notificationTimeout = 50 // Reduce timeout for faster detection
            
            // IMPORTANT: Don't set packageNames to listen to ALL apps for app switching detection
            // packageNames = null means listen to all apps
        }
        setServiceInfo(info)
        
        android.util.Log.d(TAG, "✅ UnifiedAccessibilityService CONNECTED - ready for app detection & link interception!")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        
        try {
            val packageName = event.packageName?.toString()
            
            when (event.eventType) {
                // App switching events - listen to ALL apps
                AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED,
                AccessibilityEvent.TYPE_WINDOWS_CHANGED,
                AccessibilityEvent.TYPE_VIEW_FOCUSED,
                AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED -> {
                    handleAppChange(event)
                }
                AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> {
                    // Only handle content changes for current package to avoid spam
                    if (packageName == currentPackage) {
                        handleAppChange(event)
                    }
                }
                // Link interception events - only for specific apps
                AccessibilityEvent.TYPE_VIEW_CLICKED -> {
                    if (shouldInterceptLinksForApp(packageName)) {
                        handleUserClick(event, "CLICK")
                    }
                }
                AccessibilityEvent.TYPE_VIEW_LONG_CLICKED -> {
                    if (shouldInterceptLinksForApp(packageName)) {
                        handleUserClick(event, "LONG_CLICK")
                    }
                }
                AccessibilityEvent.TYPE_VIEW_SELECTED -> {
                    if (shouldInterceptLinksForApp(packageName)) {
                        handleUserClick(event, "SELECT")
                    }
                }
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error handling accessibility event: ${e.message}", e)
        }
    }

    /**
     * Check if we should intercept links for this app
     */
    private fun shouldInterceptLinksForApp(packageName: String?): Boolean {
        if (packageName == null) return false
        
        val linkInterceptionApps = setOf(
            "com.android.chrome",
            "com.google.android.apps.messaging", 
            "com.whatsapp",
            "com.zing.zalo",
            "com.facebook.katana",
            "com.instagram.android",
            "com.telegram.messenger",
            "com.viber.voip",
            "com.tencent.mm",
            "com.facebook.orca",
            "com.discord",
            "com.google.android.gm",
            "com.opera.browser",
            "com.mozilla.firefox",
            "com.samsung.android.app.sbrowser",
            "com.android.browser",
            "com.UCMobile.intl",
            "com.brave.browser",
            "com.microsoft.emmx",
            "com.duckduckgo.mobile.android",
            "com.vnpay.wallet",
            "com.momo.platform",
            "com.tpb.mb.gprsandroid",
            "com.vnpay.tpbank",
            "com.techcombank.bb.app",
            "com.vietcombank.mobile",
            "com.bidv.smartbanking",
            "com.agribank.mbanking",
            "com.sacombank.mbanking",
            "com.msb.mbanking",
            "com.acb.mbanking",
            "com.vietinbank.ipay",
            "com.tiki.android",
            "com.shopee.vn",
            "com.lazada.android",
            "com.sendo.consumer",
            "com.fado.android",
            "com.foody.vn",
            "com.grabtaxi.passenger",
            "com.gojek.app",
            "com.be.bedriver",
            "com.vinid.android",
            "com.vnpay.vnpaymerchant"
        )
        
        return linkInterceptionApps.contains(packageName)
    }

    // ========== APP SWITCHING FUNCTIONALITY ==========
    
    private fun handleAppChange(event: AccessibilityEvent) {
        val packageName = event.packageName?.toString()
        
        if (packageName.isNullOrEmpty()) return
        
        // Filter out system packages and temporary overlays
        if (isSystemOrTemporaryPackage(packageName)) {
            android.util.Log.v(TAG, "🔇 Ignoring system/temporary package: $packageName")
            return
        }
        
        android.util.Log.d(TAG, "📱 App event: $packageName (event: ${event.eventType}, current: $currentPackage)")
        
        // Always notify for app activity to ensure bubble visibility
        val isNewApp = packageName != currentPackage
        
        if (isNewApp) {
            android.util.Log.d(TAG, "🔄 App switched to: $packageName")
            currentPackage = packageName
        } else {
            android.util.Log.d(TAG, "🔄 App activity detected (resume?): $packageName")
        }
        
        // Always notify listener for any app activity
        onPackageChangeListener?.invoke(packageName)
        
        // Fallback: broadcast for backwards compatibility
        if (isNewApp) {
            notifyAppSwitch(packageName)
        }
    }

    /**
     * Check if package is a system package or temporary overlay
     */
    private fun isSystemOrTemporaryPackage(packageName: String): Boolean {
        // System UI packages
        if (packageName.startsWith("com.android.systemui")) return true
        if (packageName.startsWith("com.android.launcher")) return true
        if (packageName.startsWith("com.android.keyguard")) return true
        
        // Input methods (keyboard)
        if (packageName.startsWith("com.android.inputmethod")) return true
        if (packageName.contains("keyboard")) return true
        if (packageName == "com.google.android.inputmethod.latin") return true
        if (packageName == "com.sec.android.inputmethod") return true
        
        // Notifications and system overlays
        if (packageName.contains("notification")) return true
        if (packageName.startsWith("android")) return true
        if (packageName == "com.android.systemui") return true
        if (packageName == "com.android.settings") return true
        
        // Recent apps, screenshot overlay, etc.
        if (packageName.contains("recents")) return true
        if (packageName.contains("screenshot")) return true
        if (packageName.contains("quicksettings")) return true
        
        return false
    }

    /**
     * Notify FloatingBubbleService about app switch
     */
    private fun notifyAppSwitch(packageName: String) {
        try {
            val intent = Intent("com.example.shieldnet_app.APP_SWITCHED")
            intent.setPackage(packageName(this))
            intent.putExtra("package", packageName)
            sendBroadcast(intent)
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error notifying app switch: ${e.message}")
        }
    }

    // ========== LINK INTERCEPTION FUNCTIONALITY ==========
    
    private fun handleUserClick(event: AccessibilityEvent, kind: String) {
        // Only log when URLs are extracted
        val urls = mutableSetOf<String>()

        // 1) From event text/desc
        val eventText = event.text?.joinToString(" ") ?: ""
        urls.addAll(extractUrlsFromText(eventText))
        urls.addAll(extractUrlsFromText(event.contentDescription?.toString() ?: ""))

        // 2) From clicked node + ancestors/siblings
        val source = event.source
        if (source != null) {
            urls.addAll(extractUrlsFromNode(source))
            urls.addAll(extractUrlsFromAncestorsAndSiblings(source))
            source.recycle()
        }

        if (urls.isNotEmpty()) {
            urls.forEach { url ->
                android.util.Log.w(TAG, "CLICKED_URL [$kind] (${event.packageName}): $url")
            }
        }
    }

    private fun extractUrlsFromText(text: String): List<String> {
        if (text.isBlank()) return emptyList()
        val urls = mutableSetOf<String>()
        listOf(fullUrlPattern, wwwPattern, domainPattern).forEach { pattern ->
            val matcher = pattern.matcher(text)
            while (matcher.find()) {
                val url = matcher.group().trim()
                if (url.isNotBlank()) urls.add(url)
            }
        }
        return urls.toList()
    }

    private fun extractUrlsFromNode(node: AccessibilityNodeInfo): List<String> {
        val urls = mutableSetOf<String>()
        node.text?.toString()?.let { urls.addAll(extractUrlsFromText(it)) }
        node.contentDescription?.toString()?.let { urls.addAll(extractUrlsFromText(it)) }
        
        // Traverse children to catch text of bubble/link labels
        val childCount = minOf(node.childCount, 50)
        for (i in 0 until childCount) {
            node.getChild(i)?.let { child ->
                urls.addAll(extractUrlsFromNode(child))
                child.recycle()
            }
        }
        return urls.toList()
    }

    private fun extractUrlsFromAncestorsAndSiblings(node: AccessibilityNodeInfo): List<String> {
        val urls = mutableSetOf<String>()
        var current: AccessibilityNodeInfo? = node.parent
        var level = 0
        
        while (current != null && level < 6) {
            current.text?.toString()?.let { urls.addAll(extractUrlsFromText(it)) }
            current.contentDescription?.toString()?.let { urls.addAll(extractUrlsFromText(it)) }
            
            val childCount = minOf(current.childCount, 50)
            for (i in 0 until childCount) {
                current.getChild(i)?.let { child ->
                    child.text?.toString()?.let { urls.addAll(extractUrlsFromText(it)) }
                    child.contentDescription?.toString()?.let { urls.addAll(extractUrlsFromText(it)) }
                }
            }
            current = current.parent
            level++
        }
        return urls.toList()
    }

    // ========== COMMON FUNCTIONALITY ==========

    override fun onInterrupt() {
        android.util.Log.d(TAG, "⚠️ UnifiedAccessibilityService interrupted")
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
        android.util.Log.d(TAG, "❌ UnifiedAccessibilityService destroyed")
    }

    private fun packageName(context: android.content.Context): String {
        return context.packageName
    }
}