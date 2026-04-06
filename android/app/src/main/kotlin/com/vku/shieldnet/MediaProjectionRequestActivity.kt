package com.vku.shieldnet

import android.app.Activity
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity

/**
 * Transparent, no-UI activity whose sole purpose is to show the
 * MediaProjection permission dialog without bringing any visible window
 * to the foreground.
 *
 * Uses ActivityResultLauncher (required for Android 14+).
 * After the user grants/denies permission it broadcasts the result and
 * finishes immediately, so the target app stays on screen.
 */
class MediaProjectionRequestActivity : AppCompatActivity() {

    companion object {
        private const val TAG = "MPRequestActivity"

        /** Call this from FloatingBubbleService to trigger the permission dialog. */
        fun start(context: android.content.Context) {
            val intent = Intent(context, MediaProjectionRequestActivity::class.java)
            intent.addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_NO_ANIMATION
            )
            context.startActivity(intent)
        }
    }

    // ActivityResultLauncher — required for Android 14+ (getMediaProjection must be called
    // in the same onStartCommand as the foreground service start, so we pass token immediately)
    private val screenCaptureLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        Log.d(TAG, "📱 ActivityResult received")
        Log.d(TAG, "   resultCode: ${result.resultCode} (OK=${Activity.RESULT_OK})")
        Log.d(TAG, "   data: ${result.data}")
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        if (result.resultCode == Activity.RESULT_OK && result.data != null) {
            Log.d(TAG, "Step 3: ✅ Permission granted — starting ScreenCaptureService")
            val serviceIntent = ScreenCaptureService.newIntent(this, result.resultCode, result.data!!)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }
            Log.d(TAG, "Step 3: ✅ Service start intent sent")
        } else {
            Log.w(TAG, "Step 3: ⚠️ Permission denied or cancelled")
            sendBroadcast(
                Intent("com.vku.shieldnet.SCREEN_CAPTURE_DENIED").setPackage(packageName)
            )
        }

        finishWithNoAnimation()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        Log.d(TAG, "📱 Activity onCreate()")
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        // No setContentView — window is fully transparent (see theme in manifest)
        val mgr = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        Log.d(TAG, "Step 2: Requesting MediaProjection permission...")
        screenCaptureLauncher.launch(mgr.createScreenCaptureIntent())
        Log.d(TAG, "Step 2: ✅ Permission dialog launched")
    }

    private fun finishWithNoAnimation() {
        finish()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            overrideActivityTransition(OVERRIDE_TRANSITION_CLOSE, 0, 0)
        } else {
            @Suppress("DEPRECATION")
            overridePendingTransition(0, 0)
        }
    }
}
