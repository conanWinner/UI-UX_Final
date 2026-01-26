package com.example.shieldnet_app

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL

/**
 * API Service to check link safety
 * Mock implementation that always returns dangerous for demo
 */
class LinkSafetyApiService {
    
    companion object {
        private const val TAG = "LinkSafetyApiService"
        private const val API_TIMEOUT = 10000 // 10 seconds
        
        // Mock API endpoint (replace with real API)
        private const val API_ENDPOINT = "https://jsonplaceholder.typicode.com/posts"
    }
    
    /**
     * Data class for API response
     */
    data class SafetyCheckResult(
        val url: String,
        val isSafe: Boolean,
        val riskLevel: String,
        val reason: String,
        val confidence: Float = 0.95f
    )
    
    /**
     * Check multiple URLs for safety
     */
    suspend fun checkUrlsSafety(urls: List<String>): List<SafetyCheckResult> {
        return withContext(Dispatchers.IO) {
            val results = mutableListOf<SafetyCheckResult>()
            
            android.util.Log.d(TAG, "🌐 Checking safety for ${urls.size} URLs...")
            
            urls.forEach { url ->
                try {
                    val result = checkSingleUrlSafety(url)
                    results.add(result)
                    android.util.Log.d(TAG, "✅ Checked: $url -> ${if (result.isSafe) "SAFE" else "DANGEROUS"}")
                } catch (e: Exception) {
                    android.util.Log.e(TAG, "❌ Error checking $url: ${e.message}")
                    // Add error result
                    results.add(SafetyCheckResult(
                        url = url,
                        isSafe = false,
                        riskLevel = LinkScanResult.RISK_DANGEROUS,
                        reason = "Lỗi kết nối API: ${e.message}",
                        confidence = 0.0f
                    ))
                }
            }
            
            android.util.Log.d(TAG, "🏁 API check completed for ${results.size} URLs")
            results
        }
    }
    
    /**
     * Check single URL safety (mock implementation)
     */
    private suspend fun checkSingleUrlSafety(url: String): SafetyCheckResult {
        return withContext(Dispatchers.IO) {
            android.util.Log.d(TAG, "🔍 Checking URL: $url")
            
            // Simulate API call delay
            Thread.sleep(500) // 500ms delay to simulate real API
            
            // Mock logic: Always return dangerous for demo
            // In real implementation, you would call actual API here
            val mockResult = createMockResult(url)
            
            android.util.Log.d(TAG, "📊 Mock result for $url: ${mockResult.reason}")
            mockResult
        }
    }
    
    /**
     * Create mock result based on URL patterns
     */
    private fun createMockResult(url: String): SafetyCheckResult {
        val lowerUrl = url.lowercase()
        
        return when {
            // Known safe domains
            lowerUrl.contains("google.com") || 
            lowerUrl.contains("github.com") || 
            lowerUrl.contains("stackoverflow.com") -> {
                SafetyCheckResult(
                    url = url,
                    isSafe = true,
                    riskLevel = LinkScanResult.RISK_SAFE,
                    reason = "Domain uy tín và được xác minh an toàn",
                    confidence = 0.98f
                )
            }
            
            // HTTP (not HTTPS) - warning
            lowerUrl.startsWith("http://") -> {
                SafetyCheckResult(
                    url = url,
                    isSafe = false,
                    riskLevel = LinkScanResult.RISK_WARNING,
                    reason = "Kết nối không bảo mật (HTTP) - dữ liệu có thể bị đánh cắp",
                    confidence = 0.85f
                )
            }
            
            // Suspicious patterns - dangerous
            lowerUrl.contains("login") || 
            lowerUrl.contains("bank") || 
            lowerUrl.contains("phishing") ||
            lowerUrl.contains("suspicious") -> {
                SafetyCheckResult(
                    url = url,
                    isSafe = false,
                    riskLevel = LinkScanResult.RISK_DANGEROUS,
                    reason = "Phát hiện dấu hiệu lừa đảo - URL chứa từ khóa nguy hiểm",
                    confidence = 0.92f
                )
            }
            
            // Default: Mark as dangerous for demo
            else -> {
                SafetyCheckResult(
                    url = url,
                    isSafe = false,
                    riskLevel = LinkScanResult.RISK_DANGEROUS,
                    reason = "API mặc định trả về nguy hiểm cho demo - Cần thận trọng khi truy cập",
                    confidence = 0.75f
                )
            }
        }
    }
    
    /**
     * Real API call implementation (commented out for mock)
     */
    private suspend fun callRealApi(url: String): SafetyCheckResult {
        return withContext(Dispatchers.IO) {
            var connection: HttpURLConnection? = null
            
            try {
                // Create request
                val apiUrl = URL(API_ENDPOINT)
                connection = apiUrl.openConnection() as HttpURLConnection
                connection.requestMethod = "POST"
                connection.setRequestProperty("Content-Type", "application/json")
                connection.setRequestProperty("Accept", "application/json")
                connection.connectTimeout = API_TIMEOUT
                connection.readTimeout = API_TIMEOUT
                connection.doOutput = true
                
                // Create request body
                val requestBody = JSONObject().apply {
                    put("url", url)
                    put("check_type", "safety")
                }
                
                // Send request
                OutputStreamWriter(connection.outputStream).use { writer ->
                    writer.write(requestBody.toString())
                    writer.flush()
                }
                
                // Read response
                val responseCode = connection.responseCode
                android.util.Log.d(TAG, "API Response Code: $responseCode")
                
                if (responseCode == HttpURLConnection.HTTP_OK) {
                    val response = BufferedReader(InputStreamReader(connection.inputStream)).use { reader ->
                        reader.readText()
                    }
                    
                    // Parse response
                    parseApiResponse(url, response)
                } else {
                    throw Exception("API returned error code: $responseCode")
                }
                
            } catch (e: Exception) {
                android.util.Log.e(TAG, "API call failed: ${e.message}")
                throw e
            } finally {
                connection?.disconnect()
            }
        }
    }
    
    /**
     * Parse API response (for real implementation)
     */
    private fun parseApiResponse(url: String, response: String): SafetyCheckResult {
        return try {
            val json = JSONObject(response)
            SafetyCheckResult(
                url = url,
                isSafe = json.optBoolean("is_safe", false),
                riskLevel = json.optString("risk_level", LinkScanResult.RISK_DANGEROUS),
                reason = json.optString("reason", "Unknown"),
                confidence = json.optDouble("confidence", 0.5).toFloat()
            )
        } catch (e: Exception) {
            android.util.Log.e(TAG, "Failed to parse API response: ${e.message}")
            SafetyCheckResult(
                url = url,
                isSafe = false,
                riskLevel = LinkScanResult.RISK_DANGEROUS,
                reason = "Lỗi phân tích kết quả API",
                confidence = 0.0f
            )
        }
    }
}