import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppel_hill/config/app_config.dart';
import 'package:hoppel_hill/main.dart';
import 'package:hoppel_hill/services/ad_service.dart';
import 'package:hoppel_hill/services/audio_voice_service.dart';
import 'package:hoppel_hill/services/purchase_service.dart';
import 'package:hoppel_hill/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen, parental gate, settings, care, mini-game, room & stickers',
      (WidgetTester tester) async {
    final controller = GameController(
      audio: AudioVoiceService(enablePlugins: false),
      ads: AdService(enableNativeBridge: false),
      purchases: PurchaseService(enableStorePlugin: false, onUnlocked: () {}),
    );
    await controller.load();

    await tester.pumpWidget(HoppelHillApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(AppConfig.appName), findsOneWidget);
    expect(find.text(AppConfig.taglineEn), findsOneWidget);
    expect(find.byKey(const ValueKey('home_privacy_button')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home_parent_settings_button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('home_pet_bello')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_pet_luna')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_pet_hoppel')), findsOneWidget);

    // Open Parent Settings via Parental Gate
    await tester.tap(find.byKey(const ValueKey('home_parent_settings_button')));
    await tester.pumpAndSettle();

    final questionText =
        tester.widget<Text>(find.byKey(const ValueKey('parent_gate_question'))).data!;
    final parts = questionText.replaceAll(' = ?', '').split(' × ');
    final answer = int.parse(parts[0]) * int.parse(parts[1]);
    await tester.tap(find.byKey(ValueKey('parent_gate_choice_$answer')));
    await tester.pumpAndSettle();

    // Switch language to German inside Parent Settings and unlock extra rooms in debug
    await tester.tap(find.text('DE'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('debug_unlock_switch')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(AppConfig.taglineDe), findsOneWidget);

    // Tap Bello -> Pet Care Screen & Feed Bello
    await tester.tap(find.byKey(const ValueKey('home_pet_bello')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('care_feed_button')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('care_back_button')));
    await tester.pumpAndSettle();

    // Open Carrot Mini-Game
    await tester.tap(find.byKey(const ValueKey('nav_carrots_button')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('carrot_hoppel')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('carrot_back_button')));
    await tester.pumpAndSettle();

    // Open Cozy Room, switch to unlocked Garden Room, scroll tray, and add item
    await tester.tap(find.byKey(const ValueKey('nav_room_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('room_tab_gardenPlayroom')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tray_scroll_right')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tray_scroll_right')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tray_item_carrotPlush')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('room_back_button')));
    await tester.pumpAndSettle();

    // Open Daily Challenges & Sticker Book
    await tester.tap(find.byKey(const ValueKey('nav_challenges_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('daily_back_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('daily_back_button')));
    await tester.pumpAndSettle();

    // Open 15-Day Leaderboard
    await tester.tap(find.byKey(const ValueKey('nav_leaderboard_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('unlockable_pet_fipsi')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('leaderboard_back_button')));
    await tester.pumpAndSettle();
  });
}
