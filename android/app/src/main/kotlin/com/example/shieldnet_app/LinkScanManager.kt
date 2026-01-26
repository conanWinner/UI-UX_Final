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
     * Scan screen for URLs only (without API checking)
     * This method only extracts URLs and returns them to Flutter
     * Flutter will handle the API safety checking
     */
    fun scanScreenForUrlsOnly(): List<String> {
        return try {
            android.util.Log.d(TAG, "🔍 Scanning screen for URLs only...")
            
            // Get root node from AccessibilityService
            val rootNode = AppSwitchAccessibilityService.getInstance()?.rootInActiveWindow
            
            if (rootNode == null) {
                android.util.Log.w(TAG, "⚠️ Cannot get root node from AccessibilityService")
                return emptyList()
            }
            
            // Step 1: Scan screen for links (no API checking)
            val scannedLinks = screenScanner.scanScreenForLinks(rootNode)
            val urls = scannedLinks.map { it.url }
            
            android.util.Log.d(TAG, "📊 Found ${urls.size} URLs on screen")
            urls.forEach { url ->
                android.util.Log.d(TAG, "  - $url")
            }
            
            urls
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error scanning screen for URLs: ${e.message}", e)
            emptyList()
        }
    }
    
    /**
     * Check URLs safety asynchronously and return results
     * 
     * NOTE: This method is deprecated as API checking is now handled by Flutter
     * Kept for backward compatibility or future use
     */
    @Deprecated("API checking is now handled by Flutter SecurityAnalyzer")
    private fun checkUrlsSafetyAsync(
        scannedLinks: List<ScreenTextScanner.ScannedLink>,
        callback: ScanResultCallback
    ) {
        try {
            android.util.Log.d(TAG, "🌐 Starting API safety check for ${scannedLinks.size} links...")
            
            val urls = scannedLinks.map { it.url }
            
            // Call API service (blocking call in background thread)
            val apiResults = kotlinx.coroutines.runBlocking {
                apiService.checkUrlsSafety(urls)
            }
            
            android.util.Log.d(TAG, "✅ API check completed, got ${apiResults.size} results")
            
            // Convert to LinkScanResult
            val linkScanResults = convertToLinkScanResults(scannedLinks, apiResults)
            
            // Save dangerous links to database
            saveDangerousLinksToDatabase(linkScanResults)
            
            // Return results on main thread
            Handler(Looper.getMainLooper()).post {
                callback.onScanCompleted(linkScanResults)
            }
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error in API safety check: ${e.message}", e)
            
            // Return error on main thread
            Handler(Looper.getMainLooper()).post {
                callback.onScanFailed("Lỗi kiểm tra API: ${e.message}")
            }
        }
    }
    
    /**
     * Convert scanned links and API results to LinkScanResult objects
     */
    private fun convertToLinkScanResults(
        scannedLinks: List<ScreenTextScanner.ScannedLink>,
        apiResults: List<LinkSafetyApiService.SafetyCheckResult>
    ): List<LinkScanResult> {
        val linkScanResults = mutableListOf<LinkScanResult>()
        
        scannedLinks.forEach { scannedLink ->
            val apiResult = apiResults.find { it.url == scannedLink.url }
            
            if (apiResult != null) {
                val linkResult = LinkScanResult(
                    url = scannedLink.url,
                    context = scannedLink.context,
                    isSafe = apiResult.isSafe,
                    riskLevel = apiResult.riskLevel,
                    position = SerializableRect(scannedLink.position)
                )
                linkScanResults.add(linkResult)
                
                android.util.Log.d(TAG, "📊 Converted: ${scannedLink.url} -> ${if (apiResult.isSafe) "SAFE" else "DANGEROUS"}")
                android.util.Log.d(TAG, "   Reason: ${apiResult.reason}")
            } else {
                android.util.Log.w(TAG, "⚠️ No API result for: ${scannedLink.url}")
                
                // Create fallback result
                val fallbackResult = LinkScanResult(
                    url = scannedLink.url,
                    context = scannedLink.context,
                    isSafe = false,
                    riskLevel = LinkScanResult.RISK_DANGEROUS,
                    position = SerializableRect(scannedLink.position)
                )
                linkScanResults.add(fallbackResult)
            }
        }
        
        return linkScanResults
    }
    
    /**
     * Save dangerous links to database for history tracking
     */
    private fun saveDangerousLinksToDatabase(linkScanResults: List<LinkScanResult>) {
        try {
            android.util.Log.d(TAG, "💾 Saving scan results to database...")
            
            // Get current app package name (if available)
            val currentApp = getCurrentAppPackage()
            
            // Save to database (only dangerous/warning links will be stored)
            dangerousLinkDatabase.saveDangerousLinks(linkScanResults, currentApp)
            
            android.util.Log.d(TAG, "✅ Scan results saved to database")
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error saving to database: ${e.message}", e)
        }
    }
    
    /**
     * Get current app package name (best effort)
     */
    private fun getCurrentAppPackage(): String {
        return try {
            // Try to get from AccessibilityService
            val accessibilityService = AppSwitchAccessibilityService.getInstance()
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