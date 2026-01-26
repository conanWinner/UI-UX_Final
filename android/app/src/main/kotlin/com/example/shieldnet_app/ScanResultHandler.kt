package com.example.shieldnet_app

import android.content.Context
import android.widget.Toast

/**
 * Handler for processing and displaying scan results
 */
class ScanResultHandler(private val context: Context) {
    
    companion object {
        private const val TAG = "ScanResultHandler"
    }
    
    /**
     * Interface for result handling callbacks
     */
    interface ResultCallback {
        fun onResultsProcessed(results: List<LinkScanResult>)
        fun onScanningUnlocked()
    }
    
    /**
     * Process successful scan results
     */
    fun handleScanSuccess(
        linkScanResults: List<LinkScanResult>,
        callback: ResultCallback
    ) {
        try {
            android.util.Log.d(TAG, "✅ Processing ${linkScanResults.size} scan results...")
            
            // Calculate statistics
            val safeCount = linkScanResults.count { it.isSafe }
            val dangerousCount = linkScanResults.count { !it.isSafe }
            val warningCount = linkScanResults.count { it.riskLevel == LinkScanResult.RISK_WARNING }
            
            // Create summary message
            val message = createSummaryMessage(linkScanResults.size, safeCount, dangerousCount, warningCount)
            
            // Show toast with results
            Toast.makeText(context, message, Toast.LENGTH_LONG).show()
            
            // Log detailed results
            logDetailedResults(linkScanResults, safeCount, dangerousCount, warningCount)
            
            // Notify callback
            callback.onResultsProcessed(linkScanResults)
            callback.onScanningUnlocked()
            
            android.util.Log.d(TAG, "✅ Scan results processed successfully")
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error processing scan results: ${e.message}", e)
            handleScanError("Lỗi xử lý kết quả: ${e.message}", callback)
        }
    }
    
    /**
     * Handle case when no links found
     */
    fun handleNoLinksFound(callback: ResultCallback) {
        val message = "ℹ️ Không tìm thấy link nào trên màn hình hiện tại"
        
        Toast.makeText(context, message, Toast.LENGTH_LONG).show()
        android.util.Log.d(TAG, "ℹ️ No links found on current screen")
        
        callback.onScanningUnlocked()
    }
    
    /**
     * Handle scan errors
     */
    fun handleScanError(errorMessage: String, callback: ResultCallback) {
        val message = "❌ $errorMessage"
        
        Toast.makeText(context, message, Toast.LENGTH_LONG).show()
        android.util.Log.e(TAG, "❌ Scan error: $errorMessage")
        
        callback.onScanningUnlocked()
    }
    
    /**
     * Handle fallback to demo data
     */
    fun handleFallbackToDemo(
        demoResults: List<LinkScanResult>,
        reason: String,
        callback: ResultCallback
    ) {
        android.util.Log.w(TAG, "⚠️ Using demo data: $reason")
        
        // Show demo data message
        Toast.makeText(
            context,
            "⚠️ Sử dụng dữ liệu demo: $reason",
            Toast.LENGTH_SHORT
        ).show()
        
        // Process demo results
        handleScanSuccess(demoResults, callback)
    }
    
    /**
     * Create summary message based on scan results
     */
    private fun createSummaryMessage(
        totalCount: Int,
        safeCount: Int,
        dangerousCount: Int,
        warningCount: Int
    ): String {
        return when {
            dangerousCount > 0 -> {
                "⚠️ Quét xong! Phát hiện $dangerousCount link nguy hiểm" +
                if (warningCount > 0) " và $warningCount link cảnh báo" else "" +
                " trong tổng số $totalCount link"
            }
            warningCount > 0 -> {
                "⚠️ Quét xong! Phát hiện $warningCount link cần cảnh báo trong tổng số $totalCount link"
            }
            safeCount > 0 -> {
                "✅ Quét xong! Tất cả $totalCount link đều an toàn"
            }
            else -> {
                "ℹ️ Quét xong nhưng không có kết quả phân tích"
            }
        }
    }
    
    /**
     * Log detailed results for debugging
     */
    private fun logDetailedResults(
        results: List<LinkScanResult>,
        safeCount: Int,
        dangerousCount: Int,
        warningCount: Int
    ) {
        android.util.Log.d(TAG, "📊 SCAN RESULTS SUMMARY:")
        android.util.Log.d(TAG, "   Total: ${results.size}")
        android.util.Log.d(TAG, "   ✅ Safe: $safeCount")
        android.util.Log.d(TAG, "   ⚠️ Warning: $warningCount")
        android.util.Log.d(TAG, "   🚨 Dangerous: $dangerousCount")
        android.util.Log.d(TAG, "")
        android.util.Log.d(TAG, "📋 DETAILED RESULTS:")
        
        results.forEachIndexed { index, result ->
            val status = when (result.riskLevel) {
                LinkScanResult.RISK_SAFE -> "✅ SAFE"
                LinkScanResult.RISK_WARNING -> "⚠️ WARNING"
                LinkScanResult.RISK_DANGEROUS -> "🚨 DANGEROUS"
                else -> "❓ UNKNOWN"
            }
            
            android.util.Log.d(TAG, "   ${index + 1}. $status - ${result.url}")
            if (result.context.isNotEmpty()) {
                android.util.Log.d(TAG, "      Context: ${result.context}")
            }
        }
    }
}