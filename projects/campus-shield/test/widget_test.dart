import 'package:campus_shield/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> start(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CampusShield());
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final item = find.text(label);
    if (item.evaluate().isEmpty) {
      await tester.scrollUntilVisible(item, 180);
    } else {
      await tester.ensureVisible(item);
    }
    await tester.pumpAndSettle();
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  testWidgets('a lesson updates the dashboard after it is marked read', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('0/3'), findsOneWidget);
    await tapText(tester, 'انتبه للتصيّد');
    await tapText(tester, 'كمّلت قراءة الدرس');
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets(
    'quiz gives feedback, scores answers and returns to the dashboard',
    (tester) async {
      await start(tester);
      await tapText(tester, 'جرّب الاختبار');
      await tapText(tester, 'أضغط على رابط الإيميل');
      expect(find.text('خلّينا نشوف الجواب'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(
                OutlinedButton,
                'أفتح بوابة الجامعة من رابط رسمي حافظه',
              ),
            )
            .onPressed,
        isNull,
      );
      await tapText(tester, 'السؤال الجاي');
      await tapText(tester, 'كلمة مرور خاصة بالحساب من مدير كلمات المرور');
      await tapText(tester, 'السؤال الجاي');
      await tapText(tester, 'أثبّت التحديث من إعدادات الموبايل');
      await tapText(tester, 'شوف النتيجة');
      expect(find.text('2 / 3'), findsOneWidget);
      await tapText(tester, 'ارجع للرئيسية');
      expect(find.text('2/3'), findsOneWidget);
    },
  );

  testWidgets('checklist validates blank input and updates the count', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, 'عاداتي');
    await tapText(tester, 'ضيف عادة خاصة بيك');
    await tapText(tester, 'ضيف العادة');
    expect(find.text('اكتب عادة بالأول.'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      '  أراجع خيارات استرجاع حسابي  ',
    );
    await tapText(tester, 'ضيف العادة');
    await tapText(tester, 'أراجع خيارات استرجاع حسابي');
    expect(find.text('كمّلت 1 من 5'), findsOneWidget);
    await tapText(tester, 'أراجع خيارات استرجاع حسابي');
    expect(find.text('كمّلت 0 من 5'), findsOneWidget);
  });
}
