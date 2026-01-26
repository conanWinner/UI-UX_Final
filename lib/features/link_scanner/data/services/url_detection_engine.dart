import 'dart:ui';
import '../models/scanned_link.dart';

/// URL Detection Engine for extracting URLs from accessibility node information
class URLDetectionEngine {
  // Common URL regex patterns
  static final RegExp _urlRegex = RegExp(
    r'https?://(?:[-\w.])+(?:\:[0-9]+)?(?:/(?:[\w/_.])*(?:\?(?:[\w&=%.])*)?(?:\#(?:[\w.])*)?)?',
    caseSensitive: false,
  );

  static final RegExp _domainRegex = RegExp(
    r'(?:https?://)?(?:www\.)?([a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,}',
    caseSensitive: false,
  );

  static final RegExp _strictUrlRegex = RegExp(
    r'^https?://[^\s/$.?#].[^\s]*$',
    caseSensitive: false,
  );

  /// Extracts URLs from accessibility node information
  /// 
  /// This method processes the node information map to find URLs and their positions.
  /// The nodeInfo parameter should contain accessibility node data including:
  /// - text: The text content of the node
  /// - bounds: The screen bounds of the node
  /// - children: Any child nodes
  List<DetectedUrl> extractUrlsFromNode(Map<String, dynamic> nodeInfo) {
    final List<DetectedUrl> detectedUrls = [];
    
    try {
      // Extract URLs from the current node
      detectedUrls.addAll(_extractUrlsFromCurrentNode(nodeInfo));
      
      // Recursively extract URLs from child nodes
      final children = nodeInfo['children'] as List<dynamic>?;
      if (children != null) {
        for (final child in children) {
          if (child is Map<String, dynamic>) {
            detectedUrls.addAll(extractUrlsFromNode(child));
          }
        }
      }
    } catch (e) {
      // Log error but continue processing
      print('Error extracting URLs from node: $e');
    }
    
    return _deduplicateUrls(detectedUrls);
  }

  /// Extracts URLs from the current node only
  List<DetectedUrl> _extractUrlsFromCurrentNode(Map<String, dynamic> nodeInfo) {
    final List<DetectedUrl> urls = [];
    
    final text = nodeInfo['text'] as String?;
    final contentDescription = nodeInfo['contentDescription'] as String?;
    final bounds = nodeInfo['bounds'] as Map<String, dynamic>?;
    
    if (text == null && contentDescription == null) {
      return urls;
    }
    
    final position = _parsePosition(bounds);
    if (position == null) {
      return urls;
    }
    
    // Check text content for URLs
    if (text != null) {
      urls.addAll(_findUrlsInText(text, position, nodeInfo));
    }
    
    // Check content description for URLs
    if (contentDescription != null) {
      urls.addAll(_findUrlsInText(contentDescription, position, nodeInfo));
    }
    
    return urls;
  }

  /// Finds URLs within a text string
  List<DetectedUrl> _findUrlsInText(
    String text, 
    Rect position, 
    Map<String, dynamic> nodeInfo,
  ) {
    final List<DetectedUrl> urls = [];
    
    // Find all URL matches in the text
    final matches = _urlRegex.allMatches(text);
    
    for (final match in matches) {
      final url = match.group(0);
      if (url != null && isValidUrl(url)) {
        // Calculate relative position within the text
        final relativePosition = _calculateRelativePosition(
          text, 
          match.start, 
          match.end, 
          position,
        );
        
        urls.add(DetectedUrl(
          url: url,
          displayText: _extractDisplayText(text, match.start, match.end),
          position: relativePosition,
          nodeInfo: nodeInfo,
        ));
      }
    }
    
    // Also check for domain-only patterns that might be clickable
    if (urls.isEmpty) {
      final domainMatches = _domainRegex.allMatches(text);
      for (final match in domainMatches) {
        final domain = match.group(0);
        if (domain != null && _isValidDomain(domain)) {
          final fullUrl = domain.startsWith('http') ? domain : 'https://$domain';
          
          final relativePosition = _calculateRelativePosition(
            text, 
            match.start, 
            match.end, 
            position,
          );
          
          urls.add(DetectedUrl(
            url: fullUrl,
            displayText: domain,
            position: relativePosition,
            nodeInfo: nodeInfo,
          ));
        }
      }
    }
    
    return urls;
  }

  /// Validates if a string is a valid URL
  bool isValidUrl(String text) {
    if (text.isEmpty) return false;
    
    // Check basic URL format
    if (!_strictUrlRegex.hasMatch(text)) return false;
    
    try {
      final uri = Uri.parse(text);
      
      // Must have a valid scheme
      if (!['http', 'https'].contains(uri.scheme.toLowerCase())) {
        return false;
      }
      
      // Must have a valid host
      if (uri.host.isEmpty) return false;
      
      // Host should contain at least one dot (for TLD)
      if (!uri.host.contains('.')) return false;
      
      // Check for suspicious patterns
      if (_containsSuspiciousPatterns(text)) return false;
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Validates if a domain string is valid
  bool _isValidDomain(String domain) {
    if (domain.isEmpty) return false;
    
    // Remove protocol if present
    final cleanDomain = domain.replaceFirst(RegExp(r'^https?://'), '');
    
    // Must contain at least one dot
    if (!cleanDomain.contains('.')) return false;
    
    // Must not contain spaces or invalid characters
    if (cleanDomain.contains(' ') || cleanDomain.contains('\n')) return false;
    
    // Must not be too short or too long
    if (cleanDomain.length < 4 || cleanDomain.length > 253) return false;
    
    return true;
  }

  /// Checks for suspicious URL patterns
  bool _containsSuspiciousPatterns(String url) {
    final suspiciousPatterns = [
      // IP addresses instead of domains
      RegExp(r'https?://\d+\.\d+\.\d+\.\d+'),
      // Suspicious TLDs
      RegExp(r'\.(tk|ml|ga|cf)(?:/|$)', caseSensitive: false),
      // URL shorteners (might be legitimate but worth flagging)
      RegExp(r'bit\.ly|tinyurl|t\.co|goo\.gl|short\.link', caseSensitive: false),
    ];
    
    return suspiciousPatterns.any((pattern) => pattern.hasMatch(url));
  }

  /// Parses position information from bounds data
  Rect? _parsePosition(Map<String, dynamic>? bounds) {
    if (bounds == null) return null;
    
    try {
      final left = (bounds['left'] as num?)?.toDouble() ?? 0.0;
      final top = (bounds['top'] as num?)?.toDouble() ?? 0.0;
      final right = (bounds['right'] as num?)?.toDouble() ?? 0.0;
      final bottom = (bounds['bottom'] as num?)?.toDouble() ?? 0.0;
      
      // Validate bounds
      if (right <= left || bottom <= top) return null;
      
      return Rect.fromLTRB(left, top, right, bottom);
    } catch (e) {
      return null;
    }
  }

  /// Calculates relative position of URL within text bounds
  Rect _calculateRelativePosition(
    String text, 
    int startIndex, 
    int endIndex, 
    Rect textBounds,
  ) {
    // Simple approximation: divide text bounds proportionally
    final textLength = text.length;
    if (textLength == 0) return textBounds;
    
    final startRatio = startIndex / textLength;
    final endRatio = endIndex / textLength;
    
    final width = textBounds.width;
    final relativeLeft = textBounds.left + (width * startRatio);
    final relativeRight = textBounds.left + (width * endRatio);
    
    return Rect.fromLTRB(
      relativeLeft,
      textBounds.top,
      relativeRight,
      textBounds.bottom,
    );
  }

  /// Extracts display text around the URL for context
  String _extractDisplayText(String fullText, int startIndex, int endIndex) {
    const contextLength = 20;
    
    final start = (startIndex - contextLength).clamp(0, fullText.length);
    final end = (endIndex + contextLength).clamp(0, fullText.length);
    
    String displayText = fullText.substring(start, end);
    
    // Add ellipsis if truncated
    if (start > 0) displayText = '...$displayText';
    if (end < fullText.length) displayText = '$displayText...';
    
    return displayText.trim();
  }

  /// Removes duplicate URLs from the list
  List<DetectedUrl> _deduplicateUrls(List<DetectedUrl> urls) {
    final Map<String, DetectedUrl> uniqueUrls = {};
    
    for (final url in urls) {
      final key = url.url.toLowerCase();
      
      // Keep the URL with the largest area (most likely to be the main link)
      if (!uniqueUrls.containsKey(key) || 
          url.area > uniqueUrls[key]!.area) {
        uniqueUrls[key] = url;
      }
    }
    
    return uniqueUrls.values.toList();
  }

  /// Gets URL position from accessibility node bounds
  Rect? getUrlPosition(Map<String, dynamic> nodeInfo) {
    return _parsePosition(nodeInfo['bounds'] as Map<String, dynamic>?);
  }

  /// Filters URLs based on minimum size requirements
  List<DetectedUrl> filterByMinimumSize(
    List<DetectedUrl> urls, {
    double minWidth = 50.0,
    double minHeight = 20.0,
  }) {
    return urls.where((url) {
      return url.position.width >= minWidth && 
             url.position.height >= minHeight;
    }).toList();
  }

  /// Sorts URLs by their position (top to bottom, left to right)
  List<DetectedUrl> sortByPosition(List<DetectedUrl> urls) {
    final sortedUrls = List<DetectedUrl>.from(urls);
    
    sortedUrls.sort((a, b) {
      // First sort by vertical position (top to bottom)
      final topComparison = a.position.top.compareTo(b.position.top);
      if (topComparison != 0) return topComparison;
      
      // Then sort by horizontal position (left to right)
      return a.position.left.compareTo(b.position.left);
    });
    
    return sortedUrls;
  }

  /// Filters URLs that are likely to be visible to the user
  List<DetectedUrl> filterVisibleUrls(
    List<DetectedUrl> urls, {
    required Size screenSize,
  }) {
    return urls.where((url) {
      final position = url.position;
      
      // Check if URL is within screen bounds
      return position.left >= 0 &&
             position.top >= 0 &&
             position.right <= screenSize.width &&
             position.bottom <= screenSize.height;
    }).toList();
  }
}