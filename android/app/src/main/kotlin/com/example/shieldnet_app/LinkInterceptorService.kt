package com.example.shieldnet_app

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Context
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import java.util.regex.Pattern

/**
 * AccessibilityService: chỉ log URL khi người dùng click/nhấn giữ vào link trên màn hình
 */
class LinkInterceptorService : AccessibilityService() {
    
    companion object {
        private const val TAG = "LinkInterceptor"
        private var instance: LinkInterceptorService? = null
        
        fun getInstance(): LinkInterceptorService? = instance
    }
 
    // Các pattern đơn giản để bắt URL khi click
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
    
    override fun onCreate() {
        super.onCreate()
        instance = this
        android.util.Log.w(TAG, "✅ LinkInterceptorService created (logging clicked URLs only)")
    }
    
    override fun onServiceConnected() {
        super.onServiceConnected()
        
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_VIEW_CLICKED or 
                        AccessibilityEvent.TYPE_VIEW_LONG_CLICKED or
                        AccessibilityEvent.TYPE_VIEW_SELECTED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS or
                   AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS or
                   AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS
            notificationTimeout = 50
            
            // Các app thường click link
            packageNames = arrayOf(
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
                "com.android.browser"
            )
        }
        
        serviceInfo = info
        android.util.Log.d(TAG, "✅ LinkInterceptorService connected (will log on click/long-press)")
    }
    
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        
        try {
            when (event.eventType) {
                AccessibilityEvent.TYPE_VIEW_CLICKED -> {
                    handleUserClick(event, "CLICK")
                }
                AccessibilityEvent.TYPE_VIEW_LONG_CLICKED -> {
                    handleUserClick(event, "LONG_CLICK")
                }
                AccessibilityEvent.TYPE_VIEW_SELECTED -> {
                    handleUserClick(event, "SELECT")
                }
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error handling accessibility event: ${e.message}", e)
        }
    }
    
    private fun handleUserClick(event: AccessibilityEvent, kind: String) {
        // Chỉ log khi có URL được trích xuất
        val urls = mutableSetOf<String>()

        // 1) Từ event text/desc
        val eventText = event.text?.joinToString(" ") ?: ""
        urls.addAll(extractUrlsFromText(eventText))
        urls.addAll(extractUrlsFromText(event.contentDescription?.toString() ?: ""))

        // 2) Từ node được click + ancestors/siblings
        val source = event.source
        if (source != null) {
            urls.addAll(extractUrlsFromNode(source))
            urls.addAll(extractUrlsFromAncestorsAndSiblings(source))
            source.recycle()
        }

        // Bỏ fallback quét root tree vì sẽ bắt tất cả URL trên màn hình
        // Chỉ log URL từ element được click trực tiếp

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
        // Duyệt con để bắt text của bubble/link label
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
    
    override fun onInterrupt() {
        // no-op
    }
    
    override fun onDestroy() {
        super.onDestroy()
        instance = null
        android.util.Log.d(TAG, "🛑 LinkInterceptorService destroyed")
    }
}