package com.vku.shieldnet

import java.util.regex.Pattern

/**
 * Pure utility object for cleaning raw OCR text.
 * No Android dependencies — fully unit-testable on JVM.
 */
object TextCleaner {

    /**
     * Result of a clean operation.
     *
     * @param cleanedText  Sanitised text with URLs removed and whitespace normalised.
     *                     Empty string when the result would be shorter than 3 characters.
     * @param extractedUrls All URLs found in the original raw text, in order of appearance.
     */
    data class CleanResult(
        val cleanedText: String,
        val extractedUrls: List<String>
    )

    // Matches http(s):// or www. URLs — greedy up to the next whitespace
    private val URL_PATTERN = Pattern.compile(
        """https?://[^\s]+|www\.[^\s]+""",
        Pattern.CASE_INSENSITIVE
    )

    // Keeps ASCII printable (0x20–0x7E) + Latin Extended-A/B (0x00C0–0x024F)
    // and common whitespace characters.
    private val ALLOWED_CHARS = Regex("""[^\x20-\x7E\u00C0-\u024F\s]""")

    /**
     * Clean [rawText] for downstream threat analysis.
     *
     * Steps:
     * 1. Extract all URLs (preserved in [CleanResult.extractedUrls]).
     * 2. Remove those URLs from the text.
     * 3. Strip characters outside ASCII printable + Latin Extended range.
     * 4. Normalise whitespace (collapse runs, trim).
     * 5. Return [CleanResult] with empty string when result < 3 chars.
     */
    fun clean(rawText: String): CleanResult {
        // Step 1 — extract URLs
        val urls = mutableListOf<String>()
        val urlMatcher = URL_PATTERN.matcher(rawText)
        while (urlMatcher.find()) {
            urls.add(urlMatcher.group())
        }

        // Step 2 — remove URLs from text
        var text = URL_PATTERN.matcher(rawText).replaceAll(" ")

        // Step 3 — strip non-ASCII / non-Latin-Extended characters
        text = ALLOWED_CHARS.replace(text, "")

        // Step 4 — normalise whitespace
        text = text.replace(Regex("""\s+"""), " ").trim()

        // Step 5 — guard: too short → return empty result
        if (text.length < 3) {
            return CleanResult("", urls)
        }

        return CleanResult(text, urls)
    }
}
