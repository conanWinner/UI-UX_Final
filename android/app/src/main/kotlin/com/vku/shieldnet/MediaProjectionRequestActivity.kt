package com.vku.shieldnet

import android.app.Activity
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle
import android.util.Log

/**
 * Transparent, no-UI activity whose sole purpose is to show the
 * MediaProjection permission dialog without bringing any visible window
 * to the foreground.
 *
 * After the user grants/denies permission it broadcasts the result and
 * finishes immediately, so Zalo (or whatever app the user was in) stays
 * on screen.
 */
class MediaProjectionRequestActivity : Activity() {

    companion object {
        private const val TAG = "MPRequestActivity"
        private const val REQ_CODE = 1001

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

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        Log.d(TAG, "📱 Activity onCreate()")
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        // No setContentView — window is fully transparent (see theme in manifest)
        val mgr = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        Log.d(TAG, "Step 2: Requesting MediaProjection permission...")
        startActivityForResult(mgr.createScreenCaptureIntent(), REQ_CODE)
        Log.d(TAG, "Step 2: ✅ Permission dialog should be showing")
    }

    @Suppress("OVERRIDE_DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        Log.d(TAG, "📱 onActivityResult()")
        Log.d(TAG, "   requestCode: $requestCode")
        Log.d(TAG, "   resultCode: $resultCode (OK=${RESULT_OK})")
        Log.d(TAG, "   data: $data")
        Log.d(TAG, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        
        if (requestCode == REQ_CODE) {
            if (resultCode == RESULT_OK && data != null) {
                Log.d(TAG, "Step 3: ✅ Permission granted — starting ScreenCaptureService")
                val serviceIntent = ScreenCaptureService.newIntent(this, resultCode, data)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    startForegroundService(serviceIntent)
                } else {
                    startService(serviceIntent)
                }
                Log.d(TAG, "Step 3: ✅ Service start intent sent")
            } else {
                Log.w(TAG, "Step 3: ⚠️ Permission denied")
                sendBroadcast(
                    Intent("com.vku.shieldnet.SCREEN_CAPTURE_DENIED").setPackage(packageName)
                )
            }
        }
        finish()
        // No animation when finishing
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            overrideActivityTransition(OVERRIDE_TRANSITION_CLOSE, 0, 0)
        } else {
            @Suppress("DEPRECATION")
            overridePendingTransition(0, 0)
        }
    }
}
