class ScanMock {
  static const safeResult = {
    'domain': 'google.com', 'result': 0, 'typeDomain': 'Tìm kiếm',
    'isActive': 1, 'lastUpdate': '07/04/2026',
    'modelUsed': 'v2_multitask_segment_hf',
    'note': 'Không phát hiện độc hại',
    'probabilities_recheck': [0.95, 0.05],
    'matchedKeywords': [],
  };

  static const violationResult = {
    'domain': 'fabet.com', 'result': 1, 'typeDomain': 'Cờ bạc',
    'isActive': 1, 'lastUpdate': '07/04/2026',
    'modelUsed': 'v2_multitask_segment_hf',
    'flagSegment': 'Fabet - Trang Cá Độ Cá Cược Bóng Đá Online',
    'note': 'Stage II label=1, Model V1 label=1',
    'probabilities_recheck': [0.38, 0.62],
    'matchedKeywords': [
      {'keyword': 'cá cược', 'category': 'Cờ bạc', 'violation_level': 2},
    ],
  };
}
