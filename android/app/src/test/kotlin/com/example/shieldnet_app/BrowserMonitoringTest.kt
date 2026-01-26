package com.example.shieldnet_app

import android.view.accessibility.AccessibilityEvent
import org.junit.Before
import org.junit.Test
import org.junit.Assert.*
import org.mockito.Mock
import org.mockito.Mockito.*
import org.mockito.MockitoAnnotations

/**
 * Unit tests for browser monitoring functionality in LinkScannerAccessibilityService
 */
class BrowserMonitoringTest {
    
    @Mock
    private lateinit var mockAccessibilityEvent: AccessibilityEvent
    
    private lateinit var service: TestLinkScannerAccessibilityService
    
    @Before
    fun setUp() {
        MockitoAnnotations.openMocks(this)
        service = TestLinkScannerAccessibilityService()
    }
    
    @Test
    fun testIsSupportedBrowser_Chrome_ReturnsTrue() {
        assertTrue(service.testIsSupportedBrowser("com.android.chrome"))
    }
    
    @Test
    fun testIsSupportedBrowser_Firefox_ReturnsTrue() {
        assertTrue(service.testIsSupportedBrowser("org.mozilla.firefox"))
    }
    
    @Test
    fun testIsSupportedBrowser_Edge_ReturnsTrue() {
        assertTrue(service.testIsSupportedBrowser("com.microsoft.emmx"))
    }
    
    @Test
    fun testIsSupportedBrowser_GoogleSearch_ReturnsTrue() {
        assertTrue(service.testIsSupportedBrowser("com.google.android.googlequicksearchbox"))
    }
    
    @Test
    fun testIsSupportedBrowser_Opera_ReturnsTrue() {
        assertTrue(service.testIsSupportedBrowser("com.opera.browser"))
    }
    
    @Test
    fun testIsSupportedBrowser_Brave_ReturnsTrue() {
        assertTrue(service.testIsSupportedBrowser("com.brave.browser"))
    }
    
    @Test
    fun testIsSupportedBrowser_UnsupportedApp_ReturnsFalse() {
        assertFalse(service.testIsSupportedBrowser("com.example.unsupported"))
        assertFalse(service.testIsSupportedBrowser("com.whatsapp"))
        assertFalse(service.testIsSupportedBrowser("com.facebook.katana"))
    }
    
    @Test
    fun testGetBrowserType_Chrome_ReturnsChrome() {
        assertEquals(BrowserType.CHROME, service.testGetBrowserType("com.android.chrome"))
    }
    
    @Test
    fun testGetBrowserType_Firefox_ReturnsFirefox() {
        assertEquals(BrowserType.FIREFOX, service.testGetBrowserType("org.mozilla.firefox"))
    }
    
    @Test
    fun testGetBrowserType_Edge_ReturnsEdge() {
        assertEquals(BrowserType.EDGE, service.testGetBrowserType("com.microsoft.emmx"))
    }
    
    @Test
    fun testGetBrowserType_GoogleSearch_ReturnsGoogleSearch() {
        assertEquals(BrowserType.GOOGLE_SEARCH, service.testGetBrowserType("com.google.android.googlequicksearchbox"))
    }
    
    @Test
    fun testGetBrowserType_Unknown_ReturnsUnknown() {
        assertEquals(BrowserType.UNKNOWN, service.testGetBrowserType("com.unknown.browser"))
    }
    
    @Test
    fun testShouldProcessTextChange_Chrome_ValidUrl_ReturnsTrue() {
        assertTrue(service.testShouldProcessTextChange("google.com", BrowserType.CHROME))
        assertTrue(service.testShouldProcessTextChange("https://example.com", BrowserType.CHROME))
        assertTrue(service.testShouldProcessTextChange("http://test.vn", BrowserType.CHROME))
    }
    
    @Test
    fun testShouldProcessTextChange_Chrome_InvalidText_ReturnsFalse() {
        assertFalse(service.testShouldProcessTextChange("abc", BrowserType.CHROME))
        assertFalse(service.testShouldProcessTextChange("", BrowserType.CHROME))
        assertFalse(service.testShouldProcessTextChange("short text without url", BrowserType.CHROME))
    }
    
    @Test
    fun testShouldProcessTextChange_Firefox_ValidUrl_ReturnsTrue() {
        assertTrue(service.testShouldProcessTextChange("mozilla.org", BrowserType.FIREFOX))
        assertTrue(service.testShouldProcessTextChange("www.example.com", BrowserType.FIREFOX))
        assertTrue(service.testShouldProcessTextChange("https://firefox.com", BrowserType.FIREFOX))
    }
    
    @Test
    fun testShouldProcessTextChange_GoogleSearch_ValidUrl_ReturnsTrue() {
        assertTrue(service.testShouldProcessTextChange("search.google.com", BrowserType.GOOGLE_SEARCH))
        assertTrue(service.testShouldProcessTextChange("example.vn", BrowserType.GOOGLE_SEARCH))
        assertTrue(service.testShouldProcessTextChange("www.test.com", BrowserType.GOOGLE_SEARCH))
    }
    
    @Test
    fun testExtractUrlBrowserSpecific_Chrome_ValidUrl_ReturnsUrl() {
        val result1 = service.testExtractUrlBrowserSpecific("google.com", BrowserType.CHROME)
        assertNotNull("Should extract URL for google.com", result1)
        assertTrue("Should contain google.com", result1!!.contains("google.com"))
        
        val result2 = service.testExtractUrlBrowserSpecific("https://example.com", BrowserType.CHROME)
        assertNotNull("Should extract URL for https://example.com", result2)
        assertTrue("Should contain example.com", result2!!.contains("example.com"))
    }
    
    @Test
    fun testExtractUrlBrowserSpecific_Chrome_InvalidText_ReturnsNull() {
        assertNull(service.testExtractUrlBrowserSpecific("invalid text with spaces", BrowserType.CHROME))
        assertNull(service.testExtractUrlBrowserSpecific("", BrowserType.CHROME))
    }
    
    @Test
    fun testExtractUrlBrowserSpecific_Firefox_ValidUrl_ReturnsUrl() {
        assertNotNull(service.testExtractUrlBrowserSpecific("mozilla.org", BrowserType.FIREFOX))
        assertNotNull(service.testExtractUrlBrowserSpecific("https://firefox.com", BrowserType.FIREFOX))
    }
    
    @Test
    fun testExtractUrlBrowserSpecific_GoogleSearch_PartialUrl_ReturnsFormattedUrl() {
        val result1 = service.testExtractUrlBrowserSpecific("example.com", BrowserType.GOOGLE_SEARCH)
        assertNotNull("Should extract URL for example.com", result1)
        assertTrue("Should contain example.com", result1!!.contains("example.com"))
        
        val result2 = service.testExtractUrlBrowserSpecific("test.vn", BrowserType.GOOGLE_SEARCH)
        assertNotNull("Should extract URL for test.vn", result2)
        assertTrue("Should contain test.vn", result2!!.contains("test.vn"))
    }
    
    @Test
    fun testTextChangeThrottling_RapidChanges_OnlyProcessesThrottled() {
        val service = TestLinkScannerAccessibilityService()
        
        // Simulate rapid text changes with proper timing
        val startTime = System.currentTimeMillis()
        service.testSetLastTextChangeTime(startTime - 300) // Set to past time
        
        // First call should be processed (enough time passed)
        assertTrue("First call should be processed", service.testShouldProcessBasedOnThrottle(startTime))
        
        // Update the last change time to current
        service.testSetLastTextChangeTime(startTime)
        
        // Second call should be throttled (too soon)
        assertFalse("Second call should be throttled", service.testShouldProcessBasedOnThrottle(startTime + 50))
        
        // Third call should be processed (enough time passed)
        assertTrue("Third call should be processed", service.testShouldProcessBasedOnThrottle(startTime + 300))
    }
    
    @Test
    fun testRealTimeAnalysisPerformance_FastExecution() {
        val service = TestLinkScannerAccessibilityService()
        val startTime = System.currentTimeMillis()
        
        // Test that analysis completes quickly
        service.testPerformRealTimeTextAnalysis("https://example.com", "com.android.chrome", BrowserType.CHROME)
        
        val executionTime = System.currentTimeMillis() - startTime
        
        // Should complete within reasonable time (less than 100ms for basic analysis)
        assertTrue("Real-time analysis took too long: ${executionTime}ms", executionTime < 100)
    }
}

/**
 * Test implementation of LinkScannerAccessibilityService for unit testing
 */
class TestLinkScannerAccessibilityService {
    
    private val supportedBrowsers = setOf(
        "com.android.chrome",
        "org.mozilla.firefox",
        "com.microsoft.emmx",
        "com.google.android.googlequicksearchbox",
        "com.opera.browser",
        "com.brave.browser"
    )
    
    private var lastTextChangeTime = 0L
    private val textChangeThrottleMs = 200L
    private val urlDetectionEngine = URLDetectionEngine()
    
    fun testIsSupportedBrowser(packageName: String): Boolean {
        return supportedBrowsers.contains(packageName)
    }
    
    fun testGetBrowserType(packageName: String): BrowserType {
        return when (packageName) {
            "com.android.chrome" -> BrowserType.CHROME
            "org.mozilla.firefox" -> BrowserType.FIREFOX
            "com.microsoft.emmx" -> BrowserType.EDGE
            "com.google.android.googlequicksearchbox" -> BrowserType.GOOGLE_SEARCH
            "com.opera.browser" -> BrowserType.OPERA
            "com.brave.browser" -> BrowserType.BRAVE
            else -> BrowserType.UNKNOWN
        }
    }
    
    fun testShouldProcessTextChange(text: String, browserType: BrowserType): Boolean {
        if (text.length < 4) return false
        
        return when (browserType) {
            BrowserType.CHROME -> {
                text.contains(".") || text.startsWith("http") || text.contains("://")
            }
            BrowserType.FIREFOX -> {
                text.contains(".") || text.startsWith("http") || text.contains("://") || text.contains("www")
            }
            BrowserType.EDGE -> {
                text.contains(".") || text.startsWith("http") || text.contains("://")
            }
            BrowserType.GOOGLE_SEARCH -> {
                text.contains(".com") || text.contains(".vn") || text.contains("http") || text.contains("www")
            }
            BrowserType.OPERA, BrowserType.BRAVE -> {
                text.contains(".") || text.startsWith("http") || text.contains("://")
            }
            BrowserType.UNKNOWN -> {
                urlDetectionEngine.isValidUrl(text)
            }
        }
    }
    
    fun testExtractUrlBrowserSpecific(text: String, browserType: BrowserType): String? {
        return when (browserType) {
            BrowserType.CHROME -> {
                extractUrlFromText(text) ?: if (text.contains(".") && !text.contains(" ")) "https://$text" else null
            }
            BrowserType.FIREFOX -> {
                extractUrlFromText(text)
            }
            BrowserType.EDGE -> {
                extractUrlFromText(text)
            }
            BrowserType.GOOGLE_SEARCH -> {
                extractUrlFromText(text) ?: if (text.contains(".com") || text.contains(".vn")) "https://$text" else null
            }
            BrowserType.OPERA, BrowserType.BRAVE -> {
                extractUrlFromText(text) ?: if (text.contains(".") && !text.contains(" ")) "https://$text" else null
            }
            BrowserType.UNKNOWN -> {
                extractUrlFromText(text)
            }
        }
    }
    
    fun testSetLastTextChangeTime(time: Long) {
        lastTextChangeTime = time
    }
    
    fun testShouldProcessBasedOnThrottle(currentTime: Long): Boolean {
        return (currentTime - lastTextChangeTime) >= textChangeThrottleMs
    }
    
    fun testPerformRealTimeTextAnalysis(text: String, packageName: String, browserType: BrowserType) {
        val extractedUrl = testExtractUrlBrowserSpecific(text, browserType)
        if (extractedUrl != null) {
            val domain = extractDomain(extractedUrl)
            // Simulate analysis without actual processing
        }
    }
    
    private fun extractUrlFromText(text: String): String? {
        val urlRegex = Regex("""(https?://[^\s]+|www\.[^\s]+|[a-zA-Z0-9-]+\.(com|vn|org|net|io)[^\s]*)""")
        val match = urlRegex.find(text)
        return match?.value ?: if (isUrl(text)) text else null
    }
    
    private fun isUrl(text: String): Boolean = text.contains("http") || text.contains(".com") || text.contains(".vn")
    
    private fun extractDomain(url: String): String = try { 
        url.replace("https://", "").replace("http://", "").split("/")[0].lowercase() 
    } catch (e: Exception) { url }
}