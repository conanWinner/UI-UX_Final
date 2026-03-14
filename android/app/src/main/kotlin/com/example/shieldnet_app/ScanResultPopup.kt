package com.example.shieldnet_app

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import org.json.JSONArray

class ScanResultPopup(
    private val context: Context,
    private val windowManager: WindowManager
) {
    private var popupView: View? = null
    private var isShowing = false

    // Colors
    private val successColor = Color.parseColor("#1A8A4A")
    private val dangerColor  = Color.parseColor("#CC2929")
    private val warningColor = Color.parseColor("#E07B00")
    private val neutralColor = Color.parseColor("#757575")
    private val bgColor      = Color.parseColor("#FFFFFF")
    private val cardBg       = Color.parseColor("#F5F5F5")

    data class UrlResult(
        val url: String,
        val level: String,   // safe / warning / dangerous
        val confidence: Double,
        val typeDomain: String,
        val apiResult: Int,
        val notes: List<String>
    )

    fun show(
        isSafe: Boolean,
        label: String,
        evidence: ArrayList<String>,
        recommendation: ArrayList<String>,
        textLabel: String = "",
        textType: Int = -1,
        textModel: String = "",
        textScanned: Boolean = false,
        urlResultsJson: String = "",
        onDismiss: () -> Unit = {}
    ) {
        Handler(Looper.getMainLooper()).post {
            try {
                dismiss()

                val urlResults = parseUrlResults(urlResultsJson)
                val hasDangerUrl = urlResults.any { it.level == "dangerous" }
                val hasWarnUrl   = urlResults.any { it.level == "warning" }
                val isTextDanger = textLabel == "NGUY HIEM" || textLabel == "NGUY HIỂM"
                val isDangerous  = hasDangerUrl || isTextDanger
                val isWarning    = !isDangerous && hasWarnUrl

                val accentColor = when {
                    isDangerous -> dangerColor
                    isWarning   -> warningColor
                    else        -> successColor
                }

                val root = LinearLayout(context).apply {
                    orientation = LinearLayout.VERTICAL
                    setBackgroundColor(bgColor)
                }

                // ── Header ──
                root.addView(buildHeader(isDangerous, isWarning, accentColor))

                val scroll = ScrollView(context).apply {
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f
                    )
                }
                val content = LinearLayout(context).apply {
                    orientation = LinearLayout.VERTICAL
                    setPadding(dp(16), dp(16), dp(16), dp(4))
                }

                // ── Text section ──
                if (textScanned) {
                    content.addView(buildTextSection(isTextDanger, textType, textModel))
                    if (urlResults.isNotEmpty()) content.addView(spacer(dp(12)))
                }

                // ── URL section ──
                if (urlResults.isNotEmpty()) {
                    content.addView(buildUrlSection(urlResults, hasDangerUrl, hasWarnUrl))
                }

                // ── No data ──
                if (!textScanned && urlResults.isEmpty()) {
                    content.addView(buildNoData())
                }

                scroll.addView(content)
                root.addView(scroll)

                // ── Close button ──
                root.addView(buildCloseButton(accentColor) {
                    dismiss()
                    onDismiss()
                })

                // Rounded top corners
                val shape = GradientDrawable()
                shape.cornerRadii = floatArrayOf(dp(24).toFloat(), dp(24).toFloat(), dp(24).toFloat(), dp(24).toFloat(), 0f, 0f, 0f, 0f)
                shape.setColor(bgColor)
                root.background = shape

                popupView = root
                windowManager.addView(popupView, createWindowParams())
                isShowing = true

            } catch (e: Exception) {
                android.util.Log.e("ScanResultPopup", "Error showing popup: ${e.message}", e)
            }
        }
    }

    private fun buildHeader(isDangerous: Boolean, isWarning: Boolean, accentColor: Int): View {
        val headerTitle = when {
            isDangerous -> "Phát hiện mối đe dọa"
            isWarning   -> "Cần chú ý"
            else        -> "Nội dung an toàn"
        }
        val headerBadge = when {
            isDangerous -> "NGUY HIỂM"
            isWarning   -> "CẢNH BÁO"
            else        -> "AN TOÀN"
        }
        val headerIcon = when {
            isDangerous -> "✗"
            isWarning   -> "!"
            else        -> "✓"
        }

        val startColor = when {
            isDangerous -> Color.parseColor("#CC2929")
            isWarning   -> Color.parseColor("#E07B00")
            else        -> Color.parseColor("#1A8A4A")
        }
        val endColor = when {
            isDangerous -> Color.parseColor("#FF5252")
            isWarning   -> Color.parseColor("#FFAA33")
            else        -> Color.parseColor("#34C77B")
        }

        val grad = GradientDrawable(GradientDrawable.Orientation.TL_BR, intArrayOf(startColor, endColor))
        grad.cornerRadii = floatArrayOf(dp(24).toFloat(), dp(24).toFloat(), dp(24).toFloat(), dp(24).toFloat(), 0f, 0f, 0f, 0f)

        return LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(20), dp(20), dp(20), dp(20))
            background = grad

            // Icon circle
            addView(LinearLayout(context).apply {
                gravity = Gravity.CENTER
                val size = dp(52)
                layoutParams = LinearLayout.LayoutParams(size, size)
                val circle = GradientDrawable()
                circle.shape = GradientDrawable.OVAL
                circle.setColor(Color.argb(50, 255, 255, 255))
                circle.setStroke(dp(2), Color.argb(76, 255, 255, 255))
                background = circle
                addView(TextView(context).apply {
                    text = headerIcon
                    textSize = 22f
                    setTextColor(Color.WHITE)
                    setTypeface(null, Typeface.BOLD)
                })
            })

            addView(spacer(dp(14), horizontal = true))

            // Title + badge
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)

                addView(TextView(context).apply {
                    text = headerTitle
                    textSize = 17f
                    setTextColor(Color.WHITE)
                    setTypeface(null, Typeface.BOLD)
                })
                addView(spacer(dp(5)))
                addView(LinearLayout(context).apply {
                    val badgeBg = GradientDrawable()
                    badgeBg.cornerRadius = dp(99).toFloat()
                    badgeBg.setColor(Color.argb(50, 255, 255, 255))
                    background = badgeBg
                    setPadding(dp(10), dp(3), dp(10), dp(3))
                    addView(TextView(context).apply {
                        text = headerBadge
                        textSize = 11f
                        setTextColor(Color.WHITE)
                        setTypeface(null, Typeface.BOLD)
                        letterSpacing = 0.1f
                    })
                })
            })
        }
    }

    private fun buildTextSection(isDanger: Boolean, textType: Int, textModel: String): View {
        val color = if (isDanger) dangerColor else successColor
        val bgCol = if (isDanger) Color.argb(20, 204, 41, 41) else Color.argb(20, 26, 138, 74)
        val statusText = if (isDanger) "Nội dung nguy hiểm" else "An toàn"
        val icon = if (isDanger) "✗" else "✓"

        return buildCard(color, bgCol, "Phân tích nội dung văn bản") {
            // Status row
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                addView(TextView(context).apply {
                    text = icon; textSize = 18f; setTextColor(color)
                    layoutParams = LinearLayout.LayoutParams(dp(24), dp(24)).apply { setMargins(0, 0, dp(8), 0) }
                    gravity = Gravity.CENTER
                })
                addView(TextView(context).apply {
                    text = statusText; textSize = 14f; setTextColor(color); setTypeface(null, Typeface.BOLD)
                })
            })
            // Type
            if (textType >= 0) {
                addView(spacer(dp(8)))
                addView(buildInfoRow("Loại", getTextTypeLabel(textType)))
            }
            // Model
            if (textModel.isNotEmpty()) {
                addView(spacer(dp(4)))
                addView(buildInfoRow("Model", textModel))
            }
        }
    }

    private fun buildUrlSection(urlResults: List<UrlResult>, hasDanger: Boolean, hasWarn: Boolean): View {
        val color = when {
            hasDanger -> dangerColor
            hasWarn   -> warningColor
            else      -> successColor
        }
        val bgCol = when {
            hasDanger -> Color.argb(20, 204, 41, 41)
            hasWarn   -> Color.argb(20, 224, 123, 0)
            else      -> Color.argb(20, 26, 138, 74)
        }
        val statusText = when {
            hasDanger -> "${urlResults.count { it.level == "dangerous" }} link nguy hiểm"
            hasWarn   -> "${urlResults.count { it.level == "warning" }} link cần chú ý"
            else      -> "Tất cả link an toàn"
        }
        val icon = when {
            hasDanger -> "✗"
            hasWarn   -> "!"
            else      -> "✓"
        }

        return buildCard(color, bgCol, "Phân tích đường dẫn (${urlResults.size})") {
            // Summary row
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                addView(TextView(context).apply {
                    text = icon; textSize = 18f; setTextColor(color)
                    layoutParams = LinearLayout.LayoutParams(dp(24), dp(24)).apply { setMargins(0, 0, dp(8), 0) }
                    gravity = Gravity.CENTER
                })
                addView(TextView(context).apply {
                    text = statusText; textSize = 14f; setTextColor(color); setTypeface(null, Typeface.BOLD)
                })
            })
            addView(spacer(dp(10)))
            // URL rows
            urlResults.forEach { addView(buildUrlRow(it)) }
        }
    }

    private fun buildUrlRow(url: UrlResult): View {
        val color = when (url.level) {
            "dangerous" -> dangerColor
            "warning"   -> warningColor
            else        -> successColor
        }
        val icon = when (url.level) {
            "dangerous" -> "✗"
            "warning"   -> "!"
            else        -> "✓"
        }
        val rowBg = GradientDrawable()
        rowBg.cornerRadius = dp(8).toFloat()
        rowBg.setColor(Color.argb(178, 255, 255, 255))
        rowBg.setStroke(dp(1), Color.argb(38, Color.red(color), Color.green(color), Color.blue(color)))

        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(10), dp(10), dp(10), dp(10))
            background = rowBg
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(0, 0, 0, dp(8)) }

            // URL + confidence
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                addView(TextView(context).apply {
                    text = icon; textSize = 14f; setTextColor(color)
                    layoutParams = LinearLayout.LayoutParams(dp(20), LinearLayout.LayoutParams.WRAP_CONTENT).apply { setMargins(0, 0, dp(6), 0) }
                })
                addView(TextView(context).apply {
                    text = url.url; textSize = 11f; setTextColor(Color.parseColor("#616161"))
                    maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                    typeface = Typeface.MONOSPACE
                })
                addView(spacer(dp(6), horizontal = true))
                addView(buildBadge("${(url.confidence * 100).toInt()}%", color))
            })

            // typeDomain
            if (url.typeDomain.isNotEmpty()) {
                addView(spacer(dp(4)))
                addView(buildInfoRow("Loại", url.typeDomain))
            }
            // apiResult
            addView(spacer(dp(2)))
            addView(buildInfoRow("Mã", getUrlResultLabel(url.apiResult)))
            // notes
            url.notes.take(2).forEach { note ->
                addView(spacer(dp(2)))
                addView(buildInfoRow("Ghi chú", note))
            }
        }
    }

    private fun buildCard(color: Int, bgCol: Int, sectionLabel: String, block: LinearLayout.() -> Unit): View {
        val cardShape = GradientDrawable()
        cardShape.cornerRadius = dp(12).toFloat()
        cardShape.setColor(bgCol)
        cardShape.setStroke(dp(1), Color.argb(51, Color.red(color), Color.green(color), Color.blue(color)))

        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            background = cardShape
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT
            )

            // Section header
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setPadding(dp(14), dp(12), dp(14), 0)

                val iconBg = GradientDrawable()
                iconBg.cornerRadius = dp(6).toFloat()
                iconBg.setColor(Color.argb(38, Color.red(color), Color.green(color), Color.blue(color)))
                addView(TextView(context).apply {
                    text = "■"; textSize = 10f; setTextColor(color)
                    setPadding(dp(5), dp(5), dp(5), dp(5))
                    background = iconBg
                })
                addView(spacer(dp(8), horizontal = true))
                addView(TextView(context).apply {
                    text = sectionLabel; textSize = 11f
                    setTextColor(Color.parseColor("#9E9E9E")); setTypeface(null, Typeface.BOLD)
                    letterSpacing = 0.03f
                })
            })

            // Content
            addView(LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(dp(14), dp(10), dp(14), dp(14))
                block()
            })
        }
    }

    private fun buildInfoRow(label: String, value: String): View {
        return LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            addView(TextView(context).apply {
                text = "$label: "; textSize = 11f; setTextColor(Color.parseColor("#BDBDBD"))
            })
            addView(TextView(context).apply {
                text = value; textSize = 11f; setTextColor(Color.parseColor("#757575"))
                maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            })
        }
    }

    private fun buildBadge(text: String, color: Int): View {
        val bg = GradientDrawable()
        bg.cornerRadius = dp(99).toFloat()
        bg.setColor(Color.argb(30, Color.red(color), Color.green(color), Color.blue(color)))
        bg.setStroke(dp(1), Color.argb(76, Color.red(color), Color.green(color), Color.blue(color)))
        return TextView(context).apply {
            this.text = text; textSize = 10f; setTextColor(color); setTypeface(null, Typeface.BOLD)
            setPadding(dp(7), dp(2), dp(7), dp(2))
            background = bg
        }
    }

    private fun buildNoData(): View {
        val bg = GradientDrawable()
        bg.cornerRadius = dp(12).toFloat()
        bg.setColor(Color.parseColor("#FAFAFA"))
        return LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(16), dp(16), dp(16), dp(16))
            background = bg
            addView(TextView(context).apply {
                text = "i"; textSize = 16f; setTextColor(Color.parseColor("#BDBDBD"))
                layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply { setMargins(0, 0, dp(10), 0) }
            })
            addView(TextView(context).apply {
                text = "Không có nội dung để phân tích"; textSize = 13f; setTextColor(Color.parseColor("#9E9E9E"))
            })
        }
    }

    private fun buildCloseButton(accentColor: Int, onClick: () -> Unit): View {
        val bg = GradientDrawable()
        bg.cornerRadius = dp(12).toFloat()
        bg.setColor(accentColor)
        return Button(context).apply {
            text = "Đóng"
            textSize = 15f
            setTextColor(Color.WHITE)
            setTypeface(null, Typeface.BOLD)
            background = bg
            elevation = 0f
            stateListAnimator = null
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(46)
            ).apply { setMargins(dp(16), dp(12), dp(16), dp(16)) }
            setOnClickListener { onClick() }
        }
    }

    private fun spacer(size: Int, horizontal: Boolean = false): View {
        return View(context).apply {
            layoutParams = if (horizontal)
                LinearLayout.LayoutParams(size, LinearLayout.LayoutParams.MATCH_PARENT)
            else
                LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, size)
        }
    }

    private fun dp(value: Int): Int {
        return (value * context.resources.displayMetrics.density).toInt()
    }

    private fun parseUrlResults(json: String): List<UrlResult> {
        if (json.isEmpty()) return emptyList()
        return try {
            val arr = JSONArray(json)
            (0 until arr.length()).map { i ->
                val obj = arr.getJSONObject(i)
                val notesArr = obj.optJSONArray("notes")
                val notes = if (notesArr != null) (0 until notesArr.length()).map { notesArr.getString(it) } else emptyList()
                UrlResult(
                    url = obj.optString("url"),
                    level = obj.optString("level", "safe"),
                    confidence = obj.optDouble("confidence", 0.9),
                    typeDomain = obj.optString("typeDomain"),
                    apiResult = obj.optInt("apiResult", 0),
                    notes = notes
                )
            }
        } catch (e: Exception) {
            android.util.Log.e("ScanResultPopup", "Error parsing urlResults: ${e.message}")
            emptyList()
        }
    }

    private fun getTextTypeLabel(type: Int): String = when (type) {
        0 -> "Nội dung bình thường"
        1 -> "Lừa đảo tài chính"
        2 -> "Giả mạo cơ quan"
        3 -> "Lừa đảo trúng thưởng"
        4 -> "Lừa đảo tình cảm"
        5 -> "Lừa đảo đầu tư"
        else -> "Loại $type"
    }

    private fun getUrlResultLabel(result: Int): String = when (result) {
        0  -> "An toàn (0)"
        1  -> "Nguy hiểm (1)"
        21 -> "Tin tức chưa cấp phép (21)"
        else -> "Mã $result"
    }

    fun dismiss() {
        try {
            if (isShowing && popupView != null) {
                windowManager.removeView(popupView)
                popupView = null
                isShowing = false
            }
        } catch (e: Exception) {
            android.util.Log.e("ScanResultPopup", "Error dismissing: ${e.message}")
        }
    }

    private fun createWindowParams() = WindowManager.LayoutParams(
        (context.resources.displayMetrics.widthPixels * 0.92).toInt(),
        (context.resources.displayMetrics.heightPixels * 0.75).toInt(),
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else
            WindowManager.LayoutParams.TYPE_PHONE,
        WindowManager.LayoutParams.FLAG_DIM_BEHIND or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
        PixelFormat.TRANSLUCENT
    ).apply {
        gravity = Gravity.CENTER
        dimAmount = 0.6f
    }
}
