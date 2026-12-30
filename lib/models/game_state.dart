import '../l10n/app_strings.dart';
import 'daily_challenge.dart';
import 'leaderboard.dart';
import 'pet.dart';
import 'room_item.dart';

class GameState {
  final AppLanguage language;
  final bool soundEnabled;
  final bool voiceEnabled;
  final bool hasUnlockedAll;
  final RoomTheme activeRoom;
  final List<PetType> unlockedPets;
  final Map<PetType, PetState> pets;
  final int totalCarrotsCaught;
  final List<PlacedRoomItem> roomItems;
  final String lastChallengeDate; // YYYY-MM-DD, resets gently without penalty
  final List<DailyTask> dailyTasks;
  final Map<StickerType, int> stickerCounts;
  final FestivalSeasonState season;

  const GameState({
    required this.language,
    required this.soundEnabled,
    required this.voiceEnabled,
    this.hasUnlockedAll = false,
    this.activeRoom = RoomTheme.cozyBedroom,
    this.unlockedPets = PetTypeInfo.starterPets,
    required this.pets,
    required this.totalCarrotsCaught,
    required this.roomItems,
    required this.lastChallengeDate,
    required this.dailyTasks,
    required this.stickerCounts,
    required this.season,
  });

  factory GameState.initial({
    required String todayKey,
    AppLanguage language = AppLanguage.en,
  }) {
    return GameState(
      language: language,
      soundEnabled: true,
      voiceEnabled: true,
      hasUnlockedAll: false,
      activeRoom: RoomTheme.cozyBedroom,
      unlockedPets: PetTypeInfo.starterPets,
      pets: {
        PetType.bello: const PetState(type: PetType.bello, hunger: 2, clean: 4, rest: 4),
        PetType.luna: const PetState(type: PetType.luna, hunger: 3, clean: 2, rest: 4),
        PetType.hoppel: const PetState(type: PetType.hoppel, hunger: 4, clean: 3, rest: 3),
        PetType.fipsi: const PetState(type: PetType.fipsi, hunger: 3, clean: 4, rest: 4),
        PetType.pippa: const PetState(type: PetType.pippa, hunger: 4, clean: 3, rest: 4),
        PetType.milo: const PetState(type: PetType.milo, hunger: 3, clean: 4, rest: 3),
      },
      totalCarrotsCaught: 0,
      roomItems: const [
        PlacedRoomItem(
          id: 'rug_start',
          room: RoomTheme.cozyBedroom,
          type: RoomItemType.rug,
          x: 0.50,
          y: 0.78,
        ),
        PlacedRoomItem(
          id: 'bed_start',
          room: RoomTheme.cozyBedroom,
          type: RoomItemType.bed,
          x: 0.24,
          y: 0.72,
        ),
      ],
      lastChallengeDate: todayKey,
      dailyTasks: defaultDailyTasksForDate(todayKey),
      stickerCounts: const {},
      season: FestivalSeasonState(startDate: todayKey),
    );
  }

  /// Generates 3 gentle daily tasks with zero streak or penalty if a day is missed.
  static List<DailyTask> defaultDailyTasksForDate(String dateKey) {
    final parsed = DateTime.tryParse(dateKey);
    final dayNumber = parsed != null
        ? parsed.difference(DateTime(2025, 1, 1)).inDays
        : dateKey.codeUnits.fold<int>(0, (acc, c) => acc + c);
    final pool = <DailyTask>[
      const DailyTask(
        kind: DailyTaskKind.feedAnyPet,
        target: 1,
        reward: StickerType.goldenBone,
      ),
      const DailyTask(
        kind: DailyTaskKind.batheAnyPet,
        target: 1,
        reward: StickerType.pinkButterfly,
      ),
      const DailyTask(
        kind: DailyTaskKind.catchCarrots,
        target: 5,
        reward: StickerType.happyCarrot,
      ),
      const DailyTask(
        kind: DailyTaskKind.sleepAnyPet,
        target: 1,
        reward: StickerType.cozyMoon,
      ),
      const DailyTask(
        kind: DailyTaskKind.decorateRoom,
        target: 1,
        reward: StickerType.sunnyFlower,
      ),
      const DailyTask(
        kind: DailyTaskKind.feedAnyPet,
        target: 2,
        reward: StickerType.rainbowStar,
      ),
    ];

    final start = dayNumber.abs() % pool.length;
    return List.generate(3, (i) => pool[(start + i) % pool.length]);
  }

  GameState copyWith({
    AppLanguage? language,
    bool? soundEnabled,
    bool? voiceEnabled,
    bool? hasUnlockedAll,
    RoomTheme? activeRoom,
    List<PetType>? unlockedPets,
    Map<PetType, PetState>? pets,
    int? totalCarrotsCaught,
    List<PlacedRoomItem>? roomItems,
    String? lastChallengeDate,
    List<DailyTask>? dailyTasks,
    Map<StickerType, int>? stickerCounts,
    FestivalSeasonState? season,
  }) {
    return GameState(
      language: language ?? this.language,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      hasUnlockedAll: hasUnlockedAll ?? this.hasUnlockedAll,
      activeRoom: activeRoom ?? this.activeRoom,
      unlockedPets: unlockedPets ?? this.unlockedPets,
      pets: pets ?? this.pets,
      totalCarrotsCaught: totalCarrotsCaught ?? this.totalCarrotsCaught,
      roomItems: roomItems ?? this.roomItems,
      lastChallengeDate: lastChallengeDate ?? this.lastChallengeDate,
      dailyTasks: dailyTasks ?? this.dailyTasks,
      stickerCounts: stickerCounts ?? this.stickerCounts,
      season: season ?? this.season,
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language.name,
        'soundEnabled': soundEnabled,
        'voiceEnabled': voiceEnabled,
        'hasUnlockedAll': hasUnlockedAll,
        'activeRoom': activeRoom.name,
        'unlockedPets': unlockedPets.map((e) => e.name).toList(),
        'pets': pets.map((k, v) => MapEntry(k.name, v.toJson())),
        'totalCarrotsCaught': totalCarrotsCaught,
        'roomItems': roomItems.map((e) => e.toJson()).toList(),
        'lastChallengeDate': lastChallengeDate,
        'dailyTasks': dailyTasks.map((e) => e.toJson()).toList(),
        'stickerCounts': stickerCounts.map((k, v) => MapEntry(k.name, v)),
        'season': season.toJson(),
      };

  factory GameState.fromJson(Map<String, dynamic> json, String todayKey) {
    final langName = json['language'] as String? ?? 'en';
    final language = AppLanguage.values.firstWhere(
      (e) => e.name == langName,
      orElse: () => AppLanguage.en,
    );
    final roomName = json['activeRoom'] as String? ?? 'cozyBedroom';
    final activeRoom = RoomTheme.values.firstWhere(
      (e) => e.name == roomName,
      orElse: () => RoomTheme.cozyBedroom,
    );

    final rawUnlocked = json['unlockedPets'] as List<dynamic>? ?? [];
    final unlockedSet = <PetType>{...PetTypeInfo.starterPets};
    for (final name in rawUnlocked.whereType<String>()) {
      final matches = PetType.values.where((e) => e.name == name);
      if (matches.isNotEmpty) unlockedSet.add(matches.first);
    }

    final rawPets = json['pets'] as Map<String, dynamic>? ?? {};
    final pets = <PetType, PetState>{};
    for (final type in PetType.values) {
      final entry = rawPets[type.name];
      if (entry is Map<String, dynamic>) {
        pets[type] = PetState.fromJson(entry);
      } else {
        pets[type] = PetState(type: type);
      }
    }

    final rawItems = json['roomItems'] as List<dynamic>? ?? [];
    final roomItems = rawItems
        .whereType<Map<String, dynamic>>()
        .map(PlacedRoomItem.fromJson)
        .toList();

    final savedDate = json['lastChallengeDate'] as String? ?? '';
    final isNewDay = savedDate != todayKey;

    final rawTasks = json['dailyTasks'] as List<dynamic>? ?? [];
    final dailyTasks = isNewDay || rawTasks.isEmpty
        ? defaultDailyTasksForDate(todayKey)
        : rawTasks
            .whereType<Map<String, dynamic>>()
            .map(DailyTask.fromJson)
            .toList();

    final rawStickers = json['stickerCounts'] as Map<String, dynamic>? ?? {};
    final stickerCounts = <StickerType, int>{};
    for (final entry in rawStickers.entries) {
      final match = StickerType.values.where((e) => e.name == entry.key);
      if (match.isNotEmpty) {
        stickerCounts[match.first] = (entry.value as num?)?.toInt() ?? 0;
      }
    }

    final rawSeason = json['season'] as Map<String, dynamic>?;
    final season = rawSeason != null
        ? FestivalSeasonState.fromJson(rawSeason, todayKey)
        : FestivalSeasonState(startDate: todayKey);

    return GameState(
      language: language,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      voiceEnabled: json['voiceEnabled'] as bool? ?? true,
      hasUnlockedAll: json['hasUnlockedAll'] as bool? ?? false,
      activeRoom: activeRoom,
      unlockedPets: unlockedSet.toList(),
      pets: pets,
      totalCarrotsCaught: (json['totalCarrotsCaught'] as num?)?.toInt() ?? 0,
      roomItems: roomItems,
      lastChallengeDate: todayKey,
      dailyTasks: dailyTasks,
      stickerCounts: stickerCounts,
      season: season,
    );
  }
}
