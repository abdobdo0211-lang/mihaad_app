import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../widgets/app_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = [
      'حضور الأطفال',
      'حضور الموظفين',
      'الإيرادات',
      'المصروفات',
      'الاشتراكات',
      'صافي الأرباح',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('التقارير')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          for (final report in reports) ...[
            DataTile(
              title: report,
              subtitle: 'تصدير PDF / Excel / CSV',
              icon: Icons.analytics_outlined,
              color: AppColors.blue,
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
