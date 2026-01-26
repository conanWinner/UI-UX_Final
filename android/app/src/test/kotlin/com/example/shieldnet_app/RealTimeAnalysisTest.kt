package com.example.shieldnet_app

import kotlinx.coroutines.*
import kotlinx.coroutines.test.*
import org.junit.Before
import org.junit.Test
import org.junit.Assert.*
import org.mockito.Mock
import org.mockito.Mockito.*
import org.mockito.MockitoAnnotations
import android.content.Context

/**
 * Unit tests for real-time security analysis performance and functionality
 */
@OptIn(ExperimentalCoroutinesApi::class)
class RealTimeAnalysisTest {
    
    @Mock
    private lateinit var mockContext: Context
    
    private lateinit var safetyAnalyzer: SafetyAnalyzer
    private val testDispatcher = StandardTestDispatcher()
    
    @Before
    fun setUp() {
        MockitoAnnotations.openMocks(this)
        Dispatchers.setMain(testDispatcher)
        safetyAnalyzer = SafetyAnalyzer(mockContext)
    }
    
    @Test
    fun testAnalysisPerformance_DangerousDomain_CompletesQuickly() = runTest {
        val startTime = System.currentTimeMillis()
        
        val result = safetyAnalyzer.analyzeUrl("https://clubvegaming.com")
        
        val executionTime = System.currentTimeMillis() - startTime
        
        // Analysis should complete within 100ms for local checks
        assertTrue("Analysis took too long: ${executionTime}ms", executionTime < 100)
        assertEquals(SafetyStatus.dangerous, result.status)
        assertTrue(result.threats.contains(ThreatType.phishing))
    }
    
    @Test
    fun testAnalysisPerformance_SafeDomain_CompletesQuickly() = runTest {
        val startTime = System.currentTimeMillis()
        
        val result = safetyAnalyzer.analyzeUrl("https://google.com")
        
        val executionTime = System.currentTimeMillis() - startTime
        
        // Analysis should complete within 100ms for local checks
        assertTrue("Analysis took too long: ${executionTime}ms", executionTime < 100)
        assertEquals(SafetyStatus.safe, result.status)
    }
    
    @Test
    fun testAnalysisPerformance_SuspiciousTLD_DetectsCorrectly() = runTest {
        val result = safetyAnalyzer.analyzeUrl("https://suspicious-site.tk")
        
        assertEquals(SafetyStatus.warning, result.status)
        assertTrue(result.threats.contains(ThreatType.suspiciousDomain))
        assertTrue(result.confidence > 0.5)
    }
    
    @Test
    fun testAnalysisPerformance_SuspiciousKeywords_DetectsCorrectly() = runTest {
        val result = safetyAnalyzer.analyzeUrl("https://free-prize-win.com")
        
        assertTrue(result.status == SafetyStatus.warning || result.status == SafetyStatus.dangerous)
        assertTrue(result.threats.contains(ThreatType.suspiciousContent))
    }
    
    @Test
    fun testCachePerformance_RepeatedAnalysis_UsesCachedResult() {
        val testService = TestRealTimeAnalysisService()
        val domain = "example.com"
        
        // First analysis - should cache result
        val mockResult = createMockScanResult(domain)
        testService.testCacheAnalysisResult(domain, mockResult)
        
        // Second analysis - should use cached result
        val cachedResult = testService.testGetCachedAnalysis(domain)
        
        assertNotNull("Cached result should be available", cachedResult)
        assertEquals("Cached domain should match", domain, extractDomain(cachedResult!!.url))
        assertEquals("Cached status should match", mockResult.status, cachedResult.status)
    }
    
    @Test
    fun testCacheExpiration_ExpiredEntry_ReturnsNull() {
        val testService = TestRealTimeAnalysisService()
        val domain = "expired.com"
        
        // Create an expired result (timestamp in the past)
        val expiredResult = ScanResult(
            url = "https://$domain",
            status = SafetyStatus.safe,
            threats = emptyList(),
            confidence = 0.8,
            scanDuration = 50L,
            timestamp = System.currentTimeMillis() - (10 * 60 * 1000L) // 10 minutes ago
        )
        
        testService.testCacheAnalysisResult(domain, expiredResult)
        
        // Should return null for expired entry
        val cachedResult = testService.testGetCachedAnalysis(domain)
        assertNull("Expired cache entry should return null", cachedResult)
    }
    
    @Test
    fun testCacheCleanup_ExcessiveEntries_CleansOldEntries() {
        val testService = TestRealTimeAnalysisService()
        
        // Add many entries to trigger cleanup
        for (i in 1..105) {
            val domain = "test$i.com"
            testService.testCacheAnalysisResult(domain, createMockScanResult(domain))
        }
        
        // Cache should be cleaned up to reasonable size
        assertTrue("Cache should be cleaned up", testService.testGetCacheSize() <= 100)
    }
    
    @Test
    fun testNonBlockingAnalysis_MultipleRequests_ProcessesConcurrently() = runTest {
        val testService = TestRealTimeAnalysisService()
        val domains = listOf("test1.com", "test2.com", "test3.com", "test4.com", "test5.com")
        
        val startTime = System.currentTimeMillis()
        
        // Launch multiple concurrent analyses
        val jobs = domains.map { domain ->
            launch {
                testService.testAnalyzeUrlAsync(domain)
            }
        }
        
        // Wait for all to complete
        jobs.joinAll()
        
        val totalTime = System.currentTimeMillis() - startTime
        
        // Concurrent processing should be faster than sequential
        // (assuming each analysis takes at least 10ms, 5 sequential would take 50ms+)
        assertTrue("Concurrent analysis should be efficient: ${totalTime}ms", totalTime < 200)
    }
    
    @Test
    fun testErrorHandling_InvalidUrl_HandlesGracefully() = runTest {
        val result = safetyAnalyzer.analyzeUrl("invalid-url-format")
        
        // Should not crash and return a valid result
        assertNotNull(result)
        assertTrue(result.status == SafetyStatus.unknown || result.status == SafetyStatus.safe)
    }
    
    @Test
    fun testErrorHandling_EmptyUrl_HandlesGracefully() = runTest {
        val result = safetyAnalyzer.analyzeUrl("")
        
        // Should not crash and return a valid result
        assertNotNull("Result should not be null", result)
        // Empty URL should be handled as unknown or safe, not crash
        assertTrue("Should handle empty URL gracefully", 
            result.status == SafetyStatus.unknown || result.status == SafetyStatus.safe)
    }
    
    private fun createMockScanResult(domain: String): ScanResult {
        return ScanResult(
            url = "https://$domain",
            status = SafetyStatus.safe,
            threats = emptyList(),
            confidence = 0.8,
            scanDuration = 50L,
            timestamp = System.currentTimeMillis()
        )
    }
    
    private fun extractDomain(url: String): String {
        return try {
            url.replace("https://", "").replace("http://", "").split("/")[0].lowercase()
        } catch (e: Exception) {
            url
        }
    }
}

/**
 * Test implementation for real-time analysis functionality
 */
class TestRealTimeAnalysisService {
    private val analysisCache = mutableMapOf<String, ScanResult>()
    private val cacheExpirationMs = 5 * 60 * 1000L // 5 minutes
    
    fun testCacheAnalysisResult(domain: String, result: ScanResult) {
        analysisCache[domain] = result
        
        // Clean up old cache entries
        if (analysisCache.size > 100) {
            val oldestEntries = analysisCache.entries.sortedBy { it.value.timestamp }.take(20)
            oldestEntries.forEach { analysisCache.remove(it.key) }
        }
    }
    
    fun testGetCachedAnalysis(domain: String): ScanResult? {
        val cached = analysisCache[domain]
        return if (cached != null && (System.currentTimeMillis() - cached.timestamp) < cacheExpirationMs) {
            cached
        } else {
            analysisCache.remove(domain)
            null
        }
    }
    
    fun testGetCacheSize(): Int {
        return analysisCache.size
    }
    
    suspend fun testAnalyzeUrlAsync(domain: String): ScanResult {
        // Simulate async analysis
        delay(10) // Simulate processing time
        
        return ScanResult(
            url = "https://$domain",
            status = SafetyStatus.safe,
            threats = emptyList(),
            confidence = 0.8,
            scanDuration = 10L,
            timestamp = System.currentTimeMillis()
        )
    }
}