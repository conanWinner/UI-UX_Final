class DashboardMock {
  static final stats = {
    'period_days': 7,
    'total_evaluated': 248,
    'total_violations': 67,
    'violation_ratio': '27.02%',
    'by_type': [
      {'type__name': 'Cờ bạc', 'count': 28},
      {'type__name': 'Phishing', 'count': 19},
      {'type__name': 'Nội dung 18+', 'count': 12},
      {'type__name': 'Vay tín dụng', 'count': 8},
    ],
  };

  static final evaluations = [
    {
      'id': 1, 'domain_name': 'fabet.com', 'result': 1,
      'model_used': 'v2_multitask_segment_hf', 'type_name': 'Cờ bạc',
      'created_at': '2026-04-07T10:30:00Z',
    },
    {
      'id': 2, 'domain_name': 'google.com', 'result': 0,
      'model_used': 'v2_multitask_segment_hf', 'type_name': 'Tìm kiếm',
      'created_at': '2026-04-07T09:15:00Z',
    },
    {
      'id': 3, 'domain_name': 'vnexpress.net', 'result': 21,
      'model_used': 'v2_multitask_segment_hf', 'type_name': 'Báo chí',
      'created_at': '2026-04-07T08:00:00Z',
    },
    {
      'id': 4, 'domain_name': 'loanshark.vn', 'result': 1,
      'model_used': 'v1_hybrid_inactive', 'type_name': 'Vay tín dụng',
      'created_at': '2026-04-06T22:00:00Z',
    },
    {
      'id': 5, 'domain_name': 'shopee.vn', 'result': 0,
      'model_used': 'v2_multitask_segment_hf', 'type_name': 'TMĐT',
      'created_at': '2026-04-06T20:30:00Z',
    },
  ];

  static final quota = {
    'normal': {'used': 12, 'limit': 100, 'remaining': 88},
    'agent': {'used': 1, 'limit': 2, 'remaining': 1},
    'resets_in_seconds': 3600,
  };

  static final whitelist = [
    {'id': 1, 'domain_name': 'google.com', 'organization': 'Google LLC', 'source': 'manual', 'note': 'Trusted'},
    {'id': 2, 'domain_name': 'shopee.vn', 'organization': 'Shopee Vietnam', 'source': 'manual', 'note': ''},
    {'id': 3, 'domain_name': 'vnexpress.net', 'organization': 'VnExpress', 'source': 'manual', 'note': 'News'},
  ];

  static final scanResult = {
    'domain': 'fabet.com',
    'result': 1,
    'typeDomain': 'Cờ bạc',
    'typeId': 2,
    'entropy': 2.322,
    'domainLength': 5,
    'isActive': 1,
    'lastUpdate': '07/04/2026',
    'modelUsed': 'v2_multitask_segment_hf',
    'flagSegment': 'Fabet - Trang Cá Độ Cá Cược Bóng Đá Online',
    'note': 'Stage II label=1, Model V1 label=1',
    'probabilities_recheck': [0.38, 0.62],
    'matchedKeywords': [
      {'keyword': 'cá cược', 'category': 'Cờ bạc', 'violation_level': 2},
      {'keyword': 'bóng đá', 'category': 'Thể thao', 'violation_level': 0},
    ],
  };
}
