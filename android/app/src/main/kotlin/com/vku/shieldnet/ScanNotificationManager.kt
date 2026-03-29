package com.vku.shieldnet

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build

/**
 * Manager for scan-related notifications
 */
class ScanNotificationManager(private val context: Context) {

    private val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    companion object {
        private const val CHANNEL_ID = "scan_channel"
        private const val CHANNEL_NAME = "Scan Notifications"
    }

    init {
        createNotificationChannel()
    }

    /**
     * Create notification channel for Android 8+
     */
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifications for text scanning"
            }
            notificationManager.createNotificationChannel(channel)
            android.util.Log.d("ScanNotification", "✅ Notification channel created")
        }
    }

    /**
     * Create a basic notification for the foreground service
     */
    fun createInitialNotification(): android.app.Notification {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            android.app.Notification.Builder(context, CHANNEL_ID)
        } else {
            android.app.Notification.Builder(context)
        }.apply {
            setSmallIcon(R.mipmap.ic_launcher)
            setContentTitle(context.getString(R.string.notification_title))
            setContentText(context.getString(R.string.notification_text))
            setPriority(android.app.Notification.PRIORITY_MIN) // Low priority for persistent notification
        }.build()
    }
}
