package com.example.shieldnet_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.TransparencyMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class ScanResultActivity : FlutterActivity() {

    companion object {
        const val ENGINE_ID = "main_engine"
        const val CHANNEL   = "shieldnet_scan_result_activity"
    }

    override fun getTransparencyMode(): TransparencyMode = TransparencyMode.transparent
    override fun getCachedEngineId(): String = ENGINE_ID
    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)

        // Handle close request from Flutter
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "close" -> { result.success(null); finish() }
                else    -> result.notImplemented()
            }
        }

        // Push scan data to Flutter to show dialog
        val data = mapOf(
            "isSafe"         to intent.getBooleanExtra("isSafe", true),
            "textLabel"      to (intent.getStringExtra("textLabel") ?: ""),
            "textType"       to intent.getIntExtra("textType", -1),
            "textModel"      to (intent.getStringExtra("textModel") ?: ""),
            "textScanned"    to intent.getBooleanExtra("textScanned", false),
            "urlResultsJson" to (intent.getStringExtra("urlResultsJson") ?: "")
        )
        channel.invokeMethod("showScanDialog", data)
    }
}
