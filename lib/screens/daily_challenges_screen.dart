import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/daily_challenge.dart';
import '../state/game_controller.dart';
import '../widgets/art/hill_background.dart';
import '../widgets/art/item_art.dart';
import '../widgets/big_icon_button.dart';

class DailyChallengesScreen extends StatefulWidget {
  final GameController controller;

  const DailyChallengesScreen({super.key, required this.controller});

  @override
  State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
}

class _DailyChallengesScreenState extends State<DailyChallengesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.refreshDailyTasksIfNewDay();
        widget.controller.speakPrompt(widget.controller.strings.dailyVoice);
      }
    });
  }

  IconData _taskIcon(DailyTaskKind kind) {
    switch (kind) {
      case DailyTaskKind.feedAnyPet:
        return Icons.restaurant_rounded;
      case DailyTaskKind.batheAnyPet:
        return Icons.bathtub_rounded;
      case DailyTaskKind.sleepAnyPet:
        return Icons.bedtime_rounded;
      case DailyTaskKind.catchCarrots:
        return Icons.catching_pokemon_rounded;
      case DailyTaskKind.decorateRoom:
        return Icons.chair_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final strings = widget.controller.strings;
        final state = widget.controller.state;
        final allDone = state.dailyTasks.every((t) => t.isCompleted);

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
                          key: const ValueKey('daily_back_button'),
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
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppConfig.sunnyYellow,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Text(
                              strings.dailyTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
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
                              widget.controller.speakPrompt(strings.dailyVoice),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        allDone ? strings.allDoneMessage : strings.dailySubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppConfig.warmBrown,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (final task in state.dailyTasks)
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: task.isCompleted
                                    ? AppConfig.meadowGreen
                                    : AppConfig.skyBlue,
                                width: 3,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: task.isCompleted
                                      ? AppConfig.meadowGreen
                                      : AppConfig.skyBlue,
                                  child: task.kind == DailyTaskKind.catchCarrots
                                      ? const CarrotGraphic(size: 28)
                                      : Icon(
                                          _taskIcon(task.kind),
                                          color: Colors.white,
                                          size: 26,
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.challengeLabel(task.kind),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: AppConfig.warmBrown,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: LinearProgressIndicator(
                                                minHeight: 10,
                                                value: task.progress /
                                                    task.target,
                                                backgroundColor:
                                                    Colors.grey.shade200,
                                                color: task.isCompleted
                                                    ? AppConfig.meadowGreen
                                                    : AppConfig.carrotOrange,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${task.progress}/${task.target}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: AppConfig.warmBrown,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    StickerGraphic(
                                      type: task.reward,
                                      size: 48,
                                      earned: task.isCompleted,
                                    ),
                                    if (task.isCompleted)
                                      const Positioned(
                                        right: -4,
                                        bottom: -4,
                                        child: CircleAvatar(
                                          radius: 11,
                                          backgroundColor:
                                              AppConfig.meadowGreen,
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: 15,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppConfig.sunnyYellow,
                              width: 3,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: AppConfig.carrotOrange,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    strings.stickerBookTitle,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: AppConfig.warmBrown,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 18,
                                runSpacing: 14,
                                alignment: WrapAlignment.center,
                                children: StickerType.values.map((sticker) {
                                  final count =
                                      state.stickerCounts[sticker] ?? 0;
                                  final earned = count > 0;
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          StickerGraphic(
                                            type: sticker,
                                            size: 66,
                                            earned: earned,
                                          ),
                                          if (count > 1)
                                            Positioned(
                                              right: -4,
                                              top: -4,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppConfig.carrotOrange,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  '×$count',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        strings.stickerName(sticker),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: earned
                                              ? AppConfig.warmBrown
                                              : Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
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
