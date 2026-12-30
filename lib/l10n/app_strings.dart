import '../config/app_config.dart';
import '../models/daily_challenge.dart';
import '../models/pet.dart';
import '../models/room_item.dart';

enum AppLanguage { en, de }

class AppStrings {
  final AppLanguage language;

  const AppStrings(this.language);

  bool get isGerman => language == AppLanguage.de;

  String get appName => AppConfig.appName;
  String get tagline => isGerman ? AppConfig.taglineDe : AppConfig.taglineEn;

  String get homeVoiceWelcome => isGerman
      ? 'Willkommen auf dem Hoppel-Hügel! Tippe auf ein Haustier!'
      : 'Welcome to Hoppel Hill! Tap a pet to play!';

  String get languageLabel => isGerman ? 'Deutsch' : 'English';

  // Pet Names
  String petName(PetType type) {
    switch (type) {
      case PetType.bello:
        return 'Bello';
      case PetType.luna:
        return 'Luna';
      case PetType.hoppel:
        return 'Hoppel';
      case PetType.fipsi:
        return 'Fipsi';
      case PetType.pippa:
        return 'Pippa';
      case PetType.milo:
        return 'Milo';
    }
  }

  String petSpecies(PetType type) {
    switch (type) {
      case PetType.bello:
        return isGerman ? 'Welpe' : 'Puppy';
      case PetType.luna:
        return isGerman ? 'Kätzchen' : 'Kitten';
      case PetType.hoppel:
        return isGerman ? 'Häschen' : 'Bunny';
      case PetType.fipsi:
        return isGerman ? 'Fuchs' : 'Fox';
      case PetType.pippa:
        return isGerman ? 'Entchen' : 'Duckling';
      case PetType.milo:
        return isGerman ? 'Bärchen' : 'Bear Cub';
    }
  }

  String petGreetingVoice(PetType type) {
    final name = petName(type);
    return isGerman
        ? 'Hallo! Das ist $name. Was möchtest du tun?'
        : 'Hello! This is $name. What would you like to do?';
  }

  // Care Actions
  String get feedLabel => isGerman ? 'Füttern' : 'Feed';
  String get batheLabel => isGerman ? 'Baden' : 'Bathe';
  String get sleepLabel => isGerman ? 'Schlafen' : 'Sleep';

  String get hungerLabel => isGerman ? 'Hunger' : 'Tummy';
  String get cleanLabel => isGerman ? 'Sauber' : 'Clean';
  String get restLabel => isGerman ? 'Ausgeruht' : 'Rested';

  String feedVoice(PetType type) {
    final name = petName(type);
    return isGerman
        ? 'Lecker! $name freut sich über das Essen!'
        : 'Yummy! $name loves the tasty treat!';
  }

  String batheVoice(PetType type) {
    final name = petName(type);
    return isGerman
        ? 'Plitsch platsch! $name wird blitzsauber!'
        : 'Splash splash! $name is getting sparkly clean!';
  }

  String sleepVoice(PetType type) {
    final name = petName(type);
    return isGerman
        ? 'Gute Nacht, $name! Schlaf schön!'
        : 'Good night, $name! Sweet dreams!';
  }

  String wakeVoice(PetType type) {
    final name = petName(type);
    return isGerman
        ? 'Guten Morgen, $name! Gut geschlafen!'
        : 'Good morning, $name! Feeling cozy and rested!';
  }

  // Navigation
  String get carrotsNav => isGerman ? 'Möhren' : 'Carrots';
  String get roomNav => isGerman ? 'Zimmer' : 'Room';
  String get challengesNav => isGerman ? 'Sticker' : 'Stickers';

  // Carrot Mini-Game
  String get carrotGameTitle =>
      isGerman ? 'Möhren fangen!' : 'Catch the Carrots!';
  String get carrotGameVoice => isGerman
      ? 'Hilf Hoppel, die fallenden Möhren zu fangen!'
      : 'Help Hoppel catch the falling carrots!';
  String get carrotGameCompleteTitle =>
      isGerman ? 'Super gemacht!' : 'Yay! Great Job!';
  String get carrotGameCompleteVoice => isGerman
      ? 'Wunderbar! Hoppel hat ganz viele Möhren gesammelt!'
      : 'Hooray! Hoppel caught lots of yummy carrots!';
  String get playAgain => isGerman ? 'Nochmal' : 'Play Again';

  // Room Decorator
  String get roomTitle => isGerman ? 'Hoppels Zimmer' : 'Cozy Room';
  String get roomVoice => isGerman
      ? 'Ziehe schöne Sachen ins Zimmer!'
      : 'Drag cozy things into the room!';
  String get clearRoom => isGerman ? 'Aufräumen' : 'Tidy Up';

  String roomItemLabel(RoomItemType type) {
    switch (type) {
      case RoomItemType.bed:
        return isGerman ? 'Bett' : 'Bed';
      case RoomItemType.bowl:
        return isGerman ? 'Napf' : 'Bowl';
      case RoomItemType.plant:
        return isGerman ? 'Pflanze' : 'Plant';
      case RoomItemType.ball:
        return isGerman ? 'Ball' : 'Ball';
      case RoomItemType.rug:
        return isGerman ? 'Teppich' : 'Rug';
      case RoomItemType.lamp:
        return isGerman ? 'Lampe' : 'Lamp';
      case RoomItemType.carrotPlush:
        return isGerman ? 'Möhrchen' : 'Plushie';
    }
  }

  // Daily Challenges & Stickers
  String get dailyTitle =>
      isGerman ? 'Heutige Aufgaben' : "Today's Tasks";
  String get dailySubtitle => isGerman
      ? 'Kein Stress! Sammle jeden Tag Sticker, wann du magst.'
      : 'No rush! Collect stickers whenever you feel like playing.';
  String get dailyVoice => isGerman
      ? 'Schau dir deine kleinen Aufgaben und Sticker an!'
      : 'Look at today’s gentle tasks and your sticker book!';
  String get stickerBookTitle =>
      isGerman ? 'Sticker-Album' : 'Sticker Book';
  String get allDoneMessage => isGerman
      ? 'Alle Sticker für heute gesammelt!'
      : 'All stickers collected for today!';

  String challengeLabel(DailyTaskKind kind) {
    switch (kind) {
      case DailyTaskKind.feedAnyPet:
        return isGerman ? 'Ein Tier füttern' : 'Feed a pet';
      case DailyTaskKind.batheAnyPet:
        return isGerman ? 'Ein Tier baden' : 'Give a bath';
      case DailyTaskKind.sleepAnyPet:
        return isGerman ? 'Ein Tier schlafen legen' : 'Tuck a pet into bed';
      case DailyTaskKind.catchCarrots:
        return isGerman ? '5 Möhren fangen' : 'Catch 5 carrots';
      case DailyTaskKind.decorateRoom:
        return isGerman ? 'Zimmer dekorieren' : 'Decorate the room';
    }
  }

  String stickerName(StickerType sticker) {
    switch (sticker) {
      case StickerType.goldenBone:
        return isGerman ? 'Goldener Knochen' : 'Golden Bone';
      case StickerType.pinkButterfly:
        return isGerman ? 'Schmetterling' : 'Butterfly';
      case StickerType.rainbowStar:
        return isGerman ? 'Regenbogenstern' : 'Rainbow Star';
      case StickerType.happyCarrot:
        return isGerman ? 'Fröhliche Möhre' : 'Happy Carrot';
      case StickerType.cozyMoon:
        return isGerman ? 'Kuschel-Mond' : 'Cozy Moon';
      case StickerType.sunnyFlower:
        return isGerman ? 'Sonnenblume' : 'Sunny Flower';
    }
  }

  String get voiceOnLabel => isGerman ? 'Stimme an' : 'Voice On';
  String get voiceOffLabel => isGerman ? 'Stimme aus' : 'Voice Off';
  String get soundOnLabel => isGerman ? 'Ton an' : 'Sound On';
  String get soundOffLabel => isGerman ? 'Ton aus' : 'Sound Off';

  // Milestone 5: Parental Gate, Settings, Privacy & Purchase
  String get parentGateTitle =>
      isGerman ? 'Nur für Erwachsene' : 'Parents Only';
  String get parentGatePrompt => isGerman
      ? 'Bitte löse diese Aufgabe, um fortzufahren:'
      : 'Please solve this problem to continue:';
  String get parentGateWrong => isGerman
      ? 'Fast! Versuch es noch einmal.'
      : 'Not quite! Please try again.';
  String get cancelLabel => isGerman ? 'Abbrechen' : 'Cancel';

  String get parentSettingsTitle =>
      isGerman ? 'Elternbereich' : 'Parent Settings';
  String get languageSettingTitle => isGerman ? 'Sprache' : 'Language';
  String get soundSettingTitle => isGerman ? 'Soundeffekte' : 'Sound Effects';
  String get voiceSettingTitle =>
      isGerman ? 'Sprachansagen' : 'Voice Instructions';

  String purchaseBundleTitle({required bool isAndroid}) {
    if (isAndroid) {
      return isGerman
          ? 'Werbung entfernen + Extra-Zimmer'
          : 'Remove Ads + Extra Rooms';
    }
    return isGerman ? 'Extra-Zimmer freischalten' : 'Extra Rooms';
  }

  String purchaseBundleSubtitle({required bool isAndroid}) {
    if (isAndroid) {
      return isGerman
          ? 'Einmaliger Kauf: keine Werbung mehr und 2 neue Zimmer!'
          : 'One-time purchase: no more ads plus 2 extra rooms!';
    }
    return isGerman
        ? 'Einmaliger Kauf: schaltet 2 neue Zimmer zum Dekorieren frei!'
        : 'One-time purchase: unlocks 2 extra rooms to decorate!';
  }

  String get unlockedLabel => isGerman ? 'Freigeschaltet!' : 'Unlocked!';
  String get buyOnceLabel => isGerman ? 'Freischalten' : 'Unlock';
  String get restorePurchaseLabel =>
      isGerman ? 'Kauf wiederherstellen' : 'Restore Purchase';
  String get purchaseSuccessMsg => isGerman
      ? 'Vielen Dank! Alles wurde freigeschaltet.'
      : 'Thank you! Everything is now unlocked.';
  String get purchaseRestoredMsg => isGerman
      ? 'Käufe wurden geprüft.'
      : 'Purchases checked and restored.';
  String get storeUnavailableMsg => isGerman
      ? 'Store offline oder nicht eingerichtet. Im Testmodus kannst du unten testen.'
      : 'Store unavailable offline. You can test the unlock below in debug mode.';
  String get debugUnlockLabel => isGerman
      ? 'Test-Freischaltung (nur Entwicklung)'
      : 'Test Unlock (Development Only)';

  String get privacyButtonLabel => isGerman ? 'Datenschutz' : 'Privacy';
  String get privacyTitle =>
      isGerman ? 'Datenschutzerklärung' : 'Privacy Policy';
  String get privacySummary => isGerman
      ? '• Hoppel Hill funktioniert komplett offline und speichert Fortschritte nur auf diesem Gerät.\n'
          '• Keine Konten, kein Chat, keine Analysen, kein Standort, keine Kamera und kein Mikrofon.\n'
          '• Android: zeigt nur kindgerechte, nicht-personalisierte Werbung nach abgeschlossenen Aktivitäten (ohne Werbe-ID).\n'
          '• iOS: enthält keine Werbung von Drittanbietern.\n'
          '• Einstellungen, Käufe und externe Links sind durch eine Kindersicherung geschützt.'
      : '• Hoppel Hill works offline and saves progress only on this device.\n'
          '• No accounts, chat, analytics, location, camera, or microphone.\n'
          '• Android: shows only child-directed, non-personalized Families ads after finished activities (with no Advertising ID).\n'
          '• iOS: contains no third-party ads.\n'
          '• Settings, purchases, and external links are protected behind a parental gate.';
  String get openOnlinePolicyLabel => isGerman
      ? 'Online-Datenschutz öffnen'
      : 'Open Online Privacy Policy';

  String roomThemeName(RoomTheme theme) {
    switch (theme) {
      case RoomTheme.cozyBedroom:
        return isGerman ? 'Schlafzimmer' : 'Cozy Room';
      case RoomTheme.gardenPlayroom:
        return isGerman ? 'Gartenzimmer' : 'Garden Room';
      case RoomTheme.starryAttic:
        return isGerman ? 'Sternenzimmer' : 'Starry Loft';
    }
  }

  String get extraRoomsLockedTip => isGerman
      ? 'Extra-Zimmer im Elternbereich freischalten'
      : 'Unlock extra rooms in Parent Settings';

  // 15-Day Leaderboard & Animal Unlocking
  String get leaderboardNav => isGerman ? 'Rangliste' : 'Top 3';
  String get leaderboardTitle =>
      isGerman ? '15-Tage-Hügelfest' : '15-Day Hill Festival';
  String get leaderboardVoice => isGerman
      ? 'Spiele mit deinen Tieren und sammle Punkte für die Top drei!'
      : 'Play with your pets and collect points for the Top 3!';
  String festivalDayLabel(int day, int total) =>
      isGerman ? 'Tag $day von $total' : 'Day $day of $total';
  String get leaderboardSubtitle => isGerman
      ? 'Top 3 nach 15 Tagen schalten ein neues Tier frei!'
      : 'Reach the Top 3 after 15 days to unlock a new animal!';
  String get unlockableFriendsTitle =>
      isGerman ? 'Neue Tierfreunde' : 'New Animal Friends';
  String get seasonDoneTop3Title =>
      isGerman ? 'Hurra! Top 3 erreicht!' : 'Hooray! Top 3 Finish!';
  String seasonDoneTop3Body(String petName) => isGerman
      ? 'Du hast ein neues Tier freigeschaltet: $petName!'
      : 'You unlocked a brand-new friend: $petName!';
  String get seasonDoneKeepPlayingTitle =>
      isGerman ? '15 Tage geschafft!' : '15 Days Complete!';
  String get seasonDoneKeepPlayingBody => isGerman
      ? 'Kein Problem! Eine neue 15-Tage-Runde wartet schon auf dich.'
      : 'No worries! A fresh 15-day festival is ready whenever you want to play.';
  String get claimAndContinueLabel =>
      isGerman ? 'Weiter & Freischalten!' : 'Claim & Start Next!';
  String get startNextSeasonLabel =>
      isGerman ? 'Neue Runde starten' : 'Start Next 15 Days';
  String get pointsShort => isGerman ? 'Pkt' : 'pts';
  String get debugFestivalTestLabel => isGerman
      ? '15-Tage-Top-3-Belohnung testen (Entwicklung)'
      : 'Test 15-Day Top 3 Reward (Dev Only)';
  String get debugFestivalTestApplied => isGerman
      ? 'Tag 15 bereit! Öffne jetzt die Rangliste.'
      : 'Day 15 ready! Open Top 3 Leaderboard to claim the new animal.';
}
