import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/leaderboard.dart';
import '../models/pet.dart';
import '../state/game_controller.dart';
import '../widgets/art/hill_background.dart';
import '../widgets/art/pet_avatar.dart';
import '../widgets/big_icon_button.dart';
import 'pet_care_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  final GameController controller;

  const LeaderboardScreen({super.key, required this.controller});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  PetType? _justUnlocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.speakPrompt(
          widget.controller.strings.leaderboardVoice,
        );
      }
    });
  }

  Future<void> _claimReward() async {
    final unlocked = await widget.controller.claimSeasonRewardAndStartNext();
    if (!mounted) return;
    setState(() => _justUnlocked = unlocked);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final day = widget.controller.festivalDay();
        final isFinished = widget.controller.isFestivalComplete();
        final entries = widget.controller.leaderboardEntries();
        final rank = widget.controller.playerRank();
        final nextPet = widget.controller.nextUnlockablePet;

        return Scaffold(
          body: HillBackground(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    child: Row(
                      children: [
                        BigIconButton(
                          key: const ValueKey('leaderboard_back_button'),
                          color: Colors.white,
                          foregroundColor: AppConfig.warmBrown,
                          size: 54,
                          icon: const Icon(Icons.arrow_back_rounded),
                          onTap: () {
                            widget.controller.playTap();
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppConfig.sunnyYellow,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Text(
                              s.leaderboardTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppConfig.warmBrown,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        BigIconButton(
                          color: AppConfig.carrotOrange,
                          size: 54,
                          icon: const Icon(Icons.record_voice_over_rounded),
                          onTap: () =>
                              widget.controller.speakPrompt(s.leaderboardVoice),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                      children: [
                        if (_justUnlocked != null)
                          _UnlockedCelebrationCard(
                            petType: _justUnlocked!,
                            petName: s.petName(_justUnlocked!),
                            title: s.seasonDoneTop3Title,
                            body: s.seasonDoneTop3Body(s.petName(_justUnlocked!)),
                            onVisitPet: () {
                              final pet = _justUnlocked!;
                              setState(() => _justUnlocked = null);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PetCareScreen(
                                    controller: widget.controller,
                                    initialPet: pet,
                                  ),
                                ),
                              );
                            },
                          ),
                        if (isFinished)
                          _SeasonCompleteCard(
                            inTop3: rank <= 3 && nextPet != null,
                            title: (rank <= 3 && nextPet != null)
                                ? s.seasonDoneTop3Title
                                : s.seasonDoneKeepPlayingTitle,
                            body: (rank <= 3 && nextPet != null)
                                ? s.seasonDoneTop3Body(s.petName(nextPet))
                                : s.seasonDoneKeepPlayingBody,
                            buttonLabel: (rank <= 3 && nextPet != null)
                                ? s.claimAndContinueLabel
                                : s.startNextSeasonLabel,
                            previewPet: rank <= 3 ? nextPet : null,
                            onAction: _claimReward,
                          ),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppConfig.skyBlue,
                              width: 2.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    s.festivalDayLabel(
                                      day,
                                      FestivalSeasonState.durationDays,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: AppConfig.warmBrown,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppConfig.sunnyYellow
                                          .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      '#$rank',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppConfig.warmBrown,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  minHeight: 12,
                                  value: day / FestivalSeasonState.durationDays,
                                  backgroundColor: Colors.grey.shade200,
                                  color: AppConfig.meadowGreen,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.leaderboardSubtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppConfig.carrotOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppConfig.sunnyYellow,
                              width: 2.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                s.unlockableFriendsTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppConfig.warmBrown,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: PetTypeInfo.unlockablePets.map((pet) {
                                  final unlocked =
                                      widget.controller.isPetUnlocked(pet);
                                  return GestureDetector(
                                    key: ValueKey('unlockable_pet_${pet.name}'),
                                    onTap: unlocked
                                        ? () {
                                            widget.controller.playTap();
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => PetCareScreen(
                                                  controller: widget.controller,
                                                  initialPet: pet,
                                                ),
                                              ),
                                            );
                                          }
                                        : null,
                                    child: Column(
                                      children: [
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Opacity(
                                              opacity: unlocked ? 1.0 : 0.42,
                                              child: PetAvatar(
                                                type: pet,
                                                size: 74,
                                              ),
                                            ),
                                            Positioned(
                                              right: -2,
                                              bottom: -2,
                                              child: CircleAvatar(
                                                radius: 12,
                                                backgroundColor: unlocked
                                                    ? AppConfig.meadowGreen
                                                    : AppConfig.warmBrown,
                                                child: Icon(
                                                  unlocked
                                                      ? Icons.check_rounded
                                                      : Icons.lock_rounded,
                                                  size: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          s.petName(pet),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: AppConfig.warmBrown,
                                          ),
                                        ),
                                        Text(
                                          s.petSpecies(pet),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < entries.length; i++)
                          _LeaderboardRow(
                            rank: i + 1,
                            entry: entries[i],
                            isGerman: s.isGerman,
                            pointsShort: s.pointsShort,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SeasonCompleteCard extends StatelessWidget {
  final bool inTop3;
  final String title;
  final String body;
  final String buttonLabel;
  final PetType? previewPet;
  final VoidCallback onAction;

  const _SeasonCompleteCard({
    required this.inTop3,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.previewPet,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: inTop3 ? AppConfig.meadowGreen : AppConfig.skyBlue,
          width: 3.5,
        ),
      ),
      child: Column(
        children: [
          if (previewPet != null) PetAvatar(type: previewPet!, size: 96),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppConfig.warmBrown,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppConfig.warmBrown,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const ValueKey('claim_season_reward_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    inTop3 ? AppConfig.meadowGreen : AppConfig.skyBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: Icon(
                inTop3 ? Icons.card_giftcard_rounded : Icons.refresh_rounded,
              ),
              label: Text(
                buttonLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              onPressed: onAction,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockedCelebrationCard extends StatelessWidget {
  final PetType petType;
  final String petName;
  final String title;
  final String body;
  final VoidCallback onVisitPet;

  const _UnlockedCelebrationCard({
    required this.petType,
    required this.petName,
    required this.title,
    required this.body,
    required this.onVisitPet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConfig.sunnyYellow.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppConfig.carrotOrange, width: 3),
      ),
      child: Row(
        children: [
          PetAvatar(type: petType, size: 78, activity: PetActivity.eating),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppConfig.warmBrown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppConfig.warmBrown,
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConfig.carrotOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onVisitPet,
                  child: Text(
                    petName,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  final bool isGerman;
  final String pointsShort;

  const _LeaderboardRow({
    required this.rank,
    required this.entry,
    required this.isGerman,
    required this.pointsShort,
  });

  Color _medalColor() {
    switch (rank) {
      case 1:
        return AppConfig.sunnyYellow;
      case 2:
        return const Color(0xFFD0D7E2);
      case 3:
        return const Color(0xFFE5A163);
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inTop3 = rank <= 3;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: entry.isPlayer
            ? const Color(0xFFFFF3DC)
            : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: entry.isPlayer
              ? AppConfig.carrotOrange
              : (inTop3 ? AppConfig.sunnyYellow : Colors.transparent),
          width: entry.isPlayer ? 3 : 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _medalColor(),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: AppConfig.warmBrown,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 19,
            backgroundColor: entry.badgeColor,
            child: Icon(entry.icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.displayName(isGerman),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppConfig.warmBrown,
              ),
            ),
          ),
          if (inTop3)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(
                Icons.emoji_events_rounded,
                color: AppConfig.carrotOrange,
                size: 20,
              ),
            ),
          Text(
            '${entry.score} $pointsShort',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppConfig.warmBrown,
            ),
          ),
        ],
      ),
    );
  }
}
