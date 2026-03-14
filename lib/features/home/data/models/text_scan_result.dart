class TextScanResult {
  final String label;
  final bool isSafe;
  final List<String> evidence;
  final List<String> recommendation;

  // Fields from real API response
  final int? apiLabel;   // 0 = safe, 1 = dangerous
  final int? apiType;    // type code from API
  final String? model;   // model name from API

  TextScanResult({
    required this.label,
    required this.isSafe,
    required this.evidence,
    required this.recommendation,
    this.apiLabel,
    this.apiType,
    this.model,
  });

  /// Create from real API response: {"label": 0/1, "type": N, "model": "...", "probabilities": null}
  factory TextScanResult.fromApiResponse(Map<String, dynamic> json) {
    final apiLabel = json['label'] as int? ?? 0;
    final apiType = json['type'] as int?;
    final model = json['model'] as String?;
    final isSafe = apiLabel == 0;

    return TextScanResult(
      isSafe: isSafe,
      label: isSafe ? 'SAFE' : 'DANGEROUS',
      apiLabel: apiLabel,
      apiType: apiType,
      model: model,
      evidence: [],
      recommendation: [],
    );
  }

  factory TextScanResult.fromJson(Map<String, dynamic> json) {
    try {
      return TextScanResult(
        label: json['label'] as String? ?? 'UNKNOWN',
        isSafe: json['is_safe'] as bool? ?? true,
        evidence: List<String>.from(json['evidence'] as List? ?? []),
        recommendation: List<String>.from(json['recommendation'] as List? ?? []),
        apiLabel: json['api_label'] as int?,
        apiType: json['api_type'] as int?,
        model: json['model'] as String?,
      );
    } catch (e) {
      print('Error parsing TextScanResult: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'is_safe': isSafe,
      'evidence': evidence,
      'recommendation': recommendation,
      'api_label': apiLabel,
      'api_type': apiType,
      'model': model,
    };
  }
}
