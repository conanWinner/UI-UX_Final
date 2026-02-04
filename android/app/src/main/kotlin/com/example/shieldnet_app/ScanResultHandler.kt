package com.example.shieldnet_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Handler for processing and displaying scan results
 */
class ScanResultHandler(
    private val context: Context,
    private val dangerousLinkDatabase: DangerousLinkDatabase
) {
    
    companion object {
        private const val TAG = "ScanResultHandler"
        private const val CHANNEL_ID = "scan_results"
        private const val NOTIFICATION_ID = 1001
    }
    
    init {
        createNotificationChannel()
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
        appPackage: String = "",
        callback: ResultCallback
    ) {
        try {
            android.util.Log.d(TAG, "✅ Processing ${linkScanResults.size} scan results...")
            
            // Calculate statistics
            val safeCount = linkScanResults.count { it.isSafe }
            val dangerousCount = linkScanResults.count { !it.isSafe }
            val warningCount = linkScanResults.count { it.riskLevel == LinkScanResult.RISK_WARNING }
            
            // Save dangerous and warning links to database
            val dangerousResults = linkScanResults.filter { !it.isSafe || it.riskLevel == LinkScanResult.RISK_WARNING }
            if (dangerousResults.isNotEmpty()) {
                dangerousLinkDatabase.saveDangerousLinks(dangerousResults, appPackage)
                android.util.Log.d(TAG, "💾 Saved ${dangerousResults.size} dangerous/warning links to database")
            }
            
            // Create summary message
            val message = createSummaryMessage(linkScanResults.size, safeCount, dangerousCount, warningCount)
            
            // Show persistent notification instead of toast
            showScanResultNotification(message, dangerousCount, warningCount)
            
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
        
        // Show notification for no links found
        showInfoNotification(message)
        android.util.Log.d(TAG, "ℹ️ No links found on current screen")
        
        callback.onScanningUnlocked()
    }
    
    /**
     * Handle scan errors
     */
    fun handleScanError(errorMessage: String, callback: ResultCallback) {
        val message = "❌ $errorMessage"
        
        // Show error notification
        showErrorNotification(message)
        android.util.Log.e(TAG, "❌ Scan error: $errorMessage")
        
        callback.onScanningUnlocked()
    }
    
    /**
     * Handle fallback to demo data
     */
    fun handleFallbackToDemo(
        demoResults: List<LinkScanResult>,
        reason: String,
        appPackage: String = "",
        callback: ResultCallback
    ) {
        android.util.Log.w(TAG, "⚠️ Using demo data: $reason")
        
        // Show demo data notification (brief one)
        showInfoNotification("⚠️ Sử dụng dữ liệu demo: $reason")
        
        // Process demo results (will save to database)
        handleScanSuccess(demoResults, appPackage, callback)
    }
    
    /**
     * Create notification channel for scan results
     */
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = "Kết quả quét link"
            val descriptionText = "Thông báo kết quả quét link bảo mật"
            val importance = NotificationManager.IMPORTANCE_HIGH
            val channel = NotificationChannel(CHANNEL_ID, name, importance).apply {
                description = descriptionText
                setShowBadge(true)
            }
            
            val notificationManager: NotificationManager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
    
    /**
     * Create PendingIntent to open main app
     */
    private fun createAppPendingIntent(): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        }
        return PendingIntent.getActivity(
            context, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
    
    /**
     * Create base notification builder with common settings
     */
    private fun createBaseNotificationBuilder(
        title: String,
        message: String,
        icon: Int,
        priority: Int,
        color: Int
    ): NotificationCompat.Builder {
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(icon)
            .setContentTitle(title)
            .setContentText(message)
            .setPriority(priority)
            .setColor(color)
            .setContentIntent(createAppPendingIntent())
            .setAutoCancel(true)
            .setOngoing(false)
    }
    
    /**
     * Handle notification creation errors
     */
    private fun handleNotificationError(e: Exception, message: String) {
        android.util.Log.e(TAG, "❌ Error showing notification: ${e.message}", e)
        // Log error but don't fallback to toast since we want persistent notifications only
    }
    
    /**
     * Show persistent notification for scan results
     */
    private fun showScanResultNotification(message: String, dangerousCount: Int, warningCount: Int) {
        try {
            // Determine notification priority and icon based on results
            val (priority, icon, color) = when {
                dangerousCount > 0 -> Triple(
                    NotificationCompat.PRIORITY_HIGH,
                    android.R.drawable.ic_dialog_alert,
                    0xFFE14747.toInt() // Red color
                )
                warningCount > 0 -> Triple(
                    NotificationCompat.PRIORITY_DEFAULT,
                    android.R.drawable.ic_dialog_info,
                    0xFFF9BB00.toInt() // Orange color
                )
                else -> Triple(
                    NotificationCompat.PRIORITY_DEFAULT,
                    android.R.drawable.ic_dialog_info,
                    0xFF40C58B.toInt() // Green color
                )
            }
            
            val builder = createBaseNotificationBuilder(
                "ShieldNet - Kết quả quét",
                message,
                icon,
                priority,
                color
            ).setStyle(NotificationCompat.BigTextStyle().bigText(message))
             .setDefaults(NotificationCompat.DEFAULT_ALL)
            
            // Show the notification
            with(NotificationManagerCompat.from(context)) {
                notify(NOTIFICATION_ID, builder.build())
            }
            
            android.util.Log.d(TAG, "📱 Scan result notification shown")
            
        } catch (e: Exception) {
            handleNotificationError(e, message)
        }
    }
    
    /**
     * Show info notification (for no links found, demo data, etc.)
     */
    private fun showInfoNotification(message: String) {
        try {
            val builder = createBaseNotificationBuilder(
                "ShieldNet - Thông tin",
                message,
                android.R.drawable.ic_dialog_info,
                NotificationCompat.PRIORITY_DEFAULT,
                0xFF2A88F4.toInt() // Blue color
            )
            
            with(NotificationManagerCompat.from(context)) {
                notify(NOTIFICATION_ID + 1, builder.build())
            }
            
        } catch (e: Exception) {
            handleNotificationError(e, message)
        }
    }
    
    /**
     * Show error notification
     */
    private fun showErrorNotification(message: String) {
        try {
            val builder = createBaseNotificationBuilder(
                "ShieldNet - Lỗi",
                message,
                android.R.drawable.ic_dialog_alert,
                NotificationCompat.PRIORITY_HIGH,
                0xFFE14747.toInt() // Red color
            )
            
            with(NotificationManagerCompat.from(context)) {
                notify(NOTIFICATION_ID + 2, builder.build())
            }
            
        } catch (e: Exception) {
            handleNotificationError(e, message)
        }
    }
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