package com.example.shieldnet_app

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.view.accessibility.AccessibilityEvent

class AppSwitchAccessibilityService : AccessibilityService() {

    companion object {
        private var instance: AppSwitchAccessibilityService? = null
        private var onPackageChangeListener: ((String) -> Unit)? = null

        fun getInstance(): AppSwitchAccessibilityService? = instance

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
            android.util.Log.d("AppSwitch", "📝 Text scan requested - feature disabled")
            // Feature disabled - ScreenTextScanner removed
        }

        /**
         * Request to scan all links from current screen
         */
        fun requestLinksScan() {
            android.util.Log.d("AppSwitch", "🔗 Links scan requested - feature disabled")
            // Feature disabled - ScreenTextScanner removed
        }
    }

    private var currentPackage: String? = null
    // ScreenTextScanner removed - feature disabled
    
    /**
     * Get current app package name
     */
    fun getCurrentAppPackage(): String {
        return currentPackage ?: ""
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        // ScreenTextScanner removed - feature disabled
        
        // Configure accessibility service
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or 
                        AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED or
                        AccessibilityEvent.TYPE_WINDOWS_CHANGED or
                        AccessibilityEvent.TYPE_VIEW_FOCUSED or
                        AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS or
                   AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS or
                   AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS
            notificationTimeout = 50 // Reduce timeout for faster detection
        }
        setServiceInfo(info)
        
        android.util.Log.d("AppSwitch", "✅ AccessibilityService CONNECTED - ready for app detection & text scanning!")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        
        // Handle multiple event types for better app detection
        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED,
            AccessibilityEvent.TYPE_WINDOWS_CHANGED,
            AccessibilityEvent.TYPE_VIEW_FOCUSED,
            AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED -> {
                handleAppChange(event)
            }
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> {
                // Only handle content changes for current package to avoid spam
                val packageName = event.packageName?.toString()
                if (packageName == currentPackage) {
                    handleAppChange(event)
                }
            }
        }
    }

    private fun handleAppChange(event: AccessibilityEvent) {
        val packageName = event.packageName?.toString()
        
        if (packageName.isNullOrEmpty()) return
        
        // Filter out system packages and temporary overlays
        if (isSystemOrTemporaryPackage(packageName)) {
            android.util.Log.v("AppSwitch", "🔇 Ignoring system/temporary package: $packageName")
            return
        }
        
        android.util.Log.d("AppSwitch", "📱 App event: $packageName (event: ${event.eventType}, current: $currentPackage)")
        
        // Always notify for app activity to ensure bubble visibility
        // This handles both app switch and app resume scenarios
        val isNewApp = packageName != currentPackage
        
        if (isNewApp) {
            android.util.Log.d("AppSwitch", "🔄 App switched to: $packageName")
            currentPackage = packageName
        } else {
            android.util.Log.d("AppSwitch", "🔄 App activity detected (resume?): $packageName")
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
     * These should not trigger bubble hide
     */
    private fun isSystemOrTemporaryPackage(packageName: String): Boolean {
        // System UI packages
        if (packageName.startsWith("com.android.systemui")) return true
        if (packageName.startsWith("com.android.launcher")) return true
        if (packageName.startsWith("com.android.keyguard")) return true  // Lock screen
        
        // Input methods (keyboard)
        if (packageName.startsWith("com.android.inputmethod")) return true
        if (packageName.contains("keyboard")) return true
        if (packageName == "com.google.android.inputmethod.latin") return true
        if (packageName == "com.sec.android.inputmethod") return true  // Samsung keyboard
        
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

    override fun onInterrupt() {
        android.util.Log.d("AppSwitch", "⚠️ AccessibilityService interrupted")
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
        android.util.Log.d("AppSwitch", "❌ AccessibilityService destroyed")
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
            android.util.Log.e("AppSwitch", "❌ Error notifying app switch: ${e.message}")
        }
    }

    private fun packageName(context: android.content.Context): String {
        return context.packageName
    }
    // Scan methods removed - ScreenTextScanner feature disabled
}
