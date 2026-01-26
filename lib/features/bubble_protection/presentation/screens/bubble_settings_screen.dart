import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/localization/app_localizations.dart';
import '../../../../core/widgets/buttons/secondary_button.dart';
import '../../../app_protection/presentation/screens/app_selection_screen.dart';
import '../../data/models/bubble_settings.dart';
import '../../data/models/bubble_configuration.dart';
import '../../data/services/bubble_settings_service.dart';
import '../../data/controllers/bubble_controller.dart';

/// Screen for configuring bubble protection settings
class BubbleSettingsScreen extends StatefulWidget {
  final BubbleController bubbleController;

  const BubbleSettingsScreen({
    super.key,
    required this.bubbleController,
  });

  @override
  State<BubbleSettingsScreen> createState() => _BubbleSettingsScreenState();
}

class _BubbleSettingsScreenState extends State<BubbleSettingsScreen> {
  late BubbleSettings _settings;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await BubbleSettingsService.instance.loadSettings();
      setState(() {
        _settings = settings;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _settings = const BubbleSettings();
        _loading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    if (!_settings.isValid) {
      _showErrorDialog(AppLocalizations.of(context).translate('common.messages.error'));
      return;
    }

    setState(() => _saving = true);

    try {
      final success = await BubbleSettingsService.instance.saveSettings(_settings);
      
      if (success) {
        // Update bubble controller with new settings
        widget.bubbleController.updateConfiguration(_settings.toBubbleConfiguration());
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).translate('common.messages.settingsSaved')),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        _showErrorDialog(AppLocalizations.of(context).translate('common.messages.failed'));
      }
    } catch (e) {
      _showErrorDialog('${AppLocalizations.of(context).translate('common.messages.error')}: $e');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).translate('common.messages.error')),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).translate('common.buttons.close')),
          ),
        ],
      ),
    );
  }

  Future<void> _selectProtectedApps() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AppSelectionScreen(),
      ),
    );

    if (result == true) {
      // Reload protected apps from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final protectedApps = prefs.getStringList('protectedApps') ?? [];
      
      setState(() {
        _settings = _settings.copyWith(protectedApps: protectedApps);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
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
            'Cài đặt Bubble',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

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
        title: Text(
          AppLocalizations.of(context).translate('bubble.settings.title'),
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _saveSettings,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : Text(
                    AppLocalizations.of(context).translate('common.buttons.save'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // General Settings Section
            _buildSectionHeader('Cài đặt chung'),
            const SizedBox(height: 16),
            
            _buildSwitchTile(
              title: 'Bật bảo vệ Bubble',
              subtitle: 'Kích hoạt/tắt tính năng bảo vệ bubble',
              value: _settings.isEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(isEnabled: value);
                });
              },
            ),
            
            _buildSwitchTile(
              title: 'Tự động ẩn',
              subtitle: 'Ẩn bubble khi không ở trong ứng dụng được bảo vệ',
              value: _settings.autoHide,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(autoHide: value);
                });
              },
            ),
            
            _buildSwitchTile(
              title: 'Hiệu ứng động',
              subtitle: 'Bật/tắt các hiệu ứng animation của bubble',
              value: _settings.animationsEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(animationsEnabled: value);
                });
              },
            ),

            const SizedBox(height: 32),

            // Appearance Settings Section
            _buildSectionHeader('Giao diện'),
            const SizedBox(height: 16),
            
            _buildSliderTile(
              title: 'Kích thước Bubble',
              subtitle: 'Điều chỉnh kích thước của bubble (${_settings.bubbleSize.round()}px)',
              value: _settings.bubbleSize,
              min: 40.0,
              max: 80.0,
              divisions: 8,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(bubbleSize: value);
                });
              },
            ),
            
            _buildSliderTile(
              title: 'Độ trong suốt',
              subtitle: 'Điều chỉnh độ trong suốt của bubble (${(_settings.bubbleOpacity * 100).round()}%)',
              value: _settings.bubbleOpacity,
              min: 0.3,
              max: 1.0,
              divisions: 7,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(bubbleOpacity: value);
                });
              },
            ),

            const SizedBox(height: 32),

            // Gesture Settings Section
            _buildSectionHeader('Cử chỉ'),
            const SizedBox(height: 16),
            
            _buildSliderTile(
              title: 'Độ nhạy cử chỉ',
              subtitle: 'Điều chỉnh độ nhạy phát hiện cử chỉ (${_settings.gestureSensitivity}/10)',
              value: _settings.gestureSensitivity.toDouble(),
              min: 1.0,
              max: 10.0,
              divisions: 9,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(gestureSensitivity: value.round());
                });
              },
            ),
            
            _buildSliderTile(
              title: 'Thời gian nhấn giữ',
              subtitle: 'Thời gian cần nhấn giữ để kích hoạt quét (${_settings.longPressDurationSeconds}s)',
              value: _settings.longPressDurationSeconds.toDouble(),
              min: 1.0,
              max: 5.0,
              divisions: 4,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(longPressDurationSeconds: value.round());
                });
              },
            ),

            const SizedBox(height: 32),

            // Protected Apps Section
            _buildSectionHeader('Ứng dụng được bảo vệ'),
            const SizedBox(height: 16),
            
            _buildProtectedAppsCard(),

            const SizedBox(height: 32),

            // Reset Settings
            _buildResetSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSliderTile({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.primary20,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildProtectedAppsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shield,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quản lý ứng dụng được bảo vệ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_settings.protectedApps.length} ứng dụng được bảo vệ',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _selectProtectedApps,
                icon: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey,
                  size: 16,
                ),
              ),
            ],
          ),
          if (_settings.protectedApps.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _settings.protectedApps.take(5).map((app) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary10,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    app.split('.').last,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_settings.protectedApps.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '+${_settings.protectedApps.length - 5} ứng dụng khác',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildResetSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.danger10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning,
                color: AppColors.danger,
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                'Đặt lại cài đặt',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Khôi phục tất cả cài đặt về mặc định. Hành động này không thể hoàn tác.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 16),
          SecondaryButton(
            text: 'Đặt lại cài đặt',
            onPressed: _showResetConfirmation,
            backgroundColor: Colors.white,
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận đặt lại'),
        content: const Text(
          'Bạn có chắc chắn muốn đặt lại tất cả cài đặt về mặc định? '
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
              _resetSettings();
            },
            child: const Text(
              'Đặt lại',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  void _resetSettings() {
    setState(() {
      _settings = const BubbleSettings();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cài đặt đã được đặt lại về mặc định'),
        backgroundColor: AppColors.info,
      ),
    );
  }
}

// Extension to convert BubbleSettings to BubbleConfiguration
extension BubbleSettingsExtension on BubbleSettings {
  BubbleConfiguration toBubbleConfiguration() {
    return BubbleConfiguration(
      position: bubblePosition,
      size: bubbleSize,
      normalColor: normalColor,
      warningColor: warningColor,
      scanningColor: scanningColor,
      longPressDuration: Duration(seconds: longPressDurationSeconds),
      isEnabled: isEnabled,
      opacity: bubbleOpacity,
      animationsEnabled: animationsEnabled,
      gestureSensitivity: gestureSensitivity,
      autoHide: autoHide,
    );
  }
}