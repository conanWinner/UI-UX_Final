import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../data/controllers/link_scanner_controller.dart';
import '../../data/models/scanned_link.dart';
import '../../data/services/link_interceptor_service.dart';

class LinkScannerSettingsScreen extends StatefulWidget {
  const LinkScannerSettingsScreen({super.key});

  @override
  State<LinkScannerSettingsScreen> createState() => _LinkScannerSettingsScreenState();
}

class _LinkScannerSettingsScreenState extends State<LinkScannerSettingsScreen> 
    with WidgetsBindingObserver {
  late LinkScannerController _controller;
  bool _isLoading = false;
  bool _isCheckingPermissions = true;
  bool _hasAccessibilityPermission = false;
  bool _isRequestingPermission = false;
  bool _isLinkInterceptorEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = LinkScannerController();
    _initializeController();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // When app resumes (user comes back from settings), re-check permissions
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _initializeController() async {
    await _controller.initialize();
    await _checkPermissions();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _checkPermissions() async {
    setState(() => _isCheckingPermissions = true);
    try {
      final hasPermission = await _controller.hasAccessibilityPermission();
      final interceptorEnabled = await LinkInterceptorService.isLinkInterceptorEnabled();
      if (mounted) {
        setState(() {
          _hasAccessibilityPermission = hasPermission;
          _isLinkInterceptorEnabled = interceptorEnabled;
          _isCheckingPermissions = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isCheckingPermissions = false);
    }
  }

  Future<void> _requestAccessibilityPermission() async {
    setState(() => _isRequestingPermission = true);
    try {
      await _controller.requestAccessibilityPermission();
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('link_scanner.permission.title'.tr()),
          content: Text('link_scanner.permission.subtitle'.tr()),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _checkPermissions();
              },
              child: Text('button.continue'.tr()),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isRequestingPermission = false);
        _showToast('link_scanner.error.permission'.tr(), AppColors.danger);
      }
    }
  }

  Future<void> _toggleScanning() async {
    setState(() => _isLoading = true);
    
    try {
      if (_controller.settings.enabled) {
        await _controller.disableScanning();
        _showToast('link_scanner.toast.disabled'.tr(), AppColors.neutral60);
      } else {
        if (!_hasAccessibilityPermission) {
          await _requestAccessibilityPermission();
          return;
        }
        
        await _controller.enableScanning();
        _showToast('link_scanner.toast.enabled'.tr(), AppColors.success);
      }
    } catch (e) {
      _showToast('link_scanner.error.toggle'.tr(), AppColors.danger);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _setWarningLevel(WarningLevel level) async {
    try {
      await _controller.setWarningLevel(level);
      _showToast('link_scanner.toast.settings_updated'.tr(), AppColors.success);
    } catch (e) {
      _showToast('link_scanner.error.settings'.tr(), AppColors.danger);
    }
  }

  Future<void> _toggleLinkInterceptor(bool enabled) async {
    try {
      if (enabled) {
        // Kiểm tra quyền accessibility trước
        final hasPermission = await LinkInterceptorService.isLinkInterceptorEnabled();
        if (!hasPermission) {
          // Yêu cầu quyền accessibility
          await LinkInterceptorService.requestAccessibilityPermission();
          
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('link_scanner.permission.needsAccessibility'.tr()),
                content: Text(
                  'link_scanner.permission.needsAccessibility'.tr(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('common.buttons.ok'.tr()),
                  ),
                ],
              ),
            );
          }
          return;
        }
        
        await LinkInterceptorService.enableLinkInterceptor();
        _showToast('link_scanner.toast.enabled'.tr(), AppColors.success);
      } else {
        await LinkInterceptorService.disableLinkInterceptor();
        _showToast('link_scanner.toast.disabled'.tr(), AppColors.neutral60);
      }
      
      // Cập nhật trạng thái
      await _checkPermissions();
      
    } catch (e) {
      _showToast('link_scanner.error.settings'.tr(), AppColors.danger);
    }
  }

  Widget _buildTestButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bug_report, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Test Cảnh báo',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Kiểm tra xem hệ thống cảnh báo có hoạt động không',
            style: AppTypography.bodySmall.copyWith(
              color: Colors.blue.shade600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _testLinkInterceptor,
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Test Cảnh báo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _testClickDetection,
                  icon: const Icon(Icons.touch_app, size: 18),
                  label: const Text('Test Click'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _testLinkInterceptor() async {
    try {
      _showToast('Đang test hệ thống...', AppColors.primary60);
      
      final result = await LinkInterceptorService.testLinkInterceptor();
      
      if (result != null && mounted) {
        final serviceRunning = result['serviceRunning'] as bool? ?? false;
        final databaseSize = result['databaseSize'] as int? ?? 0;
        final warningTriggered = result['warningTriggered'] as bool? ?? false;
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('🧪 Kết quả Test'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Service đang chạy: ${serviceRunning ? "✅ Có" : "❌ Không"}'),
                const SizedBox(height: 8),
                Text('Link nguy hiểm trong DB: $databaseSize'),
                const SizedBox(height: 8),
                Text('Cảnh báo được kích hoạt: ${warningTriggered ? "✅ Có" : "❌ Không"}'),
                const SizedBox(height: 12),
                if (serviceRunning && databaseSize > 0 && warningTriggered) ...[
                  const Text(
                    '🎉 Test thành công!\n\n'
                    'Cảnh báo đã được hiển thị. Nếu bạn không thấy overlay, có thể do:\n'
                    '• Quyền hiển thị overlay chưa được cấp\n'
                    '• Device có chế độ bảo mật cao\n\n'
                    'Hãy thử click vào link thật trong Messages.',
                    style: TextStyle(color: Colors.green),
                  ),
                ] else if (!serviceRunning) ...[
                  const Text(
                    '❌ Service chưa chạy!\n\n'
                    'Vui lòng bật quyền Accessibility cho "ShieldNet Link Interceptor".',
                    style: TextStyle(color: Colors.red),
                  ),
                ] else if (databaseSize == 0) ...[
                  const Text(
                    '⚠️ Chưa có dữ liệu!\n\n'
                    'Vui lòng tạo dữ liệu demo trong "Lịch sử Link Nguy hiểm".',
                    style: TextStyle(color: Colors.orange),
                  ),
                ] else ...[
                  const Text(
                    '⚠️ Cảnh báo chưa hiển thị!\n\n'
                    'Kiểm tra quyền hiển thị overlay hoặc thử restart app.',
                    style: TextStyle(color: Colors.orange),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('common.buttons.close'.tr()),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showToast('Lỗi test hệ thống: $e', AppColors.danger);
      }
    }
  }

  Future<void> _testClickDetection() async {
    try {
      _showToast('Đang test click detection...', AppColors.primary60);
      
      // Test với URL cụ thể
      const testUrl = 'http://phishing-bank-site.tk';
      
      final result = await LinkInterceptorService.testLinkInterceptor(url: testUrl);
      
      if (result != null && mounted) {
        final serviceRunning = result['serviceRunning'] as bool? ?? false;
        final databaseSize = result['databaseSize'] as int? ?? 0;
        
        if (serviceRunning && databaseSize > 0) {
          _showToast('✅ Click detection test thành công!', AppColors.success);
          
          // Hiển thị hướng dẫn
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('🎯 Test Click Detection'),
              content: const Text(
                'Bây giờ hãy thử:\n\n'
                '1. Mở Messages app\n'
                '2. Gõ: http://phishing-bank-site.tk\n'
                '3. Click vào link đó\n'
                '4. Cảnh báo sẽ xuất hiện!\n\n'
                'Nếu không thấy cảnh báo, kiểm tra logcat để debug.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đã hiểu'),
                ),
              ],
            ),
          );
        } else {
          _showToast('❌ Service chưa sẵn sàng', AppColors.danger);
        }
      }
    } catch (e) {
      if (mounted) {
        _showToast('Lỗi test click: $e', AppColors.danger);
      }
    }
  }

  void _showToast(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.isInitialized) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'link_scanner.title'.tr(),
          style: AppTypography.h4.copyWith(
            color: AppColors.neutral90,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing24,
            vertical: AppSpacing.spacing12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Control Card
              _buildMainControlCard(),
              
              const SizedBox(height: AppSpacing.spacing24),

              // Permission Setup (if needed)
              if (!_isCheckingPermissions && !_hasAccessibilityPermission) ...[
                _buildSectionHeader('link_scanner.setup.title'.tr()),
                const SizedBox(height: AppSpacing.spacing12),
                _buildPermissionCard(),
                const SizedBox(height: AppSpacing.spacing24),
              ],

              // Settings (if permission granted)
              if (!_isCheckingPermissions && _hasAccessibilityPermission) ...[
                _buildSectionHeader('link_scanner.settings.title'.tr()),
                const SizedBox(height: AppSpacing.spacing12),
                _buildSettingsCard(),
                const SizedBox(height: AppSpacing.spacing24),
              ],

              // Statistics
              _buildSectionHeader('link_scanner.statistics.title'.tr()),
              const SizedBox(height: AppSpacing.spacing12),
              _buildStatisticsCard(),
              
              const SizedBox(height: AppSpacing.spacing24),

              // How it works
              _buildSectionHeader('link_scanner.how_it_works.title'.tr()),
              const SizedBox(height: AppSpacing.spacing12),
              _buildHowItWorksCard(),

              const SizedBox(height: AppSpacing.spacing32),

              // Privacy note
              Center(
                child: Text(
                  'link_scanner.privacy.note'.tr(),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.neutral60,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              const SizedBox(height: AppSpacing.spacing24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTypography.h4.copyWith(
        color: AppColors.neutral90,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildMainControlCard() {
    final isActive = _controller.settings.enabled;
    final activeColor = AppColors.primary60;
    final inactiveColor = AppColors.neutral40;
    final currentColor = isActive ? activeColor : inactiveColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: currentColor.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: currentColor.withValues(alpha: 0.2),
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: currentColor.withValues(alpha: isActive ? 0.4 : 0.0),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: currentColor.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.link_rounded,
                  size: 48,
                  color: currentColor,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          Text(
            isActive 
                ? 'link_scanner.status.active'.tr() 
                : 'link_scanner.status.inactive'.tr(),
            style: AppTypography.h3.copyWith(color: AppColors.neutral90),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            isActive 
                ? 'link_scanner.description.active'.tr() 
                : 'link_scanner.description.inactive'.tr(),
            style: AppTypography.bodyMedium.copyWith(color: AppColors.neutral60),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),

          // Toggle Button
          SizedBox(
            width: 200,
            child: PrimaryButton(
              text: isActive 
                  ? 'link_scanner.button.disable'.tr().toUpperCase() 
                  : 'link_scanner.button.enable'.tr().toUpperCase(),
              onPressed: _isLoading || (!isActive && !_hasAccessibilityPermission) 
                  ? null 
                  : _toggleScanning,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.security,
                  size: 20,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'link_scanner.permission.required'.tr(),
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutral90,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'link_scanner.permission.description'.tr(),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.neutral70,
            ),
          ),
          
          const SizedBox(height: 16),
          
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              text: 'link_scanner.permission.grant'.tr(),
              onPressed: _isRequestingPermission ? null : _requestAccessibilityPermission,
              isLoading: _isRequestingPermission,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'link_scanner.settings.warning_level'.tr(),
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.neutral90,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Warning Level Options
          _buildWarningLevelOption(
            WarningLevel.dangerousOnly,
            'link_scanner.warning_level.dangerous_only'.tr(),
            'link_scanner.warning_level.dangerous_only_desc'.tr(),
            Icons.dangerous,
            AppColors.danger,
          ),
          
          const SizedBox(height: 12),
          
          _buildWarningLevelOption(
            WarningLevel.includeWarnings,
            'link_scanner.warning_level.include_warnings'.tr(),
            'link_scanner.warning_level.include_warnings_desc'.tr(),
            Icons.warning,
            AppColors.warning,
          ),
          
          const SizedBox(height: 20),
          
          // Additional Settings
          _buildToggleOption(
            'link_scanner.settings.notifications'.tr(),
            'link_scanner.settings.notifications_desc'.tr(),
            _controller.settings.showNotifications,
            (value) => _controller.toggleNotifications(value),
          ),
          
          const SizedBox(height: 12),
          
          _buildToggleOption(
            'link_scanner.settings.overlay'.tr(),
            'link_scanner.settings.overlay_desc'.tr(),
            _controller.settings.enableOverlay,
            (value) => _controller.toggleOverlay(value),
          ),
          
          const SizedBox(height: 12),
          
          // Link Interceptor Toggle
          _buildToggleOption(
            'Cảnh báo Link Nguy hiểm',
            'Hiển thị cảnh báo khi bạn click vào link nguy hiểm trong các app',
            _isLinkInterceptorEnabled,
            (value) => _toggleLinkInterceptor(value),
          ),
          
          // Test button (chỉ hiện khi đã bật)
          if (_isLinkInterceptorEnabled) ...[
            const SizedBox(height: 12),
            _buildTestButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildWarningLevelOption(
    WarningLevel level,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    final isSelected = _controller.settings.warningLevel == level;
    
    return GestureDetector(
      onTap: () => _setWarningLevel(level),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : AppColors.neutral10,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.neutral30,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            
            const SizedBox(width: 12),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.neutral90,
                    ),
                  ),
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.neutral60,
                    ),
                  ),
                ],
              ),
            ),
            
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleOption(
    String title,
    String description,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.neutral90,
                ),
              ),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.neutral60,
                ),
              ),
            ],
          ),
        ),
        
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary60,
        ),
      ],
    );
  }

  Widget _buildStatisticsCard() {
    final stats = _controller.statistics;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'link_scanner.stats.total_scanned'.tr(),
                  stats.totalScanned.toString(),
                  Icons.link,
                  AppColors.primary60,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: _buildStatItem(
                  'link_scanner.stats.threats_detected'.tr(),
                  stats.threatsDetected.toString(),
                  Icons.security,
                  AppColors.danger,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'link_scanner.stats.safe_links'.tr(),
                  stats.safeLinks.toString(),
                  Icons.check_circle,
                  AppColors.success,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: _buildStatItem(
                  'link_scanner.stats.avg_scan_time'.tr(),
                  '${stats.averageScanTime.inMilliseconds}ms',
                  Icons.speed,
                  AppColors.info,
                ),
              ),
            ],
          ),
          
          if (stats.totalScanned > 0) ...[
            const SizedBox(height: 16),
            
            Text(
              'link_scanner.stats.last_scan'.tr() + 
              ': ${DateFormat('MMM dd, HH:mm').format(stats.lastScanTime)}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.neutral60,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTypography.h3.copyWith(
              color: AppColors.neutral90,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.neutral60,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorksCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHowItWorksStep(
            1,
            'link_scanner.how_it_works.step1'.tr(),
            'link_scanner.how_it_works.step1_desc'.tr(),
            Icons.search,
          ),
          
          const SizedBox(height: 16),
          
          _buildHowItWorksStep(
            2,
            'link_scanner.how_it_works.step2'.tr(),
            'link_scanner.how_it_works.step2_desc'.tr(),
            Icons.security,
          ),
          
          const SizedBox(height: 16),
          
          _buildHowItWorksStep(
            3,
            'link_scanner.how_it_works.step3'.tr(),
            'link_scanner.how_it_works.step3_desc'.tr(),
            Icons.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorksStep(
    int step,
    String title,
    String description,
    IconData icon,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary60,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step.toString(),
              style: AppTypography.labelMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 16),
        
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.primary60),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.neutral90,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 4),
              
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.neutral60,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}