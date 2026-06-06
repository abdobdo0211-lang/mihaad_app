import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/app_theme.dart';
import '../../../domain/models/child_model.dart';
import '../../../widgets/app_widgets.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, required this.child});

  final ChildModel child;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  final List<String> _attachments = [];
  XFile? _pickedImage;

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _pickedImage = image);
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final file = result?.files.single;
    if (file != null) setState(() => _attachments.add(file.name));
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    return Scaffold(
      appBar: AppBar(title: Text(child.name)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.mint,
                    backgroundImage:
                        _pickedImage == null && child.photoUrl != null
                        ? CachedNetworkImageProvider(child.photoUrl!)
                        : null,
                    child: _pickedImage == null && child.photoUrl == null
                        ? const Icon(Icons.child_care, size: 34)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          child.sectionName ?? 'بدون فصل',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'رفع صورة',
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_camera_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ProfileBlock(
            title: 'بيانات ولي الأمر',
            children: [
              DataTile(
                title: child.guardianName ?? 'ولي الأمر',
                subtitle: child.guardianPhone ?? 'لا يوجد رقم',
                icon: Icons.family_restroom_outlined,
              ),
            ],
          ),
          _ProfileBlock(
            title: 'الحضور والانصراف',
            children: const [
              DataTile(
                title: 'سجل اليوم',
                subtitle: 'جاهز للربط مع QR attendance و safe release workflow',
                icon: Icons.fact_check_outlined,
                badge: 'Attendance',
              ),
            ],
          ),
          _ProfileBlock(
            title: 'الاشتراك والمدفوعات',
            children: const [
              DataTile(
                title: 'الاشتراك الحالي',
                subtitle: 'يعرض الحالة، تاريخ الانتهاء، وقيمة الاشتراك',
                icon: Icons.credit_card_outlined,
              ),
              SizedBox(height: 10),
              DataTile(
                title: 'سجل المدفوعات',
                subtitle: 'Recent invoices and payment history',
                icon: Icons.receipt_long_outlined,
              ),
            ],
          ),
          _ProfileBlock(
            title: 'الملاحظات الطبية والطوارئ',
            children: [
              DataTile(
                title: 'Medical notes',
                subtitle: child.medicalNotes ?? 'لا توجد ملاحظات طبية',
                icon: Icons.medical_information_outlined,
              ),
              const SizedBox(height: 10),
              DataTile(
                title: 'Emergency contacts',
                subtitle: child.emergencyContacts.isEmpty
                    ? 'لا توجد جهات اتصال طوارئ'
                    : child.emergencyContacts.join('، '),
                icon: Icons.emergency_outlined,
              ),
            ],
          ),
          _ProfileBlock(
            title: 'الملفات والمرفقات',
            trailing: FilledButton.icon(
              onPressed: _pickPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('رفع PDF'),
            ),
            children: [
              if (_attachments.isEmpty)
                const EmptyState(message: 'لا توجد مرفقات حاليا')
              else
                ..._attachments.map(
                  (file) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DataTile(
                      title: file,
                      subtitle: 'ملف مرفق محلي بانتظار الرفع',
                      icon: Icons.attach_file,
                    ),
                  ),
                ),
            ],
          ),
          _ProfileBlock(
            title: 'تاريخ النشاط',
            children: const [
              DataTile(
                title: 'آخر تحديث',
                subtitle: 'يظهر هنا سجل النشاط بعد ربط audit logs',
                icon: Icons.history_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileBlock extends StatelessWidget {
  const _ProfileBlock({
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
