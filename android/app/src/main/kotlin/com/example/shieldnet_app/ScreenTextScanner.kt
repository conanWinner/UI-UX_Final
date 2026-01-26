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
     * Scan current screen for links using AccessibilityService
     */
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
     */
    private fun getContextAroundUrl(text: String, startIndex: Int, endIndex: Int): String {
        val contextLength = 50 // Characters before and after URL
        
        val contextStart = maxOf(0, startIndex - contextLength)
        val contextEnd = minOf(text.length, endIndex + contextLength)
        
        var context = text.substring(contextStart, contextEnd).trim()
        
        // Clean up context
        context = context.replace(Regex("\\s+"), " ") // Multiple spaces to single
        context = context.replace(Regex("[\\r\\n]+"), " ") // Newlines to space
        
        return context
    }
}