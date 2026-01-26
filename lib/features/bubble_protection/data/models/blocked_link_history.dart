/// Represents a blocked link entry in the history
class BlockedLinkHistory {
  /// Unique identifier for the history entry
  final String id;
  
  /// The blocked URL
  final String url;
  
  /// App package name where the link was found
  final String appPackageName;
  
  /// App display name where the link was found
  final String appName;
  
  /// Threat level detected
  final ThreatLevel threatLevel;
  
  /// Source of threat detection
  final ThreatSource threatSource;
  
  /// Detailed threat description
  final String threatDescription;
  
  /// Timestamp when the link was blocked
  final DateTime timestamp;
  
  /// Whether user chose to continue despite warning
  final bool userContinued;
  
  /// Whether this URL is whitelisted by user
  final bool isWhitelisted;

  const BlockedLinkHistory({
    required this.id,
    required this.url,
    required this.appPackageName,
    required this.appName,
    required this.threatLevel,
    required this.threatSource,
    required this.threatDescription,
    required this.timestamp,
    this.userContinued = false,
    this.isWhitelisted = false,
  });

  /// Create a copy with updated values
  BlockedLinkHistory copyWith({
    String? id,
    String? url,
    String? appPackageName,
    String? appName,
    ThreatLevel? threatLevel,
    ThreatSource? threatSource,
    String? threatDescription,
    DateTime? timestamp,
    bool? userContinued,
    bool? isWhitelisted,
  }) {
    return BlockedLinkHistory(
      id: id ?? this.id,
      url: url ?? this.url,
      appPackageName: appPackageName ?? this.appPackageName,
      appName: appName ?? this.appName,
      threatLevel: threatLevel ?? this.threatLevel,
      threatSource: threatSource ?? this.threatSource,
      threatDescription: threatDescription ?? this.threatDescription,
      timestamp: timestamp ?? this.timestamp,
      userContinued: userContinued ?? this.userContinued,
      isWhitelisted: isWhitelisted ?? this.isWhitelisted,
    );
  }

  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'app_package_name': appPackageName,
      'app_name': appName,
      'threat_level': threatLevel.name,
      'threat_source': threatSource.name,
      'threat_description': threatDescription,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'user_continued': userContinued,
      'is_whitelisted': isWhitelisted,
    };
  }

  /// Create from map (for loading from storage)
  factory BlockedLinkHistory.fromMap(Map<String, dynamic> map) {
    return BlockedLinkHistory(
      id: map['id'] as String,
      url: map['url'] as String,
      appPackageName: map['app_package_name'] as String,
      appName: map['app_name'] as String,
      threatLevel: ThreatLevel.values.firstWhere(
        (e) => e.name == map['threat_level'],
        orElse: () => ThreatLevel.medium,
      ),
      threatSource: ThreatSource.values.firstWhere(
        (e) => e.name == map['threat_source'],
        orElse: () => ThreatSource.localBlacklist,
      ),
      threatDescription: map['threat_description'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      userContinued: map['user_continued'] as bool? ?? false,
      isWhitelisted: map['is_whitelisted'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BlockedLinkHistory &&
           other.id == id &&
           other.url == url &&
           other.appPackageName == appPackageName &&
           other.threatLevel == threatLevel &&
           other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return Object.hash(id, url, appPackageName, threatLevel, timestamp);
  }

  @override
  String toString() {
    return 'BlockedLinkHistory('
           'url: $url, '
           'app: $appName, '
           'threat: $threatLevel, '
           'timestamp: $timestamp'
           ')';
  }
}

/// Threat level enumeration
enum ThreatLevel {
  low,
  medium,
  high,
  critical;

  /// Get display name for threat level
  String get displayName {
    switch (this) {
      case ThreatLevel.low:
        return 'Thấp';
      case ThreatLevel.medium:
        return 'Trung bình';
      case ThreatLevel.high:
        return 'Cao';
      case ThreatLevel.critical:
        return 'Nghiêm trọng';
    }
  }

  /// Get color for threat level
  int get colorValue {
    switch (this) {
      case ThreatLevel.low:
        return 0xFF40C58B; // Success green
      case ThreatLevel.medium:
        return 0xFFF9BB00; // Warning yellow
      case ThreatLevel.high:
        return 0xFFFF8403; // Attention orange
      case ThreatLevel.critical:
        return 0xFFE14747; // Danger red
    }
  }
}

/// Threat source enumeration
enum ThreatSource {
  localBlacklist,
  safeBrowsingApi,
  userReport;

  /// Get display name for threat source
  String get displayName {
    switch (this) {
      case ThreatSource.localBlacklist:
        return 'Danh sách đen cục bộ';
      case ThreatSource.safeBrowsingApi:
        return 'Google Safe Browsing';
      case ThreatSource.userReport:
        return 'Báo cáo người dùng';
    }
  }
}