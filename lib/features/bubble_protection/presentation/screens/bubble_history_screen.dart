import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../data/models/blocked_link_history.dart';
import '../../data/services/bubble_settings_service.dart';

/// Screen for viewing and managing blocked links history
class BubbleHistoryScreen extends StatefulWidget {
  const BubbleHistoryScreen({super.key});

  @override
  State<BubbleHistoryScreen> createState() => _BubbleHistoryScreenState();
}

class _BubbleHistoryScreenState extends State<BubbleHistoryScreen> {
  List<BlockedLinkHistory> _history = [];
  List<BlockedLinkHistory> _filteredHistory = [];
  Set<String> _whitelist = {};
  bool _loading = true;
  String _searchQuery = '';
  ThreatLevel? _selectedThreatFilter;
  
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    
    try {
      final history = await BubbleSettingsService.instance.loadHistory();
      final whitelist = await BubbleSettingsService.instance.loadWhitelist();
      
      setState(() {
        _history = history;
        _filteredHistory = history;
        _whitelist = whitelist;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _history = [];
        _filteredHistory = [];
        _whitelist = {};
        _loading = false;
      });
    }
  }

  void _filterHistory() {
    setState(() {
      _filteredHistory = _history.where((item) {
        // Search filter
        final matchesSearch = _searchQuery.isEmpty ||
            item.url.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            item.appName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            item.threatDescription.toLowerCase().contains(_searchQuery.toLowerCase());
        
        // Threat level filter
        final matchesThreatLevel = _selectedThreatFilter == null ||
            item.threatLevel == _selectedThreatFilter;
        
        return matchesSearch && matchesThreatLevel;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterHistory();
  }

  void _onThreatFilterChanged(ThreatLevel? threatLevel) {
    setState(() {
      _selectedThreatFilter = threatLevel;
    });
    _filterHistory();
  }

  Future<void> _toggleWhitelist(BlockedLinkHistory item) async {
    final isCurrentlyWhitelisted = _whitelist.contains(item.url);
    
    try {
      bool success;
      if (isCurrentlyWhitelisted) {
        success = await BubbleSettingsService.instance.removeFromWhitelist(item.url);
      } else {
        success = await BubbleSettingsService.instance.addToWhitelist(item.url);
      }
      
      if (success) {
        setState(() {
          if (isCurrentlyWhitelisted) {
            _whitelist.remove(item.url);
          } else {
            _whitelist.add(item.url);
          }
        });
        
        final message = isCurrentlyWhitelisted
            ? 'Đã xóa khỏi danh sách trắng'
            : 'Đã thêm vào danh sách trắng';
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _removeFromHistory(BlockedLinkHistory item) async {
    try {
      final success = await BubbleSettingsService.instance.removeFromHistory(item.id);
      
      if (success) {
        setState(() {
          _history.removeWhere((h) => h.id == item.id);
        });
        _filterHistory();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã xóa khỏi lịch sử'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi xóa: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _clearAllHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text(
          'Bạn có chắc chắn muốn xóa toàn bộ lịch sử? '
          'Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Xóa tất cả',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await BubbleSettingsService.instance.clearHistory();
        
        if (success) {
          setState(() {
            _history.clear();
            _filteredHistory.clear();
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đã xóa toàn bộ lịch sử'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi khi xóa lịch sử: $e'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Lịch sử chặn',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          if (_history.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'clear_all') {
                  _clearAllHistory();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      Icon(Icons.delete_sweep, color: AppColors.danger),
                      SizedBox(width: 8),
                      Text('Xóa tất cả'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Column(
              children: [
                // Search and Filter Section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search bar
                      TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm URL, ứng dụng hoặc mô tả...',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchChanged('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.default20,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Threat level filter
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: 'Tất cả',
                              isSelected: _selectedThreatFilter == null,
                              onTap: () => _onThreatFilterChanged(null),
                            ),
                            const SizedBox(width: 8),
                            ...ThreatLevel.values.map((level) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _buildFilterChip(
                                label: level.displayName,
                                isSelected: _selectedThreatFilter == level,
                                color: Color(level.colorValue),
                                onTap: () => _onThreatFilterChanged(level),
                              ),
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // History List
                Expanded(
                  child: _filteredHistory.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredHistory.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = _filteredHistory[index];
                            return _buildHistoryCard(item);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (color ?? AppColors.primary)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? (color ?? AppColors.primary)
                : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (color ?? Colors.grey[600]),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _searchQuery.isNotEmpty || _selectedThreatFilter != null
                ? Icons.search_off
                : Icons.history,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _selectedThreatFilter != null
                ? 'Không tìm thấy kết quả phù hợp'
                : 'Chưa có lịch sử chặn nào',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
          if (_searchQuery.isEmpty && _selectedThreatFilter == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Các link nguy hiểm bị chặn sẽ xuất hiện ở đây',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BlockedLinkHistory item) {
    final isWhitelisted = _whitelist.contains(item.url);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWhitelisted ? AppColors.success20 : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with threat level and timestamp
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(item.threatLevel.colorValue).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.threatLevel.displayName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(item.threatLevel.colorValue),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('dd/MM/yyyy HH:mm').format(item.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // URL
          Text(
            item.url,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 8),
          
          // App info
          Row(
            children: [
              Icon(
                Icons.apps,
                size: 16,
                color: Colors.grey[500],
              ),
              const SizedBox(width: 4),
              Text(
                item.appName,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.source,
                size: 16,
                color: Colors.grey[500],
              ),
              const SizedBox(width: 4),
              Text(
                item.threatSource.displayName,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Threat description
          Text(
            item.threatDescription,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 12),
          
          // Status indicators
          Row(
            children: [
              if (item.userContinued)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning20,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Đã tiếp tục',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.warning,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              if (isWhitelisted) ...[
                if (item.userContinued) const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.success20,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Danh sách trắng',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              
              const Spacer(),
              
              // Action buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _toggleWhitelist(item),
                    icon: Icon(
                      isWhitelisted ? Icons.remove_circle : Icons.add_circle,
                      color: isWhitelisted ? AppColors.warning : AppColors.success,
                      size: 20,
                    ),
                    tooltip: isWhitelisted
                        ? 'Xóa khỏi danh sách trắng'
                        : 'Thêm vào danh sách trắng',
                  ),
                  IconButton(
                    onPressed: () => _removeFromHistory(item),
                    icon: const Icon(
                      Icons.delete,
                      color: AppColors.danger,
                      size: 20,
                    ),
                    tooltip: 'Xóa khỏi lịch sử',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}