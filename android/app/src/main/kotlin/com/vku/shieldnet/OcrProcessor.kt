package com.vku.shieldnet

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.graphics.Rect
import android.util.Log
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Pure Kotlin class that crops a [Bitmap] and runs ML Kit OCR on it.
 *
 * Includes image preprocessing (upscaling + contrast enhancement) to improve
 * recognition accuracy for Vietnamese diacritics.
 *
 * [process] is a **blocking** call — invoke it from a background thread.
 */
class OcrProcessor {

    data class OcrResult(
        val rawText: String,
        val success: Boolean,
        val errorMessage: String? = null
    )

    companion object {
        private const val TAG = "OcrProcessor"
        private const val OCR_TIMEOUT_SECONDS = 15L

        // Preprocessing: desired minimum height for accurate diacritics (px)
        private const val MIN_HEIGHT_FOR_OCR = 2400

        // Contrast enhancement factor (1.0 = no change, 1.3 = +30%)
        private const val CONTRAST_FACTOR = 1.3f

        /**
         * Crop [bitmap] to [cropRect], clamping the rect to the bitmap bounds first.
         */
        fun cropBitmap(bitmap: Bitmap, cropRect: Rect): Bitmap {
            val left   = cropRect.left.coerceIn(0, bitmap.width)
            val top    = cropRect.top.coerceIn(0, bitmap.height)
            val right  = cropRect.right.coerceIn(left, bitmap.width)
            val bottom = cropRect.bottom.coerceIn(top, bitmap.height)

            val width  = (right - left).coerceAtLeast(1)
            val height = (bottom - top).coerceAtLeast(1)

            return Bitmap.createBitmap(bitmap, left, top, width, height)
        }

        /**
         * Upscale [bitmap] if its height is below [MIN_HEIGHT_FOR_OCR].
         * This ensures Vietnamese diacritics (small marks above/below letters)
         * are large enough for ML Kit to recognize accurately.
         */
        fun upscaleIfNeeded(bitmap: Bitmap): Bitmap {
            if (bitmap.height >= MIN_HEIGHT_FOR_OCR) return bitmap

            val scale = MIN_HEIGHT_FOR_OCR.toFloat() / bitmap.height
            val newWidth = (bitmap.width * scale).toInt()
            val newHeight = MIN_HEIGHT_FOR_OCR

            Log.d(TAG, "📐 Upscaling: ${bitmap.width}x${bitmap.height} → ${newWidth}x${newHeight} (scale=${String.format("%.2f", scale)})")
            return Bitmap.createScaledBitmap(bitmap, newWidth, newHeight, true) // bilinear filtering
        }

        /**
         * Enhance contrast to make diacritics more distinct.
         * Uses a ColorMatrix to increase contrast by [CONTRAST_FACTOR].
         */
        fun enhanceContrast(bitmap: Bitmap): Bitmap {
            val output = Bitmap.createBitmap(bitmap.width, bitmap.height, bitmap.config ?: Bitmap.Config.ARGB_8888)
            val canvas = Canvas(output)

            // Contrast matrix: scale colors around midpoint (128)
            val translate = (1f - CONTRAST_FACTOR) * 128f
            val cm = ColorMatrix(floatArrayOf(
                CONTRAST_FACTOR, 0f, 0f, 0f, translate,
                0f, CONTRAST_FACTOR, 0f, 0f, translate,
                0f, 0f, CONTRAST_FACTOR, 0f, translate,
                0f, 0f, 0f, 1f, 0f
            ))

            val paint = Paint().apply {
                colorFilter = ColorMatrixColorFilter(cm)
                isAntiAlias = true
            }
            canvas.drawBitmap(bitmap, 0f, 0f, paint)
            return output
        }

        /**
         * Full preprocessing pipeline for Vietnamese OCR:
         * 1. Upscale if needed (ensure diacritics are ≥20px tall)
         * 2. Enhance contrast (+30%)
         */
        fun preprocess(bitmap: Bitmap): Bitmap {
            Log.d(TAG, "🔧 Preprocessing: input ${bitmap.width}x${bitmap.height}")
            var processed = upscaleIfNeeded(bitmap)
            processed = enhanceContrast(processed)
            Log.d(TAG, "🔧 Preprocessing: output ${processed.width}x${processed.height}")
            return processed
        }
    }

    /**
     * Crop [bitmap] to [cropRect] then run ML Kit text recognition on the result.
     *
     * Applies preprocessing (upscale + contrast) before OCR to improve
     * Vietnamese diacritics accuracy.
     *
     * This is a **blocking** call — must be called from a background thread.
     */
    fun process(bitmap: Bitmap, cropRect: Rect): OcrResult {
        val cropped = cropBitmap(bitmap, cropRect)

        // Preprocess for better Vietnamese diacritics recognition
        val preprocessed = preprocess(cropped)
        if (preprocessed !== cropped) cropped.recycle()

        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        val image = InputImage.fromBitmap(preprocessed, 0)

        var result: OcrResult? = null
        val latch = CountDownLatch(1)

        recognizer.process(image)
            .addOnSuccessListener { visionText ->
                Log.d(TAG, "✅ OCR success: ${visionText.text.length} chars")
                result = OcrResult(rawText = visionText.text, success = true)
                latch.countDown()
            }
            .addOnFailureListener { e ->
                Log.e(TAG, "ML Kit OCR failed: ${e.message}", e)
                result = OcrResult(rawText = "", success = false, errorMessage = e.message)
                latch.countDown()
            }

        val completed = latch.await(OCR_TIMEOUT_SECONDS, TimeUnit.SECONDS)

        preprocessed.recycle()

        if (!completed) {
            Log.e(TAG, "OCR timed out after ${OCR_TIMEOUT_SECONDS}s")
            recognizer.close()
            return OcrResult(rawText = "", success = false, errorMessage = "OCR timeout")
        }

        recognizer.close()
        return result ?: OcrResult(rawText = "", success = false, errorMessage = "Unknown error")
    }
}
