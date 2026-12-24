import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sihhati_app/app.dart';
import 'package:sihhati_app/providers/health_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SihhatiApp renders RTL dashboard and navigates across tabs',
      (WidgetTester tester) async {
    final controller = HealthController();
    await controller.initialize();

    await tester.pumpWidget(SihhatiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('مؤشر صحتك اليومي'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الماء'), findsWidgets);
    expect(find.text('الأدوية'), findsWidgets);
    expect(find.text('النوم'), findsWidgets);
    expect(find.text('الإعدادات'), findsOneWidget);

    final initialWater = controller.todayWaterMl;
    await tester.tap(find.text('+250 مل'));
    await tester.pumpAndSettle();
    expect(controller.todayWaterMl, initialWater + 250);

    await tester.tap(find.text('الأدوية').last);
    await tester.pumpAndSettle();
    expect(find.text('إدارة الأدوية'), findsOneWidget);

    await tester.tap(find.text('النوم').last);
    await tester.pumpAndSettle();
    expect(find.text('تتبع النوم والراحة'), findsOneWidget);

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات والتقارير'), findsOneWidget);

    await tester.tap(find.text('الماء').last);
    await tester.pumpAndSettle();
    expect(find.text('تتبع شرب الماء'), findsOneWidget);
  });
}
