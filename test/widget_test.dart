import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppel_hill/config/app_config.dart';
import 'package:hoppel_hill/main.dart';
import 'package:hoppel_hill/services/audio_voice_service.dart';
import 'package:hoppel_hill/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen displays Hoppel Hill, 3 pets, and opens care + mini-games',
      (WidgetTester tester) async {
    final controller = GameController(
      audio: AudioVoiceService(enablePlugins: false),
    );
    await controller.load();

    await tester.pumpWidget(HoppelHillApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(AppConfig.appName), findsOneWidget);
    expect(find.text(AppConfig.taglineEn), findsOneWidget);
    expect(find.byKey(const ValueKey('home_pet_bello')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_pet_luna')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_pet_hoppel')), findsOneWidget);

    // Toggle language to German
    await tester.tap(find.byKey(const ValueKey('toggle_language_button')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(AppConfig.taglineDe), findsOneWidget);

    // Toggle back to English
    await tester.tap(find.byKey(const ValueKey('toggle_language_button')));
    await tester.pump(const Duration(milliseconds: 100));

    // Tap Bello -> Pet Care Screen & Feed Bello
    await tester.tap(find.byKey(const ValueKey('home_pet_bello')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('care_feed_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('care_feed_button')));
    await tester.pump(const Duration(milliseconds: 100));

    // Switch to Luna & Bathe
    await tester.tap(find.byKey(const ValueKey('switch_pet_luna')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('care_bathe_button')));
    await tester.pump(const Duration(milliseconds: 100));

    // Return home
    await tester.tap(find.byKey(const ValueKey('care_back_button')));
    await tester.pumpAndSettle();

    // Open Carrot Mini-Game
    await tester.tap(find.byKey(const ValueKey('nav_carrots_button')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('carrot_hoppel')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('carrot_back_button')));
    await tester.pumpAndSettle();

    // Open Cozy Room, scroll tray to last item, and add it
    await tester.tap(find.byKey(const ValueKey('nav_room_button')));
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
    expect(find.text("Today's Tasks"), findsOneWidget);
    expect(find.text('Sticker Book'), findsOneWidget);
  });
}
