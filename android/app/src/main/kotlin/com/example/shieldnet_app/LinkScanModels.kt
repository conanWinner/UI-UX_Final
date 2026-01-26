package com.example.shieldnet_app

import android.graphics.Rect
import kotlinx.serialization.Serializable

/**
 * Data models for the bubble links details view feature
 * These models support the links list popup and detailed analysis functionality
 */

/**
 * Enhanced link scan result with safety analysis and context information
 * Used for displaying links in the bubble popup with detailed safety information
 */
@Serializable
data class LinkScanResult(
    val url: String,
    val context: String,
    val isSafe: Boolean,
    val riskLevel: String, // "safe", "warning", "dangerous"
    val position: SerializableRect? = null,
    val timestamp: Long = System.currentTimeMillis()
) {
    companion object {
        const val RISK_SAFE = "safe"
        const val RISK_WARNING = "warning"
        const val RISK_DANGEROUS = "dangerous"
    }
}

/**
 * Serializable version of Android Rect for JSON serialization
 */
@Serializable
data class SerializableRect(
    val left: Int,
    val top: Int,
    val right: Int,
    val bottom: Int
) {
    constructor(rect: Rect) : this(rect.left, rect.top, rect.right, rect.bottom)
    
    fun toRect(): Rect = Rect(left, top, right, bottom)
}

/**
 * Comprehensive safety analysis result for individual links
 * Contains detailed breakdown of security checks and recommendations
 */
@Serializable
data class LinkSafetyAnalysis(
    val url: String,
    val overallStatus: LinkSafetyStatus,
    val securityCheck: SecurityCheck,
    val suspiciousKeywords: List<String>,
    val domainReputation: ReputationCheck,
    val urlCharacteristics: UrlCharacteristics,
    val recommendations: List<String>,
    val analysisTimestamp: Long = System.currentTimeMillis()
)

/**
 * Security assessment for HTTPS and certificate validation
 */
@Serializable
data class SecurityCheck(
    val isHttps: Boolean,
    val hasValidCertificate: Boolean,
    val description: String
)

/**
 * Domain reputation and trust assessment
 */
@Serializable
data class ReputationCheck(
    val isTrustedDomain: Boolean,
    val isKnownMalicious: Boolean,
    val domainAge: String?,
    val description: String
)

/**
 * URL structure and characteristics analysis
 */
@Serializable
data class UrlCharacteristics(
    val isShortened: Boolean,
    val isSuspiciouslyLong: Boolean,
    val hasSpecialCharacters: Boolean,
    val description: String
)

/**
 * Enhanced safety status enum with more granular levels
 */
@Serializable
enum class LinkSafetyStatus {
    SAFE,
    WARNING, 
    DANGEROUS,
    UNKNOWN
}

/**
 * Session data for storing current scan results
 * Used by FloatingBubbleService to maintain state between scan and display
 */
data class LinkScanSession(
    val links: List<LinkScanResult>,
    val scanTimestamp: Long = System.currentTimeMillis(),
    val analysisCache: MutableMap<String, LinkSafetyAnalysis> = mutableMapOf()
) {
    fun getSafeCount(): Int = links.count { it.isSafe }
    fun getDangerousCount(): Int = links.count { !it.isSafe }
    fun getTotalCount(): Int = links.size
    
    fun getSummary(context: android.content.Context): String {
        val safe = getSafeCount()
        val dangerous = getDangerousCount()
        val total = getTotalCount()
        
        return when {
            total == 0 -> context.getString(R.string.scan_summary_no_links)
            dangerous == 0 -> context.getString(R.string.scan_summary_all_safe, total)
            safe == 0 -> context.getString(R.string.scan_summary_all_dangerous, total)
            else -> context.getString(R.string.scan_summary_mixed, total, safe, dangerous)
        }
    }
}