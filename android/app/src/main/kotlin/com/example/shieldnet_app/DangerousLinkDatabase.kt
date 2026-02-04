package com.example.shieldnet_app

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.*

/**
 * Database service to store and retrieve dangerous links history
 * Only dangerous and warning links are stored for security review
 */
class DangerousLinkDatabase(context: Context) {
    
    companion object {
        private const val TAG = "DangerousLinkDB"
        private const val PREFS_NAME = "dangerous_links_db"
        private const val KEY_DANGEROUS_LINKS = "dangerous_links"
        private const val KEY_STATISTICS = "statistics"
        private const val MAX_STORED_LINKS = 1000 // Limit storage to prevent bloat
    }
    
    private val prefs: SharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private val dateFormat = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault())
    
    /**
     * Data class for stored dangerous link
     */
    data class DangerousLinkRecord(
        val id: String = UUID.randomUUID().toString(),
        val url: String,
        val context: String,
        val riskLevel: String,
        val detectedAt: String,
        val appPackage: String = "",
        val reason: String = ""
    )
    
    /**
     * Data class for statistics
     */
    data class LinkStatistics(
        val totalDangerousLinks: Int = 0,
        val totalWarningLinks: Int = 0,
        val totalScans: Int = 0,
        val lastScanDate: String = "",
        val topDangerousDomains: List<String> = emptyList(),
        val scansByDate: Map<String, Int> = emptyMap()
    )
    
    /**
     * Save dangerous links from scan results
     * Only saves dangerous and warning links, avoiding duplicates
     */
    fun saveDangerousLinks(scanResults: List<LinkScanResult>, appPackage: String = "") {
        try {
            android.util.Log.d(TAG, "💾 Saving dangerous links from ${scanResults.size} scan results...")
            
            // Filter only dangerous and warning links
            val dangerousLinks = scanResults.filter { 
                it.riskLevel == LinkScanResult.RISK_DANGEROUS || 
                it.riskLevel == LinkScanResult.RISK_WARNING 
            }
            
            if (dangerousLinks.isEmpty()) {
                android.util.Log.d(TAG, "✅ No dangerous links to save")
                updateStatistics(scanResults.size, 0, 0)
                return
            }
            
            android.util.Log.d(TAG, "⚠️ Found ${dangerousLinks.size} dangerous/warning links to save")
            
            // Get existing records
            val existingRecords = getDangerousLinks()
            val existingUrls = existingRecords.map { it.url }.toSet()
            val newRecords = mutableListOf<DangerousLinkRecord>()
            
            // Convert to records, but skip duplicates
            var duplicateCount = 0
            dangerousLinks.forEach { link ->
                if (!existingUrls.contains(link.url)) {
                    val record = DangerousLinkRecord(
                        url = link.url,
                        context = link.context,
                        riskLevel = link.riskLevel,
                        detectedAt = dateFormat.format(Date()),
                        appPackage = appPackage,
                        reason = getReasonForRiskLevel(link.riskLevel)
                    )
                    newRecords.add(record)
                    android.util.Log.d(TAG, "📝 Saving new: ${link.url} (${link.riskLevel})")
                } else {
                    duplicateCount++
                    android.util.Log.d(TAG, "⏭️ Skipping duplicate: ${link.url}")
                }
            }
            
            if (newRecords.isEmpty()) {
                android.util.Log.d(TAG, "ℹ️ All ${duplicateCount} dangerous links already exist in history")
                updateStatistics(scanResults.size, 0, 0)
                return
            }
            
            // Combine with existing (new ones first)
            val allRecords = (newRecords + existingRecords).take(MAX_STORED_LINKS)
            
            // Save to SharedPreferences
            saveRecordsToPrefs(allRecords)
            
            // Update statistics (only count new records)
            val dangerousCount = newRecords.count { it.riskLevel == LinkScanResult.RISK_DANGEROUS }
            val warningCount = newRecords.count { it.riskLevel == LinkScanResult.RISK_WARNING }
            updateStatistics(scanResults.size, dangerousCount, warningCount)
            
            android.util.Log.d(TAG, "✅ Saved ${newRecords.size} new dangerous links (${duplicateCount} duplicates skipped). Total stored: ${allRecords.size}")
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error saving dangerous links: ${e.message}", e)
        }
    }
    
    /**
     * Get all dangerous links from storage
     */
    fun getDangerousLinks(): List<DangerousLinkRecord> {
        return try {
            val json = prefs.getString(KEY_DANGEROUS_LINKS, "[]") ?: "[]"
            parseRecordsFromJson(json)
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error loading dangerous links: ${e.message}", e)
            emptyList()
        }
    }
    
    /**
     * Get dangerous links filtered by date range
     */
    fun getDangerousLinksByDateRange(startDate: Date, endDate: Date): List<DangerousLinkRecord> {
        return getDangerousLinks().filter { record ->
            try {
                val recordDate = dateFormat.parse(record.detectedAt)
                recordDate != null && recordDate.after(startDate) && recordDate.before(endDate)
            } catch (e: Exception) {
                false
            }
        }
    }
    
    /**
     * Get dangerous links by risk level
     */
    fun getDangerousLinksByRiskLevel(riskLevel: String): List<DangerousLinkRecord> {
        return getDangerousLinks().filter { it.riskLevel == riskLevel }
    }
    
    /**
     * Get statistics about dangerous links
     */
    fun getStatistics(): LinkStatistics {
        return try {
            val json = prefs.getString(KEY_STATISTICS, "{}") ?: "{}"
            parseStatisticsFromJson(json)
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error loading statistics: ${e.message}", e)
            LinkStatistics()
        }
    }
    
    /**
     * Clear all dangerous links (for privacy)
     */
    fun clearAllDangerousLinks() {
        try {
            prefs.edit()
                .remove(KEY_DANGEROUS_LINKS)
                .remove(KEY_STATISTICS)
                .apply()
            android.util.Log.d(TAG, "🗑️ All dangerous links cleared")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error clearing dangerous links: ${e.message}", e)
        }
    }
    
    /**
     * Delete specific dangerous link
     */
    fun deleteDangerousLink(linkId: String) {
        try {
            val records = getDangerousLinks().filter { it.id != linkId }
            saveRecordsToPrefs(records)
            android.util.Log.d(TAG, "🗑️ Deleted dangerous link: $linkId")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error deleting dangerous link: ${e.message}", e)
        }
    }
    
    /**
     * Save records to SharedPreferences
     */
    private fun saveRecordsToPrefs(records: List<DangerousLinkRecord>) {
        val jsonArray = JSONArray()
        records.forEach { record ->
            val jsonObject = JSONObject().apply {
                put("id", record.id)
                put("url", record.url)
                put("context", record.context)
                put("riskLevel", record.riskLevel)
                put("detectedAt", record.detectedAt)
                put("appPackage", record.appPackage)
                put("reason", record.reason)
            }
            jsonArray.put(jsonObject)
        }
        
        prefs.edit()
            .putString(KEY_DANGEROUS_LINKS, jsonArray.toString())
            .apply()
    }
    
    /**
     * Parse records from JSON
     */
    private fun parseRecordsFromJson(json: String): List<DangerousLinkRecord> {
        val records = mutableListOf<DangerousLinkRecord>()
        
        try {
            val jsonArray = JSONArray(json)
            for (i in 0 until jsonArray.length()) {
                val jsonObject = jsonArray.getJSONObject(i)
                val record = DangerousLinkRecord(
                    id = jsonObject.optString("id", UUID.randomUUID().toString()),
                    url = jsonObject.getString("url"),
                    context = jsonObject.optString("context", ""),
                    riskLevel = jsonObject.getString("riskLevel"),
                    detectedAt = jsonObject.getString("detectedAt"),
                    appPackage = jsonObject.optString("appPackage", ""),
                    reason = jsonObject.optString("reason", "")
                )
                records.add(record)
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error parsing records JSON: ${e.message}", e)
        }
        
        return records
    }
    
    /**
     * Update statistics
     */
    private fun updateStatistics(totalScanned: Int, dangerousCount: Int, warningCount: Int) {
        try {
            val currentStats = getStatistics()
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(Date())
            
            val updatedStats = LinkStatistics(
                totalDangerousLinks = currentStats.totalDangerousLinks + dangerousCount,
                totalWarningLinks = currentStats.totalWarningLinks + warningCount,
                totalScans = currentStats.totalScans + 1,
                lastScanDate = dateFormat.format(Date()),
                topDangerousDomains = updateTopDomains(currentStats.topDangerousDomains),
                scansByDate = currentStats.scansByDate.toMutableMap().apply {
                    put(today, (get(today) ?: 0) + 1)
                }
            )
            
            saveStatisticsToPrefs(updatedStats)
            
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error updating statistics: ${e.message}", e)
        }
    }
    
    /**
     * Save statistics to SharedPreferences
     */
    private fun saveStatisticsToPrefs(stats: LinkStatistics) {
        val jsonObject = JSONObject().apply {
            put("totalDangerousLinks", stats.totalDangerousLinks)
            put("totalWarningLinks", stats.totalWarningLinks)
            put("totalScans", stats.totalScans)
            put("lastScanDate", stats.lastScanDate)
            put("topDangerousDomains", JSONArray(stats.topDangerousDomains))
            put("scansByDate", JSONObject(stats.scansByDate))
        }
        
        prefs.edit()
            .putString(KEY_STATISTICS, jsonObject.toString())
            .apply()
    }
    
    /**
     * Parse statistics from JSON
     */
    private fun parseStatisticsFromJson(json: String): LinkStatistics {
        return try {
            val jsonObject = JSONObject(json)
            
            // Parse scansByDate
            val scansByDateJson = jsonObject.optJSONObject("scansByDate")
            val scansByDate = mutableMapOf<String, Int>()
            scansByDateJson?.keys()?.forEach { key ->
                scansByDate[key] = scansByDateJson.getInt(key)
            }
            
            // Parse topDangerousDomains
            val domainsArray = jsonObject.optJSONArray("topDangerousDomains")
            val topDomains = mutableListOf<String>()
            if (domainsArray != null) {
                for (i in 0 until domainsArray.length()) {
                    topDomains.add(domainsArray.getString(i))
                }
            }
            
            LinkStatistics(
                totalDangerousLinks = jsonObject.optInt("totalDangerousLinks", 0),
                totalWarningLinks = jsonObject.optInt("totalWarningLinks", 0),
                totalScans = jsonObject.optInt("totalScans", 0),
                lastScanDate = jsonObject.optString("lastScanDate", ""),
                topDangerousDomains = topDomains,
                scansByDate = scansByDate
            )
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ Error parsing statistics JSON: ${e.message}", e)
            LinkStatistics()
        }
    }
    
    /**
     * Update top dangerous domains list
     */
    private fun updateTopDomains(currentDomains: List<String>): List<String> {
        // Get all dangerous links and count domains
        val records = getDangerousLinks()
        val domainCounts = mutableMapOf<String, Int>()
        
        records.forEach { record ->
            try {
                val domain = extractDomain(record.url)
                domainCounts[domain] = (domainCounts[domain] ?: 0) + 1
            } catch (e: Exception) {
                // Skip invalid URLs
            }
        }
        
        // Return top 10 domains sorted by count
        return domainCounts.toList()
            .sortedByDescending { it.second }
            .take(10)
            .map { it.first }
    }
    
    /**
     * Extract domain from URL
     */
    private fun extractDomain(url: String): String {
        return try {
            val cleanUrl = if (!url.startsWith("http")) "https://$url" else url
            val uri = java.net.URI(cleanUrl)
            uri.host ?: url
        } catch (e: Exception) {
            url
        }
    }
    
    /**
     * Get reason text for risk level
     */
    private fun getReasonForRiskLevel(riskLevel: String): String {
        return when (riskLevel) {
            LinkScanResult.RISK_DANGEROUS -> "Phát hiện dấu hiệu lừa đảo hoặc mã độc"
            LinkScanResult.RISK_WARNING -> "Kết nối không bảo mật hoặc cần thận trọng"
            else -> "Cần kiểm tra thêm"
        }
    }
}