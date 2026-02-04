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
        private val URL_PATTERN = Pattern.compile(
            "(?i)\\b(?:https?://|www\\.|[a-z0-9.-]+\\.[a-z]{2,})(?:[^\\s<>\"{}|\\\\^`\\[\\]]*[^\\s<>\"{}|\\\\^`\\[\\].,;:!?])?",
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
            val fullText = allText.toString().trim()
            
            // Scan for links
            val links = scanScreenForLinks(rootNode)
            
            // Create text without links
            var textWithoutLinks = fullText
            links.forEach { link ->
                textWithoutLinks = textWithoutLinks.replace(link.url, "link")
            }
            
            // Get context around links (100 characters around each link)
            val contextAroundLinks = getContextAroundAllLinks(fullText, links)
            
            android.util.Log.d(TAG, "✅ Full content scan completed")
            android.util.Log.d(TAG, "   Full text length: ${fullText.length}")
            android.util.Log.d(TAG, "   Links found: ${links.size}")
            android.util.Log.d(TAG, "   Context length: ${contextAroundLinks.length}")
            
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
     * Collect all text from accessibility nodes recursively
     */
    private fun collectAllText(node: AccessibilityNodeInfo, textBuilder: StringBuilder) {
        try {
            // Get text from current node
            val nodeText = node.text?.toString()
            if (!nodeText.isNullOrEmpty()) {
                textBuilder.append(nodeText).append(" ")
            }
            
            // Get content description
            val contentDesc = node.contentDescription?.toString()
            if (!contentDesc.isNullOrEmpty()) {
                textBuilder.append(contentDesc).append(" ")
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
            android.util.Log.d(TAG, "🔍 Starting screen scan for links...")
            scanNodeRecursively(rootNode, links)
            android.util.Log.d(TAG, "✅ Screen scan completed. Found ${links.size} links")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error during screen scan: ${e.message}", e)
        }
        
        return links
    }
    
    /**
     * Recursively scan accessibility nodes for text containing URLs
     */
    private fun scanNodeRecursively(node: AccessibilityNodeInfo, links: MutableList<ScannedLink>) {
        try {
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
                    scanNodeRecursively(it, links)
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