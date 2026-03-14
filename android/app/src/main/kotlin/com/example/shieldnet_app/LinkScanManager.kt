package com.example.shieldnet_app

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.widget.Toast

/**
 * Manager class to handle the complete link scanning process
 * Coordinates between screen scanning and API safety checking
 */
class LinkScanManager(private val context: Context) {
    
    companion object {
        private const val TAG = "LinkScanManager"
    }
    
    private val screenScanner = ScreenTextScanner()
    // Note: apiService and dangerousLinkDatabase kept for backward compatibility with FloatingBubbleService
    private val apiService = LinkSafetyApiService()
    private val dangerousLinkDatabase = DangerousLinkDatabase(context)
    
    /**
     * Interface for scan result callbacks
     */
    interface ScanResultCallback {
        fun onScanStarted()
        fun onScanCompleted(results: List<LinkScanResult>)
        fun onScanFailed(error: String)
        fun onNoLinksFound()
    }
    
    /**
     * Scan screen for both content and links, then analyze safety
     * This is the new primary method for comprehensive analysis
     */
    fun scanContentAndLinks(): Map<String, Any?> {
        return try {
            android.util.Log.d(TAG, "🔍 Starting combined content and links scan...")
            
            // Get root node from UnifiedAccessibilityService
            val rootNode = UnifiedAccessibilityService.getInstance()?.rootInActiveWindow
            
            if (rootNode == null) {
                android.util.Log.w(TAG, "⚠️ Cannot get root node from UnifiedAccessibilityService")
                return mapOf(
                    "success" to false,
                    "error" to "UnifiedAccessibilityService not available",
                    "urls" to emptyList<String>(),
                    "content" to "",
                    "contextAroundLinks" to ""
                )
            }
            
            // Scan for full content (text + links)
            val fullContentResult = screenScanner.scanScreenForFullContent(rootNode)
            
            android.util.Log.d(TAG, "📊 Combined scan results:")
            android.util.Log.d(TAG, "   Full text length: ${fullContentResult.fullText.length}")
            android.util.Log.d(TAG, "   Links found: ${fullContentResult.links.size}")
            android.util.Log.d(TAG, "   Context around links: ${fullContentResult.contextAroundLinks.length}")
            
            // Log each URL with its context
            fullContentResult.links.forEachIndexed { index, scannedLink ->
                android.util.Log.d(TAG, "🔗 URL ${index + 1}:")
                android.util.Log.d(TAG, "   📍 URL: ${scannedLink.url}")
                android.util.Log.d(TAG, "   📝 Context: ${scannedLink.context}")
                android.util.Log.d(TAG, "   📐 Position: ${scannedLink.position}")
            }
            
            // Determine scan type based on what was found
            val hasUrls = fullContentResult.links.isNotEmpty()
            val hasText = fullContentResult.textWithoutLinks.trim().length > 10
            val scanType = when {
                hasUrls && hasText -> "links_and_text"
                hasUrls -> "links_only"
                hasText -> "text_only"
                else -> "empty"
            }
            android.util.Log.d(TAG, "📊 Scan type: $scanType (hasUrls=$hasUrls, hasText=$hasText)")

            // Return data for Flutter to analyze
            mapOf(
                "success" to true,
                "scanType" to scanType,
                "urls" to fullContentResult.links.map { it.url }.distinct(), // deduplicate
                "content" to fullContentResult.contextAroundLinks,
                "fullText" to fullContentResult.fullText,
                "textWithoutLinks" to fullContentResult.textWithoutLinks
            )
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error in combined scan: ${e.message}", e)
            mapOf(
                "success" to false,
                "error" to e.message,
                "urls" to emptyList<String>(),
                "content" to "",
                "contextAroundLinks" to ""
            )
        }
    }
    /**
     * Scan screen for URLs only (without API checking)
     * This method is kept for backward compatibility and specific use cases
     * For combined analysis, use scanContentAndLinks() instead
     */
    fun scanScreenForUrlsOnly(): List<String> {
        return try {
            android.util.Log.d(TAG, "🔍 Scanning screen for URLs only...")
            
            // Get root node from UnifiedAccessibilityService
            val rootNode = UnifiedAccessibilityService.getInstance()?.rootInActiveWindow
            
            if (rootNode == null) {
                android.util.Log.w(TAG, "⚠️ Cannot get root node from UnifiedAccessibilityService")
                return emptyList()
            }
            
            // Step 1: Scan screen for links (no API checking)
            val scannedLinks = screenScanner.scanScreenForLinks(rootNode)
            val urls = scannedLinks.map { it.url }
            
            android.util.Log.d(TAG, "📊 Found ${urls.size} URLs on screen")
            
            // Log each URL with its context
            scannedLinks.forEachIndexed { index, scannedLink ->
                android.util.Log.d(TAG, "🔗 URL ${index + 1}:")
                android.util.Log.d(TAG, "   📍 URL: ${scannedLink.url}")
                android.util.Log.d(TAG, "   📝 Context: ${scannedLink.context}")
                android.util.Log.d(TAG, "   📐 Position: ${scannedLink.position}")
            }
            
            urls
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error scanning screen for URLs: ${e.message}", e)
            emptyList()
        }
    }
    
    /**
     * Get current app package name (best effort)
     */
    private fun getCurrentAppPackage(): String {
        return try {
            // Try to get from UnifiedAccessibilityService
            val accessibilityService = UnifiedAccessibilityService.getInstance()
            accessibilityService?.getCurrentAppPackage() ?: ""
        } catch (e: Exception) {
            android.util.Log.w(TAG, "Could not get current app package: ${e.message}")
            ""
        }
    }
    
    /**
     * Create demo/fallback data when real scan fails
     */
    fun createDemoData(): List<LinkScanResult> {
        android.util.Log.d(TAG, "🎭 Creating demo data as fallback...")
        
        return listOf(
            LinkScanResult(
                url = "https://www.google.com/search?q=android+development",
                context = "Tìm kiếm Google về phát triển Android",
                isSafe = true,
                riskLevel = LinkScanResult.RISK_SAFE
            ),
            LinkScanResult(
                url = "https://github.com/flutter/flutter",
                context = "Repository Flutter trên GitHub",
                isSafe = true,
                riskLevel = LinkScanResult.RISK_SAFE
            ),
            LinkScanResult(
                url = "http://insecure-banking-site.com/login",
                context = "Trang đăng nhập ngân hàng không bảo mật",
                isSafe = false,
                riskLevel = LinkScanResult.RISK_DANGEROUS
            ),
            LinkScanResult(
                url = "http://old-news-site.com/article",
                context = "Trang tin tức cũ không HTTPS",
                isSafe = false,
                riskLevel = LinkScanResult.RISK_WARNING
            ),
            LinkScanResult(
                url = "https://stackoverflow.com/questions/android",
                context = "Câu hỏi Android trên Stack Overflow",
                isSafe = true,
                riskLevel = LinkScanResult.RISK_SAFE
            )
        )
    }
}