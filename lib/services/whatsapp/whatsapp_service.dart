import 'package:flutter/services.dart';

class WhatsAppService {
  const WhatsAppService();

  Future<void> sendReminder({
    required String phone,
    required String message,
  }) async {
    final normalized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse(
      'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}',
    );
    await SystemChannels.platform.invokeMethod<void>(
      'SystemNavigator.routeInformationUpdated',
      {'uri': uri.toString()},
    );
  }

  String subscriptionReminder(String childName, String date) {
    return 'تنبيه من مِهاد: اشتراك $childName قرب على الانتهاء بتاريخ $date.';
  }

  String attendanceAlert(String childName, String status) {
    return 'تنبيه حضور من مِهاد: حالة $childName هي $status.';
  }

  String paymentReminder(String childName, num amount) {
    return 'تذكير دفع من مِهاد: يوجد مبلغ $amount ريال على ملف $childName.';
  }
}
