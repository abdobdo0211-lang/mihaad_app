import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/api_client.dart';
import '../../widgets/app_widgets.dart';
import '../auth/login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home_hero.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: .88),
                    AppColors.ink.withValues(alpha: .78),
                    AppColors.surface,
                  ],
                  stops: const [.0, .55, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(
                  children: [
                    const MihaadLogo(size: 58),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'مِهاد',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'منصة تشغيل حضانات',
                          style: TextStyle(
                            color: Color(0xDDEAF7F0),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 72),
                Text(
                  'نظام إدارة حضانة يختصر اليوم الإداري بالكامل',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'الأطفال، الحضور، الاشتراكات، الموظفين والحركة المالية في تطبيق موبايل خفيف وواضح.',
                  style: TextStyle(
                    color: Color(0xEFFFFFFF),
                    height: 1.8,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => LoginScreen(api: api)),
                  ),
                  icon: const Icon(Icons.login),
                  label: const Text('دخول لوحة الإدارة'),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _showAbout(context),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('عن مِهاد'),
                ),
                const SizedBox(height: 60),
                const _FeatureGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'عن النظام',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 10),
            Text(
              'مِهاد يركز على التشغيل اليومي للحضانة: متابعة حضور، ملفات الأطفال، الاشتراكات، الموظفين، والإيرادات والمصروفات من مسارات قصيرة مناسبة للموبايل.',
              style: TextStyle(color: AppColors.textMuted, height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  @override
  Widget build(BuildContext context) {
    final features = [
      (Icons.child_care_outlined, 'ملفات الأطفال'),
      (Icons.fact_check_outlined, 'الحضور'),
      (Icons.credit_card_outlined, 'الاشتراكات'),
      (Icons.wallet_outlined, 'المالية'),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.8,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, index) {
        final item = features[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white),
          ),
          child: Row(
            children: [
              Icon(item.$1, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.$2,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
