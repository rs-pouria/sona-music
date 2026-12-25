import 'package:flutter_test/flutter_test.dart';
import 'package:auraglass_music/main.dart';
import 'package:auraglass_music/models/music_models.dart';
import 'package:auraglass_music/state/app_controller.dart';

void main() {
  testWidgets('AuraGlass launches in Persian RTL and switches to English LTR', (tester) async {
    final controller = AppController();
    await tester.pumpWidget(AuraGlassApp(externalController: controller));
    await tester.pump(const Duration(milliseconds: 200));

    // Starts on Now Playing in Persian
    expect(controller.isFa, isTrue);
    expect(find.text('پوسته‌ی نور'), findsOneWidget);

    // Switch to Home
    controller.setTab(AppTab.home);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('میکس روزانه سُنا'), findsOneWidget);

    // Switch to English dynamically
    controller.setLanguage('en');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sona Daily Mix'), findsOneWidget);
    controller.dispose();
  });
}
