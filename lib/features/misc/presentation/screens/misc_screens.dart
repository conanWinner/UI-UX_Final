import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// ── Share Result ──────────────────────────────────────────────────────────────
class ShareResultScreen extends StatelessWidget {
  const ShareResultScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Chia sẻ kết quả'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: UiTheme.danger.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(Icons.dangerous_rounded, color: UiTheme.danger, size: 30),
              ),
              const SizedBox(height: 12),
              Text('fabet.com', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 4),
              UiTheme.badge('⚠️ VI PHẠM - Cờ bạc', UiTheme.danger),
              const SizedBox(height: 12),
              Text('Được quét bởi ShieldNet • 07/04/2026',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
            ]),
          ),
          const SizedBox(height: 24),
          Text('Chia sẻ qua', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _shareBtn(Icons.message_rounded, 'Tin nhắn', const Color(0xFF25D366)),
            _shareBtn(Icons.facebook_rounded, 'Facebook', const Color(0xFF1877F2)),
            _shareBtn(Icons.copy_rounded, 'Sao chép', UiTheme.primary),
            _shareBtn(Icons.more_horiz_rounded, 'Khác', UiTheme.textSecondary),
          ]),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: UiTheme.sectionDecoration,
            child: Row(children: [
              const Icon(Icons.link_rounded, size: 18, color: UiTheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text('https://shieldnet.vn/result/fabet.com',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary))),
              Icon(Icons.copy_rounded, size: 16, color: UiTheme.primary),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _shareBtn(IconData icon, String label, Color color) => Column(children: [
    Container(
      width: 52, height: 52,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 24),
    ),
    const SizedBox(height: 6),
    Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
  ]);
}

// ── App Rating Prompt ─────────────────────────────────────────────────────────
class AppRatingScreen extends StatefulWidget {
  const AppRatingScreen({super.key});
  @override
  State<AppRatingScreen> createState() => _AppRatingScreenState();
}

class _AppRatingScreenState extends State<AppRatingScreen> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.shield_rounded, color: UiTheme.primary, size: 44),
            ),
            const SizedBox(height: 24),
            Text('Bạn thích ShieldNet không?', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary),
              textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Đánh giá của bạn giúp chúng tôi cải thiện ứng dụng',
              style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary),
              textAlign: TextAlign.center),
            const SizedBox(height: 32),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) =>
              GestureDetector(
                onTap: () => setState(() => _rating = i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(i < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: i < _rating ? UiTheme.warning : UiTheme.border, size: 44),
                ),
              ))),
            const SizedBox(height: 40),
            if (_rating >= 4) ...[
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: UiTheme.primaryBtn,
                  child: const Text('Đánh giá trên Play Store'),
                ),
              ),
            ] else if (_rating > 0) ...[
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: UiTheme.primaryBtn,
                  child: const Text('Gửi phản hồi cho chúng tôi'),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Để sau', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Search Screen ─────────────────────────────────────────────────────────────
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _recent = ['fabet.com', 'google.com', 'shopee.vn'];
  final _results = [
    {'domain': 'fabet.com', 'type': 'Cờ bạc', 'result': 1},
    {'domain': 'fabet.net', 'type': 'Cờ bạc', 'result': 1},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: AppBar(
        backgroundColor: UiTheme.bgCard, elevation: 0, surfaceTintColor: Colors.transparent,
        title: TextField(
          controller: _ctrl, autofocus: true,
          onChanged: (_) => setState(() {}),
          style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
          decoration: InputDecoration(
            hintText: 'Tìm kiếm domain, lịch sử...',
            hintStyle: AppTypography.bodyMedium.copyWith(color: UiTheme.textHint),
            border: InputBorder.none,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: UiTheme.textSecondary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: UiTheme.border)),
      ),
      body: _ctrl.text.isEmpty ? _buildRecent() : _buildResults(),
    );
  }

  Widget _buildRecent() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Tìm kiếm gần đây', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 12),
      ..._recent.map((r) => ListTile(
        leading: Icon(Icons.history_rounded, color: UiTheme.textHint, size: 20),
        title: Text(r, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
        trailing: Icon(Icons.north_west_rounded, color: UiTheme.textHint, size: 16),
        onTap: () => setState(() => _ctrl.text = r),
        contentPadding: EdgeInsets.zero,
      )),
    ]),
  );

  Widget _buildResults() => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: _results.length,
    itemBuilder: (_, i) {
      final r = _results[i];
      final color = r['result'] == 0 ? UiTheme.success : UiTheme.danger;
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: UiTheme.sectionDecoration,
        child: Row(children: [
          Icon(r['result'] == 0 ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${r['domain']}', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
            Text('${r['type']}', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
          ])),
          UiTheme.badge(r['result'] == 0 ? 'An toàn' : 'Vi phạm', color),
        ]),
      );
    },
  );
}
