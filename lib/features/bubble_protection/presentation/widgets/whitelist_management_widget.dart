import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../data/services/bubble_settings_service.dart';

/// Widget for managing URL whitelist
class WhitelistManagementWidget extends StatefulWidget {
  const WhitelistManagementWidget({super.key});

  @override
  State<WhitelistManagementWidget> createState() => _WhitelistManagementWidgetState();
}

class _WhitelistManagementWidgetState extends State<WhitelistManagementWidget> {
  Set<String> _whitelist = {};
  bool _loading = true;
  final TextEditingController _urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWhitelist();
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _loadWhitelist() async {
    setState(() => _loading = true);
    
    try {
      final whitelist = await BubbleSettingsService.instance.loadWhitelist();
      setState(() {
        _whitelist = whitelist;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _whitelist = {};
        _loading = false;
      });
    }
  }

  Future<void> _addUrl() async {
    final url = _urlController.text.trim();
    
    if (url.isEmpty) {
      _showMessage('Vui lòng nhập URL', isError: true);
      return;
    }
    
    if (!_isValidUrl(url)) {
      _showMessage('URL không hợp lệ', isError: true);
      return;
    }
    
    if (_whitelist.contains(url)) {
      _showMessage('URL đã có trong danh sách trắng', isError: true);
      return;
    }
    
    try {
      final success = await BubbleSettingsService.instance.addToWhitelist(url);
      
      if (success) {
        setState(() {
          _whitelist.add(url);
        });
        _urlController.clear();
        _showMessage('Đã thêm URL vào danh sách trắng');
      } else {
        _showMessage('Không thể thêm URL', isError: true);
      }
    } catch (e) {
      _showMessage('Lỗi: $e', isError: true);
    }
  }

  Future<void> _removeUrl(String url) async {
    try {
      final success = await BubbleSettingsService.instance.removeFromWhitelist(url);
      
      if (success) {
        setState(() {
          _whitelist.remove(url);
        });
        _showMessage('Đã xóa URL khỏi danh sách trắng');
      } else {
        _showMessage('Không thể xóa URL', isError: true);
      }
    } catch (e) {
      _showMessage('Lỗi: $e', isError: true);
    }
  }

  bool _isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.danger : AppColors.success,
        ),
      );
    }
  }

  void _showAddUrlDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('bubble.whitelist.addUrlTitle'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'URL',
                hintText: 'https://example.com',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                Navigator.pop(context);
                _addUrl();
              },
            ),
            const SizedBox(height: 8),
            Text(
              'URL sẽ không bị chặn khi phát hiện trong các ứng dụng được bảo vệ',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _urlController.clear();
            },
            child: Text('common.buttons.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _addUrl();
            },
            child: Text('bubble.whitelist.add'.tr()),
          ),
        ],
      ),
    );
  }

  void _showRemoveConfirmation(String url) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('bubble.whitelist.confirmDeleteTitle'.tr()),
        content: Text('bubble.whitelist.confirmDeleteMessage'.tr(namedArgs: {'url': url})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('common.buttons.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeUrl(url);
            },
            child: Text(
              'common.buttons.delete'.tr(),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            const Icon(
              Icons.verified_user,
              color: AppColors.success,
              size: 24,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Danh sách trắng URL',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Các URL trong danh sách này sẽ không bị chặn',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _showAddUrlDialog,
              icon: const Icon(
                Icons.add_circle,
                color: AppColors.primary,
                size: 28,
              ),
              tooltip: 'Thêm URL',
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Whitelist count
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.success10,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info,
                color: AppColors.success,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                '${_whitelist.length} URL trong danh sách trắng',
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Whitelist items
        if (_whitelist.isEmpty)
          _buildEmptyState()
        else
          Expanded(
            child: ListView.separated(
              itemCount: _whitelist.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final url = _whitelist.elementAt(index);
                return _buildWhitelistItem(url);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Danh sách trắng trống',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thêm URL để cho phép truy cập mà không bị chặn',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[400],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWhitelistItem(String url) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.success10,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.verified_user,
              color: AppColors.success,
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  url,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Text(
                  'URL được phép truy cập',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 8),
          
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: url));
                  _showMessage('Đã sao chép URL');
                },
                icon: const Icon(
                  Icons.copy,
                  color: Colors.grey,
                  size: 20,
                ),
                tooltip: 'Sao chép URL',
              ),
              IconButton(
                onPressed: () => _showRemoveConfirmation(url),
                icon: const Icon(
                  Icons.remove_circle,
                  color: AppColors.danger,
                  size: 20,
                ),
                tooltip: 'Xóa khỏi danh sách trắng',
              ),
            ],
          ),
        ],
      ),
    );
  }
}