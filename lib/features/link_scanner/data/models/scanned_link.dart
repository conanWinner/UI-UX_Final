import 'dart:math' as math;
import 'dart:ui';

/// Enhanced model for a scanned link with comprehensive safety information
class ScannedLink {
  final String url;
  final String title;
  final String description;
  final SafetyStatus status;
  final DateTime scannedAt;
  final List<ThreatType> threats;
  final double confidence;
  final Duration scanDuration;
  final String sourceApp;

  ScannedLink({
    required this.url,
    required this.title,
    required this.description,
    required this.status,
    required this.scannedAt,
    required this.confidence,
    required this.scanDuration,
    required this.sourceApp,
    this.threats = const [],
  });

  bool get isSafe => status == SafetyStatus.safe;
  bool get isDangerous => status == SafetyStatus.dangerous;
  bool get isWarning => status == SafetyStatus.warning;
  bool get isScanning => status == SafetyStatus.scanning;

  /// Creates a copy of this ScannedLink with updated values
  ScannedLink copyWith({
    String? url,
    String? title,
    String? description,
    SafetyStatus? status,
    DateTime? scannedAt,
    List<ThreatType>? threats,
    double? confidence,
    Duration? scanDuration,
    String? sourceApp,
  }) {
    return ScannedLink(
      url: url ?? this.url,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      scannedAt: scannedAt ?? this.scannedAt,
      threats: threats ?? this.threats,
      confidence: confidence ?? this.confidence,
      scanDuration: scanDuration ?? this.scanDuration,
      sourceApp: sourceApp ?? this.sourceApp,
    );
  }

  /// Converts to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'title': title,
      'description': description,
      'status': status.name,
      'scannedAt': scannedAt.toIso8601String(),
      'threats': threats.map((t) => t.name).toList(),
      'confidence': confidence,
      'scanDuration': scanDuration.inMilliseconds,
      'sourceApp': sourceApp,
    };
  }

  /// Creates ScannedLink from JSON
  factory ScannedLink.fromJson(Map<String, dynamic> json) {
    return ScannedLink(
      url: json['url'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: SafetyStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => SafetyStatus.unknown,
      ),
      scannedAt: DateTime.parse(json['scannedAt'] as String),
      threats: (json['threats'] as List<dynamic>?)
              ?.map((t) => ThreatType.values.firstWhere(
                    (threat) => threat.name == t,
                    orElse: () => ThreatType.suspiciousDomain,
                  ))
              .toList() ??
          [],
      confidence: (json['confidence'] as num).toDouble(),
      scanDuration: Duration(milliseconds: json['scanDuration'] as int),
      sourceApp: json['sourceApp'] as String,
    );
  }
}

/// Enhanced safety status enum with scanning state
enum SafetyStatus {
  safe,
  warning,
  dangerous,
  unknown,
  scanning,
}

/// Comprehensive threat type enumeration
enum ThreatType {
  phishing,
  malware,
  spam,
  scam,
  suspiciousDomain,
  fakePromotion,
  adultContent,
}

/// Scanner settings model for configuration management
class ScannerSettings {
  final bool enabled;
  final WarningLevel warningLevel;
  final bool showNotifications;
  final bool enableOverlay;
  final List<String> whitelistedDomains;
  final Duration scanTimeout;

  const ScannerSettings({
    required this.enabled,
    required this.warningLevel,
    this.showNotifications = true,
    this.enableOverlay = true,
    this.whitelistedDomains = const [],
    this.scanTimeout = const Duration(seconds: 3),
  });

  /// Creates a copy of this ScannerSettings with updated values
  ScannerSettings copyWith({
    bool? enabled,
    WarningLevel? warningLevel,
    bool? showNotifications,
    bool? enableOverlay,
    List<String>? whitelistedDomains,
    Duration? scanTimeout,
  }) {
    return ScannerSettings(
      enabled: enabled ?? this.enabled,
      warningLevel: warningLevel ?? this.warningLevel,
      showNotifications: showNotifications ?? this.showNotifications,
      enableOverlay: enableOverlay ?? this.enableOverlay,
      whitelistedDomains: whitelistedDomains ?? this.whitelistedDomains,
      scanTimeout: scanTimeout ?? this.scanTimeout,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'warningLevel': warningLevel.name,
      'showNotifications': showNotifications,
      'enableOverlay': enableOverlay,
      'whitelistedDomains': whitelistedDomains,
      'scanTimeout': scanTimeout.inMilliseconds,
    };
  }

  /// Creates ScannerSettings from JSON
  factory ScannerSettings.fromJson(Map<String, dynamic> json) {
    return ScannerSettings(
      enabled: json['enabled'] as bool,
      warningLevel: WarningLevel.values.firstWhere(
        (w) => w.name == json['warningLevel'],
        orElse: () => WarningLevel.dangerousOnly,
      ),
      showNotifications: json['showNotifications'] as bool? ?? true,
      enableOverlay: json['enableOverlay'] as bool? ?? true,
      whitelistedDomains: (json['whitelistedDomains'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      scanTimeout: Duration(
        milliseconds: json['scanTimeout'] as int? ?? 3000,
      ),
    );
  }

  /// Default settings
  static const ScannerSettings defaultSettings = ScannerSettings(
    enabled: true,
    warningLevel: WarningLevel.dangerousOnly,
  );
}

/// Warning level configuration enum
enum WarningLevel {
  dangerousOnly,
  includeWarnings,
  all,
}

/// Detected URL data class for URL detection engine
class DetectedUrl {
  final String url;
  final String displayText;
  final Rect position;
  final Map<String, dynamic> nodeInfo;

  const DetectedUrl({
    required this.url,
    required this.displayText,
    required this.position,
    required this.nodeInfo,
  });

  /// Creates a copy of this DetectedUrl with updated values
  DetectedUrl copyWith({
    String? url,
    String? displayText,
    Rect? position,
    Map<String, dynamic>? nodeInfo,
  }) {
    return DetectedUrl(
      url: url ?? this.url,
      displayText: displayText ?? this.displayText,
      position: position ?? this.position,
      nodeInfo: nodeInfo ?? this.nodeInfo,
    );
  }

  /// Gets the center point of the detected URL
  Offset get center => Offset(
        position.left + (position.width / 2),
        position.top + (position.height / 2),
      );

  /// Gets the area of the detected URL
  double get area => position.width * position.height;

  /// Checks if this URL overlaps with another detected URL
  bool overlapsWith(DetectedUrl other) {
    return position.overlaps(other.position);
  }

  /// Gets the distance from this URL to another URL
  double distanceTo(DetectedUrl other) {
    final thisCenter = center;
    final otherCenter = other.center;
    final dx = thisCenter.dx - otherCenter.dx;
    final dy = thisCenter.dy - otherCenter.dy;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Converts to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'displayText': displayText,
      'position': {
        'left': position.left,
        'top': position.top,
        'right': position.right,
        'bottom': position.bottom,
      },
      'nodeInfo': nodeInfo,
    };
  }

  /// Creates DetectedUrl from JSON
  factory DetectedUrl.fromJson(Map<String, dynamic> json) {
    final positionData = json['position'] as Map<String, dynamic>;
    return DetectedUrl(
      url: json['url'] as String,
      displayText: json['displayText'] as String,
      position: Rect.fromLTRB(
        (positionData['left'] as num).toDouble(),
        (positionData['top'] as num).toDouble(),
        (positionData['right'] as num).toDouble(),
        (positionData['bottom'] as num).toDouble(),
      ),
      nodeInfo: json['nodeInfo'] as Map<String, dynamic>,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DetectedUrl &&
        other.url == url &&
        other.displayText == displayText &&
        other.position == position;
  }

  @override
  int get hashCode {
    return Object.hash(url, displayText, position);
  }

  @override
  String toString() {
    return 'DetectedUrl(url: $url, displayText: $displayText, position: $position)';
  }
}

/// Comprehensive scan result data class
class ScanResult {
  final String url;
  final SafetyStatus status;
  final List<ThreatType> threats;
  final double confidence;
  final Duration scanTime;
  final DateTime timestamp;
  final String? errorMessage;

  const ScanResult({
    required this.url,
    required this.status,
    required this.threats,
    required this.confidence,
    required this.scanTime,
    required this.timestamp,
    this.errorMessage,
  });

  /// Creates a successful scan result
  factory ScanResult.success({
    required String url,
    required SafetyStatus status,
    required List<ThreatType> threats,
    required double confidence,
    required Duration scanTime,
  }) {
    return ScanResult(
      url: url,
      status: status,
      threats: threats,
      confidence: confidence,
      scanTime: scanTime,
      timestamp: DateTime.now(),
    );
  }

  /// Creates a failed scan result
  factory ScanResult.error({
    required String url,
    required String errorMessage,
    required Duration scanTime,
  }) {
    return ScanResult(
      url: url,
      status: SafetyStatus.unknown,
      threats: const [],
      confidence: 0.0,
      scanTime: scanTime,
      timestamp: DateTime.now(),
      errorMessage: errorMessage,
    );
  }

  /// Creates a scanning in progress result
  factory ScanResult.scanning({
    required String url,
  }) {
    return ScanResult(
      url: url,
      status: SafetyStatus.scanning,
      threats: const [],
      confidence: 0.0,
      scanTime: Duration.zero,
      timestamp: DateTime.now(),
    );
  }

  bool get isSuccess => errorMessage == null;
  bool get isError => errorMessage != null;
  bool get isSafe => status == SafetyStatus.safe;
  bool get isDangerous => status == SafetyStatus.dangerous;
  bool get isWarning => status == SafetyStatus.warning;
  bool get isScanning => status == SafetyStatus.scanning;

  /// Converts to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'status': status.name,
      'threats': threats.map((t) => t.name).toList(),
      'confidence': confidence,
      'scanTime': scanTime.inMilliseconds,
      'timestamp': timestamp.toIso8601String(),
      'errorMessage': errorMessage,
    };
  }

  /// Creates ScanResult from JSON
  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      url: json['url'] as String,
      status: SafetyStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => SafetyStatus.unknown,
      ),
      threats: (json['threats'] as List<dynamic>?)
              ?.map((t) => ThreatType.values.firstWhere(
                    (threat) => threat.name == t,
                    orElse: () => ThreatType.suspiciousDomain,
                  ))
              .toList() ??
          [],
      confidence: (json['confidence'] as num).toDouble(),
      scanTime: Duration(milliseconds: json['scanTime'] as int),
      timestamp: DateTime.parse(json['timestamp'] as String),
      errorMessage: json['errorMessage'] as String?,
    );
  }
}
