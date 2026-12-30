import 'package:flutter/material.dart';

import 'pet.dart';

class LeaderboardEntry {
  final String id;
  final String nameEn;
  final String nameDe;
  final int score;
  final bool isPlayer;
  final Color badgeColor;
  final IconData icon;

  const LeaderboardEntry({
    required this.id,
    required this.nameEn,
    required this.nameDe,
    required this.score,
    this.isPlayer = false,
    required this.badgeColor,
    required this.icon,
  });

  String displayName(bool isGerman) => isGerman ? nameDe : nameEn;
}

class FestivalSeasonState {
  static const int durationDays = 15;

  final int seasonNumber;
  final String startDate; // YYYY-MM-DD
  final int playerScore;
  final PetType? lastRewardedPet;

  const FestivalSeasonState({
    this.seasonNumber = 1,
    required this.startDate,
    this.playerScore = 0,
    this.lastRewardedPet,
  });

  int elapsedDays(DateTime now) {
    final start = DateTime.tryParse(startDate);
    if (start == null) return 0;
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(start.year, start.month, start.day)).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Gentle 1-based day display (1..15).
  int currentDay(DateTime now) => (elapsedDays(now) + 1).clamp(1, durationDays);

  /// True once 15 full days have passed since startDate.
  bool isFinished(DateTime now) => elapsedDays(now) >= durationDays;

  List<LeaderboardEntry> buildStandings(DateTime now) {
    final day = currentDay(now);
    final seasonBoost = (seasonNumber - 1) * 15;

    final entries = <LeaderboardEntry>[
      LeaderboardEntry(
        id: 'player',
        nameEn: 'You & Pets',
        nameDe: 'Du & Tiere',
        score: playerScore,
        isPlayer: true,
        badgeColor: const Color(0xFFFF922B),
        icon: Icons.pets_rounded,
      ),
      LeaderboardEntry(
        id: 'oskar',
        nameEn: 'Oskar Owl',
        nameDe: 'Oskar Eule',
        score: (day * 16 + 20 + seasonBoost),
        badgeColor: const Color(0xFF7B6CF6),
        icon: Icons.nightlight_round,
      ),
      LeaderboardEntry(
        id: 'greta',
        nameEn: 'Greta Hedgehog',
        nameDe: 'Greta Igel',
        score: (day * 13 + 15 + seasonBoost),
        badgeColor: const Color(0xFF5CC85C),
        icon: Icons.eco_rounded,
      ),
      LeaderboardEntry(
        id: 'lotti',
        nameEn: 'Lotti Squirrel',
        nameDe: 'Lotti Eichhörnchen',
        score: (day * 10 + 12 + seasonBoost),
        badgeColor: const Color(0xFFE9A85B),
        icon: Icons.forest_rounded,
      ),
      LeaderboardEntry(
        id: 'bruno',
        nameEn: 'Bruno Badger',
        nameDe: 'Bruno Dachs',
        score: (day * 8 + 10 + seasonBoost),
        badgeColor: const Color(0xFF56C1F0),
        icon: Icons.wb_sunny_rounded,
      ),
      LeaderboardEntry(
        id: 'max',
        nameEn: 'Max Frog',
        nameDe: 'Max Frosch',
        score: (day * 6 + 8 + seasonBoost),
        badgeColor: const Color(0xFF42B883),
        icon: Icons.water_drop_rounded,
      ),
      LeaderboardEntry(
        id: 'nora',
        nameEn: 'Nora Deer',
        nameDe: 'Nora Reh',
        score: (day * 4 + 6 + seasonBoost),
        badgeColor: const Color(0xFFFF8FAB),
        icon: Icons.local_florist_rounded,
      ),
    ];

    entries.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      if (a.isPlayer) return -1;
      if (b.isPlayer) return 1;
      return a.id.compareTo(b.id);
    });
    return entries;
  }

  FestivalSeasonState copyWith({
    int? seasonNumber,
    String? startDate,
    int? playerScore,
    PetType? lastRewardedPet,
    bool clearLastRewardedPet = false,
  }) {
    return FestivalSeasonState(
      seasonNumber: seasonNumber ?? this.seasonNumber,
      startDate: startDate ?? this.startDate,
      playerScore: playerScore ?? this.playerScore,
      lastRewardedPet: clearLastRewardedPet
          ? null
          : (lastRewardedPet ?? this.lastRewardedPet),
    );
  }

  Map<String, dynamic> toJson() => {
        'seasonNumber': seasonNumber,
        'startDate': startDate,
        'playerScore': playerScore,
        'lastRewardedPet': lastRewardedPet?.name,
      };

  factory FestivalSeasonState.fromJson(
    Map<String, dynamic> json,
    String fallbackTodayKey,
  ) {
    final petName = json['lastRewardedPet'] as String?;
    PetType? rewarded;
    if (petName != null) {
      final matches = PetType.values.where((e) => e.name == petName);
      if (matches.isNotEmpty) rewarded = matches.first;
    }
    return FestivalSeasonState(
      seasonNumber: (json['seasonNumber'] as num?)?.toInt() ?? 1,
      startDate: json['startDate'] as String? ?? fallbackTodayKey,
      playerScore: (json['playerScore'] as num?)?.toInt() ?? 0,
      lastRewardedPet: rewarded,
    );
  }
}
