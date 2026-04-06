package com.vku.shieldnet

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.util.Log
import java.io.ByteArrayOutputStream
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Dedicated foreground service with type=mediaProjection.
 * Android 14+ requires getMediaProjection() to be called while a foreground
 * service of this type is running.
 *
 * Start with [newIntent], receive result via broadcast SCREEN_CAPTURE_READY.
 */
class ScreenCaptureService : Service() {

    companion object {
        private const val TAG = "ScreenCaptureService"
        private const val NOTIF_CHANNEL = "screen_capture_channel"
        private const val NOTIF_ID = 99
        private const val CAPTURE_TIMEOUT = 5L
        private const val MIN_ANIMATION_DURATION = 2800L  // Minimum time to show animation (one full edge chase loop)

        const val EXTRA_RESULT_CODE = "resultCode"
        const val EXTRA_DATA = "data"

        fun newIntent(context: Context, resultCode: Int, data: Intent): Intent =
            Intent(context, ScreenCaptureService::class.java).apply {
                putExtra(EXTRA_RESULT_CODE, resultCode)
                putExtra(EXTRA_DATA, data)
            }
    }

    private var scanAnimationOverlay: ScanAnimationOverlay? = null
    private var animationStartTime: Long = 0  // Track when animation started
    private var scanResultPayload: String? = null  // Store scan result to broadcast after animation

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        Log.d(TAG, "🎬 ScreenCaptureService onCreate()")
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        createNotificationChannel()
        val notification = buildNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notification,
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION)
        } else {
            startForeground(NOTIF_ID, notification)
        }
        Log.d(TAG, "Step 4: ✅ Service started as foreground")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        Log.d(TAG, "🎬 onStartCommand()")
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        
        val resultCode = intent?.getIntExtra(EXTRA_RESULT_CODE, 0) ?: 0
        val data: Intent? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent?.getParcelableExtra(EXTRA_DATA, Intent::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent?.getParcelableExtra(EXTRA_DATA)
        }

        Log.d(TAG, "   resultCode: $resultCode")
        Log.d(TAG, "   data: $data")

        if (resultCode == 0 || data == null) {
            Log.e(TAG, "❌ Missing resultCode or data")
            broadcastScanCancelled("Missing resultCode or data")
            stopSelf()
            return START_NOT_STICKY
        }

        // Android 14+ REQUIRES getMediaProjection() to be called on the MAIN THREAD
        // inside onStartCommand(), before any background thread work.
        // Calling it later (e.g. inside a HandlerThread) causes a SecurityException on API 34+.
        val projectionManager = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        val projection: MediaProjection? = try {
            projectionManager.getMediaProjection(resultCode, data)
        } catch (e: Exception) {
            Log.e(TAG, "❌ getMediaProjection() failed: ${e.message}", e)
            null
        }

        if (projection == null) {
            Log.e(TAG, "❌ MediaProjection is null")
            broadcastScanCancelled("MediaProjection is null")
            stopSelf()
            return START_NOT_STICKY
        }

        Log.d(TAG, "Step 5: ✅ MediaProjection obtained on main thread (Android 14+ compatible)")
        Log.d(TAG, "Step 5: Starting capture worker thread...")
        val thread = HandlerThread("CaptureWorker").also { it.start() }
        Handler(thread.looper).post {
            // Reset state for new scan
            scanResultPayload = null
            
            try {
                Log.d(TAG, "Step 5: Waiting 800ms for target app to render...")
                Thread.sleep(800)
                Log.d(TAG, "Step 5: Calling capture()...")
                val bytes = capture(projection)
                
                // === Show scan animation overlay AFTER capture completes ===
                if (bytes != null) {
                    Handler(Looper.getMainLooper()).post {
                        scanAnimationOverlay = ScanAnimationOverlay(this@ScreenCaptureService)
                        scanAnimationOverlay?.show()
                        animationStartTime = System.currentTimeMillis()  // Record start time
                        Log.d(TAG, "Step 5.5: ✨ Scan animation overlay shown at $animationStartTime")
                    }
                }
                
                if (bytes != null) {
                    Log.d(TAG, "Step 6: ✅ Captured ${bytes.size} bytes")
                    
                    // === NEW: Run OCR natively instead of sending to Flutter ===
                    Log.d(TAG, "Step 6: Decoding bitmap for OCR...")
                    val bitmap = android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                    
                    if (bitmap == null) {
                        Log.e(TAG, "Step 6: ❌ Failed to decode bitmap")
                        broadcastScanCancelled("Failed to decode bitmap")
                        return@post
                    }
                    
                    Log.d(TAG, "Step 6: Bitmap decoded: ${bitmap.width}x${bitmap.height}")
                    
                    // Run OCR on the FULL screenshot (no crop needed)
                    val fullRect = android.graphics.Rect(0, 0, bitmap.width, bitmap.height)
                    val ocrProcessor = OcrProcessor()
                    Log.d(TAG, "Step 7: Running ML Kit OCR on full screen...")
                    val ocrResult = ocrProcessor.process(bitmap, fullRect)
                    bitmap.recycle()
                    
                    if (!ocrResult.success || ocrResult.rawText.isBlank()) {
                        Log.w(TAG, "Step 7: ⚠️ OCR returned no text")
                        broadcastScanCancelled("OCR returned no text")
                        return@post
                    }
                    
                    Log.d(TAG, "Step 7: ✅ OCR completed: ${ocrResult.rawText.length} chars")
                    
                    // Clean text and extract URLs
                    val cleanResult = TextCleaner.clean(ocrResult.rawText)
                    Log.d(TAG, "Step 8: Cleaned text: ${cleanResult.cleanedText.length} chars, URLs: ${cleanResult.extractedUrls.size}")
                    
                    // Build JSON payload for Flutter
                    val scanType = when {
                        cleanResult.extractedUrls.isNotEmpty() && cleanResult.cleanedText.isNotEmpty() -> "links_and_text"
                        cleanResult.extractedUrls.isNotEmpty() -> "links_only"
                        else -> "text_only"
                    }
                    
                    val payload = org.json.JSONObject().apply {
                        put("scanType", scanType)
                        put("urls", org.json.JSONArray(cleanResult.extractedUrls))
                        put("fullText", ocrResult.rawText)
                        put("textWithoutLinks", cleanResult.cleanedText)
                    }
                    
                    // Store payload to broadcast AFTER animation completes
                    scanResultPayload = payload.toString()
                    Log.d(TAG, "Step 8: ✅ Scan completed, payload ready (will broadcast after animation)")
                    
                } else {
                    Log.e(TAG, "Step 6: ❌ Capture returned null")
                    broadcastScanCancelled("Capture returned null")
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Capture+OCR error: ${e.message}", e)
                broadcastScanCancelled(e.message ?: "Unknown error")
            } finally {
                // === Ensure animation shows for minimum duration before dismissing ===
                val elapsedTime = System.currentTimeMillis() - animationStartTime
                val remainingTime = MIN_ANIMATION_DURATION - elapsedTime
                
                if (remainingTime > 0 && animationStartTime > 0) {
                    Log.d(TAG, "⏱️ Animation shown for ${elapsedTime}ms, waiting ${remainingTime}ms more...")
                    Thread.sleep(remainingTime)
                }
                
                // Broadcast result AFTER animation completes
                if (scanResultPayload != null) {
                    val reply = Intent("com.vku.shieldnet.TEXT_SCANNED").apply {
                        setPackage(packageName)
                        putExtra("text", scanResultPayload)
                    }
                    Log.d(TAG, "Step 9: Broadcasting TEXT_SCANNED after animation completed...")
                    sendBroadcast(reply)
                    Log.d(TAG, "Step 9: ✅ Broadcast sent!")
                }
                
                Handler(Looper.getMainLooper()).post {
                    scanAnimationOverlay?.dismiss()
                    scanAnimationOverlay = null
                    Log.d(TAG, "✅ Scan animation overlay dismissed after ${System.currentTimeMillis() - animationStartTime}ms")
                }
                thread.quitSafely()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    private fun broadcastScanCancelled(reason: String) {
        Log.w(TAG, "🚫 Scan cancelled: $reason")
        
        // Ensure animation shows for minimum duration before dismissing
        val elapsedTime = System.currentTimeMillis() - animationStartTime
        val remainingTime = MIN_ANIMATION_DURATION - elapsedTime
        
        if (remainingTime > 0 && animationStartTime > 0) {
            Log.d(TAG, "⏱️ Waiting ${remainingTime}ms before dismissing animation on cancel...")
            Thread.sleep(remainingTime)
        }
        
        // Dismiss animation on cancellation
        Handler(Looper.getMainLooper()).post {
            scanAnimationOverlay?.dismiss()
            scanAnimationOverlay = null
        }
        sendBroadcast(Intent("com.vku.shieldnet.SCAN_CANCELLED").setPackage(packageName))
    }

    private fun capture(projection: MediaProjection): ByteArray? {
        val metrics = resources.displayMetrics
        val w = metrics.widthPixels
        val h = metrics.heightPixels
        val dpi = metrics.densityDpi

        val handlerThread = HandlerThread("ImageReaderThread").also { it.start() }
        val handler = Handler(handlerThread.looper)

        // Register callback before createVirtualDisplay() — mandatory on Android 14+,
        // harmless on older versions (API exists since Android 5 / API 21).
        projection.registerCallback(object : MediaProjection.Callback() {
            override fun onStop() {
                Log.d(TAG, "MediaProjection stopped")
            }
        }, handler)

        val imageReader = ImageReader.newInstance(w, h, PixelFormat.RGBA_8888, 2)
        val latch = CountDownLatch(1)
        var bitmap: Bitmap? = null
        var imageProcessed = false // Flag to ensure we only process one image

        imageReader.setOnImageAvailableListener({ reader ->
            // Only process the first image
            if (imageProcessed) {
                Log.d(TAG, "⚠️ Image already processed, skipping callback")
                return@setOnImageAvailableListener
            }
            
            // Use acquireLatestImage to get the most recent frame
            val image = try {
                reader.acquireLatestImage()
            } catch (e: Exception) {
                Log.w(TAG, "Failed to acquire image: ${e.message}")
                null
            }
            
            if (image == null) {
                Log.w(TAG, "Image is null, skipping")
                return@setOnImageAvailableListener
            }
            
            // Mark as processed immediately to prevent multiple processing
            imageProcessed = true
            
            try {
                val planes = image.planes
                if (planes.isEmpty()) {
                    Log.w(TAG, "No planes available")
                    latch.countDown()
                    return@setOnImageAvailableListener
                }
                
                val buffer = planes[0].buffer
                val pixelStride = planes[0].pixelStride
                val rowStride = planes[0].rowStride
                val rowPadding = rowStride - pixelStride * w
                
                // Create bitmap with exact dimensions
                val bitmapWidth = w + rowPadding / pixelStride
                val bmp = Bitmap.createBitmap(bitmapWidth, h, Bitmap.Config.ARGB_8888)
                
                // Copy pixels
                buffer.rewind() // Ensure buffer is at start
                bmp.copyPixelsFromBuffer(buffer)
                
                // Crop if needed
                bitmap = if (rowPadding == 0) {
                    bmp
                } else {
                    val cropped = Bitmap.createBitmap(bmp, 0, 0, w, h)
                    bmp.recycle() // Recycle the padded bitmap
                    cropped
                }
                
                Log.d(TAG, "✅ Bitmap created successfully: ${w}x${h}")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Error processing image: ${e.message}", e)
                bitmap = null
            } finally {
                try {
                    image.close()
                } catch (e: Exception) {
                    Log.w(TAG, "Error closing image: ${e.message}")
                }
                latch.countDown()
            }
        }, handler)

        val virtualDisplay = projection.createVirtualDisplay(
            "ShieldNetCapture", w, h, dpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader.surface, null, handler
        )

        // Give virtual display time to render first frame (reduced from 300ms)
        Log.d(TAG, "Waiting 150ms for virtual display to render...")
        Thread.sleep(150)

        val ok = latch.await(CAPTURE_TIMEOUT, TimeUnit.SECONDS)
        
        // Clean up resources
        try {
            virtualDisplay?.release()
        } catch (e: Exception) {
            Log.w(TAG, "Error releasing virtual display: ${e.message}")
        }
        
        try {
            imageReader.close()
        } catch (e: Exception) {
            Log.w(TAG, "Error closing image reader: ${e.message}")
        }
        
        try {
            projection.stop()
        } catch (e: Exception) {
            Log.w(TAG, "Error stopping projection: ${e.message}")
        }
        
        handlerThread.quitSafely()

        if (!ok) {
            Log.e(TAG, "❌ Capture timed out after ${CAPTURE_TIMEOUT}s")
            return null
        }

        val bmp = bitmap
        if (bmp == null) {
            Log.e(TAG, "❌ Bitmap is null after capture")
            return null
        }
        
        Log.d(TAG, "✅ Converting bitmap to JPEG...")
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.JPEG, 85, out)
        bmp.recycle() // Recycle bitmap after compression
        val bytes = out.toByteArray()
        Log.d(TAG, "✅ JPEG size: ${bytes.size} bytes")
        return bytes
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIF_CHANNEL, "Screen Capture", NotificationManager.IMPORTANCE_LOW
            )
            getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, NOTIF_CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("ShieldNet")
            .setContentText("Đang chụp màn hình...")
            .setSmallIcon(android.R.drawable.ic_menu_camera)
            .build()
    }
}
