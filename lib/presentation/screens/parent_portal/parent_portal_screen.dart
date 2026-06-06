import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../widgets/app_widgets.dart';

class ParentPortalScreen extends StatelessWidget {
  const ParentPortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بوابة ولي الأمر')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          DataTile(
            title: 'متابعة الحضور',
            subtitle: 'عرض حضور وانصراف الطفل وإشعارات الانصراف',
            icon: Icons.fact_check_outlined,
            color: AppColors.primary,
          ),
          SizedBox(height: 10),
          DataTile(
            title: 'الصور والأنشطة',
            subtitle: 'صور الطفل، الواجبات، والأنشطة اليومية',
            icon: Icons.photo_library_outlined,
            color: AppColors.blue,
          ),
          SizedBox(height: 10),
          DataTile(
            title: 'الفواتير والاشتراك',
            subtitle: 'الاشتراك الحالي، الفواتير، وحالة الدفع',
            icon: Icons.receipt_long_outlined,
            color: AppColors.gold,
          ),
          SizedBox(height: 10),
          DataTile(
            title: 'الشات مع الإدارة',
            subtitle: 'محادثة مباشرة مع إدارة الحضانة',
            icon: Icons.chat_bubble_outline,
            color: AppColors.rose,
          ),
        ],
      ),
    );
  }
}
