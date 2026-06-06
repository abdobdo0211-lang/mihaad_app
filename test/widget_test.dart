import 'package:flutter_test/flutter_test.dart';

import 'package:mihaad_app/data/api_client.dart';
import 'package:mihaad_app/main.dart';

void main() {
  testWidgets('Mihaad app starts with readable Arabic splash text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MihaadApp(api: ApiClient()));

    expect(find.text('مِهاد'), findsOneWidget);
    expect(find.text('تشغيل حضانتك من شاشة واحدة'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));
  });
}
