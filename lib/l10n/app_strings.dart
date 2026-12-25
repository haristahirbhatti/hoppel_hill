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
}
