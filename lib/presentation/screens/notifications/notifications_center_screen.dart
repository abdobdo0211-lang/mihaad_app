import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../widgets/app_widgets.dart';

class NotificationsCenterScreen extends StatelessWidget {
  const NotificationsCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('اشتراك قرب الانتهاء', 'راجع الاشتراكات التي تحتاج متابعة.'),
      ('غياب طفل', 'تأكد من التواصل مع ولي الأمر.'),
      ('تأخر دفع', 'يوجد مبلغ يحتاج تحصيل.'),
      ('حضور موظف', 'تم تسجيل حضور موظف.'),
      ('إشعار إداري', 'رسالة عامة من الإدارة.'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('مركز الإشعارات')),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemBuilder: (_, index) {
          final item = items[index];
          return DataTile(
            title: item.$1,
            subtitle: item.$2,
            icon: Icons.notifications_active_outlined,
            color: AppColors.primary,
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemCount: items.length,
      ),
    );
  }
}
