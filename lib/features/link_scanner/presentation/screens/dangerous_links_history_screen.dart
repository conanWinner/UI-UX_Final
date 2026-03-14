import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../widgets/dangerous_link_warning_dialog.dart';
import '../../../home/data/services/url_scan_history_service.dart';

class DangerousLinksHistoryScreen extends StatefulWidget {
  const DangerousLinksHistoryScreen({super.key});

  @override
  State<DangerousLinksHistoryScreen> createState() => _DangerousLinksHistoryScreenState();
}

class _DangerousLinksHistoryScreenState extends State<DangerousLinksHistoryScreen> {
  static const _channel = MethodChannel('shieldnet_dangerous_links');
  
  List<DangerousLinkRecord> _dangerousLinks = [];
  List<UrlScanHistoryItem> _scannedLinks = [];
  LinkStatistics _statistics = LinkStatistics();
  bool _isLoading = true;
  String _selectedFilter = 'all'; // all, dangerous, warning
  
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
      
      // Load manually scanned dangerous links from local storage
      final scannedLinks = await UrlScanHistoryService.instance.getDangerousLinks();
      
      if (result != null) {
        final linksData = result['links'] as List<dynamic>? ?? [];
        final statsData = result['statistics'] as Map<dynamic, dynamic>? ?? {};
        
        setState(() {
          _dangerousLinks = linksData.map((item) => DangerousLinkRecord.fromMap(item)).toList();
          _scannedLinks = scannedLinks;
          _statistics = LinkStatistics.fromMap(statsData);
          _isLoading = false;
        });
      } else {
         setState(() {
          _scannedLinks = scannedLinks;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading dangerous links: $e');
      setState(() => _isLoading = false);
    }
  }
  
  List<dynamic> get _filteredLinks {
    // Merge both types of links
    final List<dynamic> allLinks = [..._dangerousLinks, ..._scannedLinks];
    
    // Sort combined by date (assuming both have detectable date fields... we'll do best effort later in rendering)
    
    switch (_selectedFilter) {
      case 'dangerous':
        return [
          ..._dangerousLinks.where((link) => link.riskLevel == 'dangerous'),
          ..._scannedLinks.where((link) => link.riskScore >= 70)
        ];
      case 'warning':
        return [
          ..._dangerousLinks.where((link) => link.riskLevel == 'warning'),
          ..._scannedLinks.where((link) => link.riskScore >= 50 && link.riskScore < 70)
        ];
      default:
        return allLinks;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.default10,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.neutral0,
              shape: BoxShape.circle,
              boxShadow: [
                 BoxShadow(
                  color: AppColors.default90.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: const Icon(Icons.arrow_back, color: AppColors.neutral90, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'link_scanner.history.title'.tr(),
          style: AppTypography.h4.copyWith(
            color: AppColors.neutral90,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: AppColors.danger),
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
    int totalDangerous = _statistics.totalDangerousLinks + _scannedLinks.where((l) => l.riskScore >= 70).length;
    int totalWarning = _statistics.totalWarningLinks + _scannedLinks.where((l) => l.riskScore >= 50 && l.riskScore < 70).length;
    int totalAppScans = _statistics.totalScans + _scannedLinks.length;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.danger.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppColors.danger.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppGradients.gradientDanger,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.security_rounded, color: AppColors.neutral0, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Thống kê rủi ro trích xuất',
                style: AppTypography.h3.copyWith(color: AppColors.neutral100),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Nguy hiểm',
                  '$totalDangerous',
                  AppColors.danger,
                  Icons.dangerous_rounded,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.neutral30),
              Expanded(
                child: _buildStatItem(
                  'Cảnh báo',
                  '$totalWarning',
                  AppColors.warning,
                  Icons.warning_rounded,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.neutral30),
              Expanded(
                child: _buildStatItem(
                  'Lần quét',
                  '$totalAppScans',
                  AppColors.info,
                  Icons.search_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTypography.display2.copyWith(
            color: color,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(color: AppColors.neutral60),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildFilterTabs() {
    int totalDangerous = _statistics.totalDangerousLinks + _scannedLinks.where((l) => l.riskScore >= 70).length;
    int totalWarning = _statistics.totalWarningLinks + _scannedLinks.where((l) => l.riskScore >= 50 && l.riskScore < 70).length;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.neutral20,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: _buildFilterTab('all', 'Tất cả', _dangerousLinks.length + _scannedLinks.length, AppColors.primary)),
          Expanded(child: _buildFilterTab('dangerous', 'Nguy hiểm', totalDangerous, AppColors.danger)),
          Expanded(child: _buildFilterTab('warning', 'Cảnh báo', totalWarning, AppColors.warning)),
        ],
      ),
    );
  }
  
  Widget _buildFilterTab(String filter, String label, int count, Color activeColor) {
    final isSelected = _selectedFilter == filter;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neutral0 : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.default90.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ] : null,
        ),
        child: Column(
          children: [
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: isSelected ? activeColor : AppColors.neutral60,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? activeColor.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: AppTypography.labelSmall.copyWith(
                  color: isSelected ? activeColor : AppColors.neutral50,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLinksList() {
    final filteredLinks = _filteredLinks;
    
    // Sort combined list so latest comes first (rough best-effort map handling here)
    filteredLinks.sort((a, b) {
      DateTime timeA;
      DateTime timeB;
      if (a is DangerousLinkRecord) {
        // try to parse or use dummy
        try {
          timeA = DateTime.parse(a.detectedAt); // if ISO format
        } catch (_) {
          timeA = DateTime.now().subtract(const Duration(days: 365)); // fallback
        }
      } else {
        timeA = (a as UrlScanHistoryItem).scannedAt;
      }
      
      if (b is DangerousLinkRecord) {
         try {
          timeB = DateTime.parse(b.detectedAt);
        } catch (_) {
           timeB = DateTime.now().subtract(const Duration(days: 365));
        }
      } else {
        timeB = (b as UrlScanHistoryItem).scannedAt;
      }
      
      return timeB.compareTo(timeA); // newest first
    });
    
    if (filteredLinks.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      itemCount: filteredLinks.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final linkData = filteredLinks[index];
        return _buildLinkItemExt(linkData, index);
      },
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.neutral20,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shield_outlined,
              size: 48,
              color: AppColors.neutral50,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Chưa có link nguy hiểm nào',
            style: AppTypography.h3.copyWith(color: AppColors.neutral80),
          ),
          const SizedBox(height: 8),
          Text(
            'Lịch sử an toàn. Hệ thống không phát hiện rủi ro.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildLinkItemExt(dynamic linkData, int index) {
    bool isDangerous = false;
    String url = '';
    String time = '';
    String source = '';
    String contextInfo = '';
    String idOrKey = '';
    
    if (linkData is DangerousLinkRecord) {
      isDangerous = linkData.riskLevel == 'dangerous';
      url = linkData.url;
      time = linkData.detectedAt;
      source = 'Phát hiện ngầm (${linkData.appPackage})';
      contextInfo = linkData.context;
      idOrKey = linkData.id;
    } else if (linkData is UrlScanHistoryItem) {
      isDangerous = linkData.riskScore >= 70;
      url = linkData.url;
      time = DateFormat('dd/MM/yyyy HH:mm:ss').format(linkData.scannedAt);
      source = 'Quét thủ công';
      contextInfo = linkData.description;
      idOrKey = linkData.url;
    }
    
    final color = isDangerous ? AppColors.danger : AppColors.warning;
    final icon = isDangerous ? Icons.gpp_bad_rounded : Icons.warning_amber_rounded;
    
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.default90.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (linkData is DangerousLinkRecord) {
               DangerousLinkWarningDialog.show(context, linkData);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        url,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.neutral100,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      if (contextInfo.isNotEmpty) ...[
                        Text(
                          '"$contextInfo"',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.neutral60,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 12, color: AppColors.neutral50),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.neutral50,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.source_rounded, size: 12, color: AppColors.neutral50),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              source,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.neutral50,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.neutral50),
                  onSelected: (value) => _handleLinkAction(value, linkData, idOrKey),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'copy',
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                           Icon(Icons.copy_rounded, size: 18, color: AppColors.neutral80),
                           const SizedBox(width: 12),
                           Text('Sao chép URL', style: AppTypography.bodyMedium),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
                          const SizedBox(width: 12),
                          Text('Xóa', style: AppTypography.bodyMedium.copyWith(color: AppColors.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  void _handleLinkAction(String action, dynamic linkData, String idOrKey) async {
    switch (action) {
      case 'copy':
        String urlToCopy = '';
        if (linkData is DangerousLinkRecord) {
           urlToCopy = linkData.url;
        } else if (linkData is UrlScanHistoryItem) {
           urlToCopy = linkData.url;
        }
        await Clipboard.setData(ClipboardData(text: urlToCopy));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Đã sao chép URL'),
              backgroundColor: AppColors.neutral90,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
        break;
      case 'delete':
        if (linkData is DangerousLinkRecord) {
           await _deleteDangerousLink(idOrKey);
        } else {
           await UrlScanHistoryService.instance.removeItem(idOrKey);
           await _loadDangerousLinks(); // Reload
        }
        break;
    }
  }
  
  Future<void> _deleteDangerousLink(String linkId) async {
    try {
      await _channel.invokeMethod('deleteDangerousLink', {'linkId': linkId});
      await _loadDangerousLinks(); // Reload data
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Đã xóa link nguy hiểm'),
            backgroundColor: AppColors.neutral90,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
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
        title: Text('Xóa tất cả lịch sử?', style: AppTypography.h3),
        content: Text(
          'Bạn có chắc muốn xóa tất cả lịch sử link nguy hiểm? '
          'Hành động này không thể hoàn tác.',
          style: AppTypography.bodyMedium,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy', style: AppTypography.labelLarge.copyWith(color: AppColors.neutral60)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _clearAllDangerousLinks();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Xóa tất cả', style: AppTypography.labelLarge.copyWith(color: AppColors.neutral0)),
          ),
        ],
      ),
    );
  }
  
  Future<void> _clearAllDangerousLinks() async {
    try {
      await _channel.invokeMethod('clearAllDangerousLinks');
      await _loadDangerousLinks(); // Reload data
      await UrlScanHistoryService.instance.clearHistory();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
            content: const Text('Đã xóa tất cả lịch sử'),
            backgroundColor: AppColors.neutral90,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error clearing dangerous links: $e');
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