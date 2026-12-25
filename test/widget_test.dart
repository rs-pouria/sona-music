import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sona_music/main.dart';
import 'package:sona_music/models/music_models.dart';
import 'package:sona_music/state/app_controller.dart';

void main() {
  testWidgets('Sona v3.1.0 verifies clean Home, Settings, Glass styles, Similar orbit, and RTL/LTR',
      (tester) async {
    final controller = AppController();
    await tester.pumpWidget(SonaApp(externalController: controller));
    await tester.pump(const Duration(milliseconds: 220));

    // Starts on Now Playing in Persian
    expect(controller.isFa, isTrue);
    expect(find.text('پوسته‌ی نور'), findsOneWidget);

    // Home keeps greeting text, removes language pill
    controller.setTab(AppTab.home);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('میکس روزانه سُنا'), findsOneWidget);
    expect(find.text('EN'), findsNothing);
    final hasGreeting = find.text('صبح بخیر').evaluate().isNotEmpty ||
        find.text('عصر بخیر').evaluate().isNotEmpty ||
        find.text('شب بخیر').evaluate().isNotEmpty;
    expect(hasGreeting, isTrue);

    // Settings has Glass Material picker, NO HyperOS or Library/Storage sections
    controller.setTab(AppTab.smartGuard);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('لیکوئید'), findsOneWidget);
    expect(find.text('ترکیبی'), findsOneWidget);
    expect(find.text('نرم مخملی'), findsOneWidget);
    expect(find.text('شیائومی HyperOS 3+ و اعلان‌ها'), findsNothing);
    expect(find.text('کتابخانه و حافظه'), findsNothing);

    // Switching Glass Material updates controller cleanly
    controller.setGlassStyle(GlassMaterialStyle.soft);
    await tester.pump(const Duration(milliseconds: 120));
    expect(controller.glassStyle, GlassMaterialStyle.soft);
    controller.setGlassStyle(GlassMaterialStyle.liquid);
    await tester.pump(const Duration(milliseconds: 120));
    expect(controller.glassStyle, GlassMaterialStyle.liquid);

    // Orbital Similar renders keyed discs cleanly
    controller.setTab(AppTab.similar);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('مشابه'), findsOneWidget);
    final secondTrack = controller.similarTracks[1];
    expect(find.byKey(ValueKey('orbit_disc_${secondTrack.id}')), findsOneWidget);

    // Switch to English dynamically
    controller.setLanguage('en');
    controller.setTab(AppTab.home);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sona Daily Mix'), findsOneWidget);

    controller.dispose();
  });
}
