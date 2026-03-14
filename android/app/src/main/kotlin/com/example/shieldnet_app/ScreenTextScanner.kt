package com.example.shieldnet_app

import android.accessibilityservice.AccessibilityService
import android.graphics.Rect
import android.view.accessibility.AccessibilityNodeInfo
import java.util.regex.Pattern

/**
 * Scanner to extract links from screen content using AccessibilityService
 */
class ScreenTextScanner {
    
    companion object {
        private const val TAG = "ScreenTextScanner"
        
        // URL regex pattern to detect links
        // Requires explicit http/https/www prefix to avoid matching filenames like "file.pdf"
        private val URL_PATTERN = Pattern.compile(
            "(?i)\\b(?:https?://|www\\.)(?:[^\\s<>\"{}|\\\\^`\\[\\]]*[^\\s<>\"{}|\\\\^`\\[\\].,;:!?])?",
            Pattern.CASE_INSENSITIVE
        )

        // UI noise: single short words that are navigation/action labels
        private val UI_NOISE_WORDS = setOf(
            // Navigation
            "back", "search", "sent", "today", "yesterday", "forward",
            "reply", "more", "open", "close", "cancel", "ok", "done",
            "send", "share", "copy", "delete", "edit", "select", "all",
            "home", "menu", "next", "previous", "navigate", "tab",
            // Media & Files
            "media", "files", "links", "collection", "gallery", "camera",
            "emoji", "sticker", "gif", "audio", "video", "document",
            "photo", "photos", "image", "images", "attachment", "voice",
            // Messaging
            "message", "messages", "chat", "chats", "call", "calls",
            "contacts", "settings", "profile", "status", "info",
            "read", "unread", "mute", "archive", "pin", "star",
            "texts", "keyboard", "inbox", "outbox", "drafts",
            // Composite UI labels
            "my documents", "my files", "recent", "favorites",
            "view more", "show more", "see all", "see more",
            "open emoji keyboard", "open voice message", "open gallery",
            "open more attachment", "view more information",
            "all texts", "all media", "all files", "all links",
            // Vietnamese UI labels
            "tìm kiếm", "gửi", "chia sẻ", "sao chép", "xoá",
            "quay lại", "tiếp", "xong", "huỷ", "thêm",
            "tin nhắn", "cuộc gọi", "danh bạ", "cài đặt",
            "hồ sơ", "trạng thái", "ảnh", "tệp", "liên kết",
            "bàn phím", "biểu tượng cảm xúc", "nhãn dán",
        )

        // File extension pattern: "filename.ext • size" or just "filename.ext"
        private val FILE_METADATA_PATTERN = Pattern.compile(
            "\\S+\\.(?:pdf|docx?|xlsx?|pptx?|zip|rar|apk|mp4|mp3|jpg|jpeg|png|gif)(?:\\s*[•·]\\s*[\\d.,]+\\s*(?:KB|MB|GB))?",
            Pattern.CASE_INSENSITIVE
        )

        // Timestamp pattern: "11:07", "07:46", "Today", "Yesterday", "Sent", "Delivered", "Read"
        private val TIMESTAMP_PATTERN = Pattern.compile(
            "\\b(?:\\d{1,2}:\\d{2}(?:\\s*[AP]M)?|Today|Yesterday|Sent|Delivered|Read|Seen)\\b",
            Pattern.CASE_INSENSITIVE
        )
    }
    
    /**
     * Data class for scanned link with position
     */
    data class ScannedLink(
        val url: String,
        val context: String = "",
        val position: Rect = Rect()
    )
    
    /**
     * Data class for full content scan result
     */
    data class FullContentScanResult(
        val fullText: String,           // Toàn bộ text trên màn hình
        val links: List<ScannedLink>,   // Danh sách URLs tìm được
        val textWithoutLinks: String,   // Text đã loại bỏ URLs
        val contextAroundLinks: String  // Text xung quanh URLs (100 chữ)
    )
    
    /**
     * Clean raw screen text before sending to API.
     * Removes UI noise: navigation labels, file metadata, timestamps, action buttons.
     * Keeps only meaningful message/content text.
     */
    fun cleanTextForAnalysis(rawText: String): String {
        var text = rawText

        // 1. Remove file metadata lines (e.g. "Bài tập Tuần 4.docx\nDOCX • 15 KB")
        text = FILE_METADATA_PATTERN.matcher(text).replaceAll("")

        // 2. Remove timestamps and status words
        text = TIMESTAMP_PATTERN.matcher(text).replaceAll("")

        // 3. Split into lines, filter out noise lines
        val lines = text.split("\n", "\r\n", "\r")
        val cleanLines = lines.filter { line ->
            val trimmed = line.trim()
            when {
                trimmed.isEmpty() -> false
                trimmed.length <= 2 -> false  // single chars / icons
                // Drop lines that are purely UI noise words (exact match)
                UI_NOISE_WORDS.contains(trimmed.lowercase()) -> false
                // Drop lines that look like UI navigation (short, all-ASCII, no punctuation)
                isUiNavLine(trimmed) -> false
                // Drop lines that are just 1-2 English words and ≤20 chars (likely UI label)
                isShortEnglishLabel(trimmed) -> false
                else -> true
            }
        }

        // 4. Join, collapse whitespace
        text = cleanLines.joinToString(" ")
        text = text.replace(Regex("\\s{2,}"), " ").trim()

        android.util.Log.d(TAG, "🧹 Text cleaned: ${rawText.length} → ${text.length} chars")
        return text
    }

    /**
     * Check if a line is likely a short English UI label (e.g. "Open Gallery", "View More")
     * These are 1-3 English words, no Vietnamese, no sentence punctuation, ≤40 chars.
     */
    private fun isShortEnglishLabel(line: String): Boolean {
        if (line.length > 40) return false
        val words = line.trim().split(Regex("\\s+"))
        if (words.size > 3) return false
        // If any word contains Vietnamese characters → real content, keep it
        val vietnamesePattern = Regex("[àáâãèéêìíòóôõùúýăđơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ]", RegexOption.IGNORE_CASE)
        if (vietnamesePattern.containsMatchIn(line)) return false
        // Contains sentence punctuation → likely real content
        if (line.contains(Regex("[.!?,;:]")) ) return false
        // All words are short and ASCII → likely UI label
        return words.all { it.length <= 15 && it.matches(Regex("[A-Za-z0-9]+")) }
    }

    /**
     * Heuristic: a line is a UI nav bar if it has ≤5 short words, all ASCII/title-case,
     * no sentence punctuation, and no Vietnamese characters.
     */
    private fun isUiNavLine(line: String): Boolean {
        if (line.length > 80) return false
        val words = line.trim().split(Regex("\\s+"))
        if (words.size > 6) return false
        // If any word contains Vietnamese characters → real content, keep it
        val vietnamesePattern = Regex("[àáâãèéêìíòóôõùúýăđơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ]", RegexOption.IGNORE_CASE)
        if (vietnamesePattern.containsMatchIn(line)) return false
        // Contains sentence-ending punctuation → likely real content
        if (line.contains(Regex("[.!?]")) ) return false
        // All words short (≤15 chars) and ASCII only
        return words.all { it.length <= 15 && it.matches(Regex("[A-Za-z0-9@#]+")) }
    }

    /**
     * Scan current screen for both content and links
     */
    fun scanScreenForFullContent(rootNode: AccessibilityNodeInfo?): FullContentScanResult {
        if (rootNode == null) {
            android.util.Log.w(TAG, "Root node is null, cannot scan")
            return FullContentScanResult("", emptyList(), "", "")
        }
        
        try {
            android.util.Log.d(TAG, "🔍 Starting full content scan...")
            
            // Collect all text from screen
            val allText = StringBuilder()
            collectAllText(rootNode, allText)
            val rawText = allText.toString().trim()

            // Clean text: remove UI noise before analysis
            val fullText = cleanTextForAnalysis(rawText)
            
            // Scan for links (visible only)
            val links = scanScreenForLinks(rootNode)
            
            // Create text without links
            var textWithoutLinks = fullText
            links.forEach { link ->
                textWithoutLinks = textWithoutLinks.replace(link.url, "link")
            }
            textWithoutLinks = textWithoutLinks.replace(Regex("\\s{2,}"), " ").trim()
            
            // Get context around links (100 characters around each link)
            val contextAroundLinks = getContextAroundAllLinks(fullText, links)
            
            android.util.Log.d(TAG, "✅ Full content scan completed")
            android.util.Log.d(TAG, "   Raw text length: ${rawText.length} → Cleaned: ${fullText.length}")
            android.util.Log.d(TAG, "   Links found: ${links.size}")
            android.util.Log.d(TAG, "━━━ CLEANED TEXT SENT TO API ━━━")
            android.util.Log.d(TAG, fullText.take(1000))
            android.util.Log.d(TAG, "━━━ TEXT WITHOUT LINKS ━━━")
            android.util.Log.d(TAG, textWithoutLinks.take(1000))
            android.util.Log.d(TAG, "🔗 LINKS (${links.size}): ${links.map { it.url }}")
            
            return FullContentScanResult(
                fullText = fullText,
                links = links,
                textWithoutLinks = textWithoutLinks,
                contextAroundLinks = contextAroundLinks
            )
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error during full content scan: ${e.message}", e)
            return FullContentScanResult("", emptyList(), "", "")
        }
    }
    
    /**
     * Collect all text from accessibility nodes recursively.
     * Skips UI-only nodes (buttons, image buttons, checkboxes, scroll bars, tabs, toolbars)
     * to reduce noise in the extracted text.
     */
    private fun collectAllText(node: AccessibilityNodeInfo, textBuilder: StringBuilder) {
        try {
            // Skip UI-only node types that never contain meaningful user content
            val className = node.className?.toString() ?: ""
            val skipNodeTypes = listOf(
                "android.widget.Button",
                "android.widget.ImageButton",
                "android.widget.ImageView",
                "android.widget.CheckBox",
                "android.widget.Switch",
                "android.widget.ToggleButton",
                "android.widget.RadioButton",
                "android.widget.SeekBar",
                "android.widget.ProgressBar",
                "android.widget.Spinner",
                "android.widget.Toolbar",
                "android.widget.TabWidget",
                "android.widget.ScrollView",
                "android.widget.HorizontalScrollView",
                "androidx.appcompat.widget.Toolbar",
                "com.google.android.material.tabs.TabLayout",
                "com.google.android.material.bottomnavigation.BottomNavigationView",
                "com.google.android.material.navigation.NavigationView",
                "com.google.android.material.floatingactionbutton.FloatingActionButton",
            )
            
            if (skipNodeTypes.any { className.contains(it, ignoreCase = true) }) {
                return // Skip this node entirely (including children)
            }

            // Also skip nodes marked as clickable buttons or non-text-interactive elements
            // but DO keep clickable TextViews (links) and EditTexts
            val isButton = node.isClickable && 
                !className.contains("TextView", ignoreCase = true) && 
                !className.contains("EditText", ignoreCase = true) &&
                !className.contains("RecyclerView", ignoreCase = true) &&
                !className.contains("ListView", ignoreCase = true) &&
                !className.contains("ViewGroup", ignoreCase = true) &&
                !className.contains("Layout", ignoreCase = true)
            
            if (isButton && node.childCount == 0) {
                return // Skip leaf-level clickable nodes that aren't TextViews
            }

            // Get text from current node (skip contentDescription as it's for screen readers)
            val nodeText = node.text?.toString()
            if (!nodeText.isNullOrEmpty()) {
                textBuilder.append(nodeText).append(" ")
            }
            
            // Recursively collect from child nodes
            for (i in 0 until node.childCount) {
                val child = node.getChild(i)
                child?.let { 
                    collectAllText(it, textBuilder)
                    it.recycle()
                }
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error collecting text from node: ${e.message}")
        }
    }
    
    /**
     * Get context text around all links (100 characters around each)
     */
    private fun getContextAroundAllLinks(fullText: String, links: List<ScannedLink>): String {
        if (links.isEmpty()) return ""
        
        val contextBuilder = StringBuilder()
        val contextLength = 100 // 100 characters around each link
        
        links.forEach { link ->
            val linkIndex = fullText.indexOf(link.url)
            if (linkIndex != -1) {
                val contextStart = maxOf(0, linkIndex - contextLength)
                val contextEnd = minOf(fullText.length, linkIndex + link.url.length + contextLength)
                
                var context = fullText.substring(contextStart, contextEnd).trim()
                // Replace URL with "link" in context
                context = context.replace(link.url, "link")
                // Clean up
                context = context.replace(Regex("\\s+"), " ")
                context = context.replace(Regex("[\\r\\n]+"), " ")
                
                if (contextBuilder.isNotEmpty()) {
                    contextBuilder.append(" | ")
                }
                contextBuilder.append(context)
            }
        }
        
        return contextBuilder.toString()
    }
    fun scanScreenForLinks(rootNode: AccessibilityNodeInfo?): List<ScannedLink> {
        val links = mutableListOf<ScannedLink>()
        
        if (rootNode == null) {
            android.util.Log.w(TAG, "Root node is null, cannot scan")
            return links
        }
        
        try {
            android.util.Log.d(TAG, "🔍 Starting screen scan for links (visible only)...")

            // Get screen height to filter only visible nodes
            val screenRect = getScreenRect(rootNode)
            android.util.Log.d(TAG, "📐 Screen bounds: $screenRect")

            scanNodeRecursively(rootNode, links, screenRect)
            android.util.Log.d(TAG, "✅ Screen scan completed. Found ${links.size} visible links")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error during screen scan: ${e.message}", e)
        }
        
        return links
    }

    /**
     * =================   Get the visible screen rect from the root node bounds    =================
     */
    private fun getScreenRect(rootNode: AccessibilityNodeInfo): Rect {
        val rootBounds = Rect()
        rootNode.getBoundsInScreen(rootBounds)
        // Use root node bounds as the visible screen area
        return if (rootBounds.isEmpty) Rect(0, 0, 1080, 1920) else rootBounds
    }
    
    /**
     * Recursively scan accessibility nodes for text containing URLs
     * Only processes nodes that are visible within the screen bounds
     */
    private fun scanNodeRecursively(node: AccessibilityNodeInfo, links: MutableList<ScannedLink>, screenRect: Rect) {
        try {
            // Get node bounds and check if it's within the visible screen
            val nodeBounds = Rect()
            node.getBoundsInScreen(nodeBounds)

            // Skip nodes that are completely outside the visible screen area
            if (!Rect.intersects(nodeBounds, screenRect)) {
                return
            }

            // Check current node for text content
            val nodeText = node.text?.toString()
            if (!nodeText.isNullOrEmpty()) {
                extractLinksFromText(nodeText, node, links)
            }
            
            // Check content description
            val contentDesc = node.contentDescription?.toString()
            if (!contentDesc.isNullOrEmpty()) {
                extractLinksFromText(contentDesc, node, links)
            }
            
            // Recursively check child nodes
            for (i in 0 until node.childCount) {
                val child = node.getChild(i)
                child?.let { 
                    scanNodeRecursively(it, links, screenRect)
                    it.recycle() // Important: recycle to prevent memory leaks
                }
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error scanning node: ${e.message}")
        }
    }
    
    /**
     * Extract URLs from text using regex pattern
     */
    private fun extractLinksFromText(text: String, node: AccessibilityNodeInfo, links: MutableList<ScannedLink>) {
        val matcher = URL_PATTERN.matcher(text)
        
        while (matcher.find()) {
            var url = matcher.group()
            
            // Normalize URL (add https:// if missing)
            if (!url.startsWith("http://") && !url.startsWith("https://")) {
                url = "https://$url"
            }
            
            // Get node position
            val rect = Rect()
            node.getBoundsInScreen(rect)
            
            // Get context (surrounding text)
            val context = getContextAroundUrl(text, matcher.start(), matcher.end())
            
            val scannedLink = ScannedLink(
                url = url,
                context = context,
                position = rect
            )
            
            // Avoid duplicates
            if (!links.any { it.url == url }) {
                links.add(scannedLink)
                android.util.Log.d(TAG, "🔗 Found link: $url")
                android.util.Log.d(TAG, "   Context: $context")
                android.util.Log.d(TAG, "   Position: $rect")
            }
        }
    }
    
    /**
     * Get context text around the URL for better understanding
     * Replace the actual URL with "link" to make context more concise
     */
    private fun getContextAroundUrl(text: String, startIndex: Int, endIndex: Int): String {
        val contextLength = 100// Characters before and after URL
        
        val contextStart = maxOf(0, startIndex - contextLength)
        val contextEnd = minOf(text.length, endIndex + contextLength)
        
        var context = text.substring(contextStart, contextEnd).trim()
        
        // Replace the URL part with "link" for cleaner context
        val urlPart = text.substring(startIndex, endIndex)
        context = context.replace(urlPart, "link")
        
        // Clean up context
        context = context.replace(Regex("\\s+"), " ") // Multiple spaces to single
        context = context.replace(Regex("[\\r\\n]+"), " ") // Newlines to space
        
        return context
    }
}