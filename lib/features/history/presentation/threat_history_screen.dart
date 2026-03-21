import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/color_schemes.dart';
import '../../../app/theme/typography.dart';
import '../../home/data/services/url_scan_history_service.dart';
import '../data/services/text_scan_history_service.dart';

class ThreatHistoryScreen extends StatefulWidget {
  const ThreatHistoryScreen({super.key});

  @override
  State<ThreatHistoryScreen> createState() => _ThreatHistoryScreenState();
}

class _ThreatHistoryScreenState extends State<ThreatHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<UrlScanHistoryItem> _urlHistory = [];
  List<TextScanHistoryItem> _textHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final urls = await UrlScanHistoryService.instance.getDangerousLinks();
    final texts = await TextScanHistoryService.instance.getAll();
    setState(() {
      _urlHistory = urls;
      _textHistory = texts;
      _isLoading = false;
    });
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
              boxShadow: [BoxShadow(color: AppColors.default90.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: const Icon(Icons.arrow_back, color: AppColors.neutral90, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'threat_history.title'.tr(),
          style: AppTypography.h4.copyWith(color: AppColors.neutral90, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: AppColors.danger),
            onPressed: _showClearDialog,
            tooltip: 'threat_history.delete_all'.tr(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.danger,
          unselectedLabelColor: AppColors.neutral60,
          indicatorColor: AppColors.danger,
          tabs: [
            Tab(text: '${'threat_history.tab_url'.tr()} (${_urlHistory.length})'),
            Tab(text: '${'threat_history.tab_text'.tr()} (${_textHistory.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildUrlTab(),
                _buildTextTab(),
              ],
            ),
    );
  }

  // ── URL Tab ──────────────────────────────────────────────────────────────

  Widget _buildUrlTab() {
    if (_urlHistory.isEmpty) return _buildEmpty('threat_history.empty_url'.tr(), Icons.link_off_rounded);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _urlHistory.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _buildUrlCard(_urlHistory[i], i),
    );
  }

  Widget _buildUrlCard(UrlScanHistoryItem item, int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: AppColors.default90.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.gpp_bad_rounded, color: AppColors.danger, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.url, style: AppTypography.labelLarge.copyWith(color: AppColors.neutral100), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  if (item.description.isNotEmpty) ...[
                    Text(item.description, style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                  ],
                  Row(children: [
                    const Icon(Icons.access_time_rounded, size: 12, color: AppColors.neutral50),
                    const SizedBox(width: 4),
                    Text(DateFormat('dd/MM/yyyy HH:mm').format(item.scannedAt), style: AppTypography.labelSmall.copyWith(color: AppColors.neutral50)),
                  ]),
                ],
              ),
            ),
            PopupMenuButton<String>(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.neutral50),
              onSelected: (v) => _handleUrlAction(v, item),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'copy', child: _menuItem(Icons.copy_rounded, 'threat_history.copy_url'.tr(), AppColors.neutral80)),
                PopupMenuItem(value: 'delete', child: _menuItem(Icons.delete_outline_rounded, 'threat_history.delete'.tr(), AppColors.danger)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleUrlAction(String action, UrlScanHistoryItem item) async {
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: item.url));
      if (mounted) _showSnack('threat_history.copied_url'.tr());
    } else if (action == 'delete') {
      await UrlScanHistoryService.instance.removeItem(item.url);
      _load();
    }
  }

  // ── Text Tab ─────────────────────────────────────────────────────────────

  Widget _buildTextTab() {
    if (_textHistory.isEmpty) return _buildEmpty('threat_history.empty_text'.tr(), Icons.text_snippet_outlined);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _textHistory.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _buildTextCard(_textHistory[i], i),
    );
  }

  Widget _buildTextCard(TextScanHistoryItem item, int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: AppColors.default90.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.warning_rounded, color: AppColors.danger, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.text, style: AppTypography.bodyMedium.copyWith(color: AppColors.neutral100), maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    _chip(_getTypeLabel(item.type), AppColors.danger),
                    const SizedBox(width: 8),
                    if (item.model.isNotEmpty) _chip(item.model, AppColors.neutral60),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.access_time_rounded, size: 12, color: AppColors.neutral50),
                    const SizedBox(width: 4),
                    Text(DateFormat('dd/MM/yyyy HH:mm').format(item.scannedAt), style: AppTypography.labelSmall.copyWith(color: AppColors.neutral50)),
                  ]),
                ],
              ),
            ),
            PopupMenuButton<String>(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.neutral50),
              onSelected: (v) => _handleTextAction(v, item, index),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'copy', child: _menuItem(Icons.copy_rounded, 'threat_history.copy_text'.tr(), AppColors.neutral80)),
                PopupMenuItem(value: 'delete', child: _menuItem(Icons.delete_outline_rounded, 'threat_history.delete'.tr(), AppColors.danger)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleTextAction(String action, TextScanHistoryItem item, int index) async {
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: item.text));
      if (mounted) _showSnack('threat_history.copied_text'.tr());
    } else if (action == 'delete') {
      await TextScanHistoryService.instance.remove(index);
      _load();
    }
  }

  String _getTypeLabel(int type) => switch (type) {
    0 => 'Nội dung bình thường',
    1 => 'Lừa đảo tài chính',
    2 => 'Giả mạo cơ quan',
    3 => 'Lừa đảo trúng thưởng',
    4 => 'Lừa đảo tình cảm',
    5 => 'Lừa đảo đầu tư',
    _ => 'Loại $type',
  };

  // ── Shared helpers ────────────────────────────────────────────────────────

  Widget _buildEmpty(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(color: AppColors.neutral20, shape: BoxShape.circle),
            child: Icon(icon, size: 48, color: AppColors.neutral50),
          ),
          const SizedBox(height: 20),
          Text(msg, style: AppTypography.h3.copyWith(color: AppColors.neutral80)),
          const SizedBox(height: 8),
          Text('threat_history.empty_subtitle'.tr(), style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60)),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: AppTypography.labelSmall.copyWith(color: color)),
    );
  }

  Widget _menuItem(IconData icon, String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 12),
      Text(label, style: AppTypography.bodyMedium.copyWith(color: color)),
    ]);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.neutral90,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('threat_history.confirm_clear_title'.tr(), style: AppTypography.h3),
        content: Text('threat_history.confirm_clear_message'.tr(), style: AppTypography.bodyMedium),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('threat_history.cancel'.tr(), style: AppTypography.labelLarge.copyWith(color: AppColors.neutral60))),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await UrlScanHistoryService.instance.clearHistory();
              await TextScanHistoryService.instance.clear();
              _load();
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: Text('threat_history.delete_all_btn'.tr(), style: AppTypography.labelLarge.copyWith(color: AppColors.neutral0)),
          ),
        ],
      ),
    );
  }
}
