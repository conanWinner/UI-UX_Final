import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// Shared empty state widget
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon, required this.title, required this.message,
    this.actionLabel, this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: AppBar(
        backgroundColor: UiTheme.bgCard, elevation: 0, surfaceTintColor: Colors.transparent,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: UiTheme.textSecondary, size: 20),
          onPressed: () => Navigator.pop(context)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: UiTheme.border)),
      ),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(color: UiTheme.border, shape: BoxShape.circle),
            child: Icon(icon, color: UiTheme.textHint, size: 44),
          ),
          const SizedBox(height: 20),
          Text(title, style: AppTypography.h3.copyWith(color: UiTheme.textPrimary),
            textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(message, style: AppTypography.bodyMedium.copyWith(
            color: UiTheme.textSecondary, height: 1.5), textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: onAction,
                style: UiTheme.primaryBtn,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ]),
      )),
    );
  }
}

class EmptyScanHistoryScreen extends StatelessWidget {
  const EmptyScanHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => _EmptyState(
    icon: Icons.history_rounded,
    title: 'Chưa có lịch sử quét',
    message: 'Bắt đầu quét domain để xem lịch sử tại đây.',
    actionLabel: 'Quét ngay',
    onAction: () => Navigator.pop(context),
  );
}

class EmptyNotificationsScreen extends StatelessWidget {
  const EmptyNotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => _EmptyState(
    icon: Icons.notifications_none_rounded,
    title: 'Không có thông báo',
    message: 'Bạn sẽ nhận thông báo khi phát hiện mối đe dọa.',
  );
}

class EmptyWhitelistScreen extends StatelessWidget {
  const EmptyWhitelistScreen({super.key});
  @override
  Widget build(BuildContext context) => _EmptyState(
    icon: Icons.playlist_add_check_rounded,
    title: 'Danh sách trắng trống',
    message: 'Thêm domain tin tưởng để không bị cảnh báo nhầm.',
    actionLabel: 'Thêm domain',
    onAction: () => Navigator.pop(context),
  );
}

class EmptyKeywordsScreen extends StatelessWidget {
  const EmptyKeywordsScreen({super.key});
  @override
  Widget build(BuildContext context) => _EmptyState(
    icon: Icons.key_rounded,
    title: 'Chưa có từ khóa',
    message: 'Thêm từ khóa để cải thiện độ chính xác phát hiện.',
    actionLabel: 'Thêm từ khóa',
    onAction: () => Navigator.pop(context),
  );
}

class EmptySearchScreen extends StatelessWidget {
  const EmptySearchScreen({super.key});
  @override
  Widget build(BuildContext context) => _EmptyState(
    icon: Icons.search_off_rounded,
    title: 'Không tìm thấy kết quả',
    message: 'Thử tìm kiếm với từ khóa khác.',
  );
}

// Loading skeleton screen
class SkeletonLoadingScreen extends StatefulWidget {
  const SkeletonLoadingScreen({super.key});
  @override
  State<SkeletonLoadingScreen> createState() => _SkeletonLoadingScreenState();
}

class _SkeletonLoadingScreenState extends State<SkeletonLoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Đang tải...'),
      body: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _skeletonCard(height: 120),
            const SizedBox(height: 12),
            _skeletonCard(height: 60),
            const SizedBox(height: 12),
            _skeletonCard(height: 60),
            const SizedBox(height: 12),
            _skeletonCard(height: 60),
            const SizedBox(height: 20),
            _skeletonCard(height: 200),
          ]),
        ),
      ),
    );
  }

  Widget _skeletonCard({required double height}) => Container(
    height: height,
    decoration: BoxDecoration(
      color: UiTheme.border.withValues(alpha: _anim.value),
      borderRadius: BorderRadius.circular(12),
    ),
  );
}
