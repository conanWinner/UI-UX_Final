import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/dangerous_link_warning_dialog.dart';
import '../../data/services/demo_dangerous_links_service.dart';
import '../../../home/data/services/url_scan_history_service.dart';

class DangerousLinksHistoryScreen extends StatefulWidget {
  const DangerousLinksHistoryScreen({super.key});

  @override
  State<DangerousLinksHistoryScreen> createState() => _DangerousLinksHistoryScreenState();
}

class _DangerousLinksHistoryScreenState extends State<DangerousLinksHistoryScreen> {
  static const _channel = MethodChannel('shieldnet_dangerous_links');
  
  List<DangerousLinkRecord> _dangerousLinks = [];
  List<UrlScanHistoryItem> _urlScanHistory = [];
  LinkStatistics _statistics = LinkStatistics();
  bool _isLoading = true;
  String _selectedFilter = 'all'; // all, dangerous, warning
  String _selectedTab = 'bubble'; // bubble, manual
  
  @override
  void initState() {
    super.initState();
    _loadDangerousLinks();
  }
  
  Future<void> _loadDangerousLinks() async {
    try {
      setState(() => _isLoading = true);
      
      // Load dangerous links and statistics from Android
      final result = await _channel.invokeMethod('getDangerousLinksWithStats');
      
      if (result != null) {
        final linksData = result['links'] as List<dynamic>? ?? [];
        final statsData = result['statistics'] as Map<dynamic, dynamic>? ?? {};
        
        setState(() {
          _dangerousLinks = linksData.map((item) => DangerousLinkRecord.fromMap(item)).toList();
          _statistics = LinkStatistics.fromMap(statsData);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading dangerous links: $e');
      setState(() => _isLoading = false);
    }
  }
  
  List<DangerousLinkRecord> get _filteredLinks {
    switch (_selectedFilter) {
      case 'dangerous':
        return _dangerousLinks.where((link) => link.riskLevel == 'dangerous').toList();
      case 'warning':
        return _dangerousLinks.where((link) => link.riskLevel == 'warning').toList();
      default:
        return _dangerousLinks;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('link_scanner.history.title'.tr()),
        backgroundColor: Colors.red.shade50,
        foregroundColor: Colors.red.shade800,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _createDemoData,
            tooltip: 'common.messages.demoDataCreated'.tr(),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _showClearConfirmDialog,
            tooltip: 'common.buttons.deleteAll'.tr(),
          ),
        ],
      ),
      body: _isLoading ? _buildLoadingView() : _buildContent(),
    );
  }
  
  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('common.messages.loadingHistory'.tr()),
        ],
      ),
    );
  }
  
  Widget _buildContent() {
    return Column(
      children: [
        _buildStatisticsCard(),
        _buildFilterTabs(),
        Expanded(child: _buildLinksList()),
      ],
    );
  }
  
  Widget _buildStatisticsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: Colors.red.shade700),
              const SizedBox(width: 8),
              Text(
                'Thống kê bảo mật',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  '🚨 Nguy hiểm',
                  '${_statistics.totalDangerousLinks}',
                  Colors.red,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  '⚠️ Cảnh báo',
                  '${_statistics.totalWarningLinks}',
                  Colors.orange,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  '🔍 Lần quét',
                  '${_statistics.totalScans}',
                  Colors.blue,
                ),
              ),
            ],
          ),
          if (_statistics.lastScanDate.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Quét gần nhất: ${_statistics.lastScanDate}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildFilterTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(child: _buildFilterTab('all', 'Tất cả', _dangerousLinks.length)),
          Expanded(child: _buildFilterTab('dangerous', 'Nguy hiểm', _statistics.totalDangerousLinks)),
          Expanded(child: _buildFilterTab('warning', 'Cảnh báo', _statistics.totalWarningLinks)),
        ],
      ),
    );
  }
  
  Widget _buildFilterTab(String filter, String label, int count) {
    final isSelected = _selectedFilter == filter;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = filter),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.red : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.red : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '($count)',
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.red : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLinksList() {
    final filteredLinks = _filteredLinks;
    
    if (filteredLinks.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredLinks.length,
      itemBuilder: (context, index) {
        final link = filteredLinks[index];
        return _buildLinkItem(link, index);
      },
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.security,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có link nguy hiểm nào',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sử dụng bubble để quét link trên màn hình',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLinkItem(DangerousLinkRecord link, int index) {
    final isDangerous = link.riskLevel == 'dangerous';
    final color = isDangerous ? Colors.red : Colors.orange;
    final icon = isDangerous ? Icons.dangerous : Icons.warning;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade200),
      ),
      child: ListTile(
        onTap: () => DangerousLinkWarningDialog.show(context, link),
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: color.shade100,
          child: Icon(icon, color: color.shade700),
        ),
        title: Text(
          link.url,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (link.context.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '📝 ${link.context}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '🕒 ${link.detectedAt}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
            if (link.reason.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '💡 ${link.reason}',
                style: TextStyle(
                  fontSize: 11,
                  color: color.shade700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleLinkAction(value, link),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'copy',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy, size: 16),
                  SizedBox(width: 8),
                  Text('Sao chép URL'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Xóa', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _handleLinkAction(String action, DangerousLinkRecord link) async {
    switch (action) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: link.url));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã sao chép URL')),
          );
        }
        break;
      case 'delete':
        await _deleteDangerousLink(link.id);
        break;
    }
  }
  
  Future<void> _deleteDangerousLink(String linkId) async {
    try {
      await _channel.invokeMethod('deleteDangerousLink', {'linkId': linkId});
      await _loadDangerousLinks(); // Reload data
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa link nguy hiểm')),
        );
      }
    } catch (e) {
      debugPrint('Error deleting dangerous link: $e');
    }
  }
  
  void _showClearConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa tất cả lịch sử?'),
        content: const Text(
          'Bạn có chắc muốn xóa tất cả lịch sử link nguy hiểm? '
          'Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearAllDangerousLinks();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa tất cả'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _clearAllDangerousLinks() async {
    try {
      await _channel.invokeMethod('clearAllDangerousLinks');
      await _loadDangerousLinks(); // Reload data
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa tất cả lịch sử')),
        );
      }
    } catch (e) {
      debugPrint('Error clearing dangerous links: $e');
    }
  }
  
  Future<void> _createDemoData() async {
    try {
      await DemoDangerousLinksService.createDemoData();
      await _loadDangerousLinks(); // Reload data
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã tạo dữ liệu demo')),
        );
      }
    } catch (e) {
      debugPrint('Error creating demo data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lỗi tạo dữ liệu demo')),
        );
      }
    }
  }
}

// Data classes for dangerous links
class DangerousLinkRecord {
  final String id;
  final String url;
  final String context;
  final String riskLevel;
  final String detectedAt;
  final String appPackage;
  final String reason;
  
  DangerousLinkRecord({
    required this.id,
    required this.url,
    required this.context,
    required this.riskLevel,
    required this.detectedAt,
    required this.appPackage,
    required this.reason,
  });
  
  factory DangerousLinkRecord.fromMap(Map<dynamic, dynamic> map) {
    return DangerousLinkRecord(
      id: map['id'] ?? '',
      url: map['url'] ?? '',
      context: map['context'] ?? '',
      riskLevel: map['riskLevel'] ?? '',
      detectedAt: map['detectedAt'] ?? '',
      appPackage: map['appPackage'] ?? '',
      reason: map['reason'] ?? '',
    );
  }
}

class LinkStatistics {
  final int totalDangerousLinks;
  final int totalWarningLinks;
  final int totalScans;
  final String lastScanDate;
  final List<String> topDangerousDomains;
  
  LinkStatistics({
    this.totalDangerousLinks = 0,
    this.totalWarningLinks = 0,
    this.totalScans = 0,
    this.lastScanDate = '',
    this.topDangerousDomains = const [],
  });
  
  factory LinkStatistics.fromMap(Map<dynamic, dynamic> map) {
    return LinkStatistics(
      totalDangerousLinks: map['totalDangerousLinks'] ?? 0,
      totalWarningLinks: map['totalWarningLinks'] ?? 0,
      totalScans: map['totalScans'] ?? 0,
      lastScanDate: map['lastScanDate'] ?? '',
      topDangerousDomains: List<String>.from(map['topDangerousDomains'] ?? []),
    );
  }
}