import '../../../bubble_protection/data/services/safe_browsing_client.dart' as sb_client;

/// Simple URL scan result based on Custom API only
class UrlScanResult {
  final String url;
  final bool isSafe;
  final int riskScore;
  final String description;
  final sb_client.SafeBrowsingResult safeBrowsingResult;
  final DateTime scannedAt;

  UrlScanResult({
    required this.url,
    required this.isSafe,
    required this.riskScore,
    required this.description,
    required this.safeBrowsingResult,
    required this.scannedAt,
  });

  /// Create from SafeBrowsingResult
  factory UrlScanResult.fromSafeBrowsing(
    String url,
    sb_client.SafeBrowsingResult sbResult,
  ) {
    int riskScore;
    bool isSafe;
    String description;

    switch (sbResult.threatLevel) {
      case sb_client.ThreatLevel.safe:
        riskScore = 10;
        isSafe = true;
        description = sbResult.description;
        break;
      case sb_client.ThreatLevel.warning:
        riskScore = 60;
        isSafe = false;
        description = sbResult.description;
        break;
      case sb_client.ThreatLevel.dangerous:
        riskScore = 95;
        isSafe = false;
        description = sbResult.description;
        break;
    }

    return UrlScanResult(
      url: url,
      isSafe: isSafe,
      riskScore: riskScore,
      description: description,
      safeBrowsingResult: sbResult,
      scannedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'isSafe': isSafe,
      'riskScore': riskScore,
      'description': description,
      'scannedAt': scannedAt.toIso8601String(),
    };
  }
}
