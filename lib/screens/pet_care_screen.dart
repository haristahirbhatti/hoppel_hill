import 'dart:async';

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/pet.dart';
import '../state/game_controller.dart';
import '../widgets/art/hill_background.dart';
import '../widgets/art/item_art.dart';
import '../widgets/art/pet_avatar.dart';
import '../widgets/big_icon_button.dart';

class PetCareScreen extends StatefulWidget {
  final GameController controller;
  final PetType initialPet;

  const PetCareScreen({
    super.key,
    required this.controller,
    required this.initialPet,
  });

  @override
  State<PetCareScreen> createState() => _PetCareScreenState();
}

class _PetCareScreenState extends State<PetCareScreen> {
  late PetType _selectedPet;
  PetActivity _activity = PetActivity.idle;
  Timer? _activityTimer;
  bool _didPerformCare = false;

  @override
  void initState() {
    super.initState();
    _selectedPet = widget.initialPet;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.speakPrompt(
          widget.controller.strings.petGreetingVoice(_selectedPet),
        );
      }
    });
  }

  @override
  void dispose() {
    _activityTimer?.cancel();
    super.dispose();
  }

  void _triggerTempActivity(PetActivity activity) {
    _activityTimer?.cancel();
    setState(() => _activity = activity);
    _activityTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _activity = PetActivity.idle);
      }
    });
  }

  void _selectPet(PetType next) {
    if (_selectedPet == next) return;
    _activityTimer?.cancel();
    widget.controller.playTap();
    setState(() {
      _selectedPet = next;
      _activity = PetActivity.idle;
    });
    widget.controller.speakPrompt(
      widget.controller.strings.petGreetingVoice(next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final strings = widget.controller.strings;
        final petState = widget.controller.pet(_selectedPet);
        final unlockedSticker = widget.controller.lastUnlockedSticker;

        return Scaffold(
          body: HillBackground(
            isNight: petState.isSleeping,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                    child: Row(
                      children: [
                        BigIconButton(
                          key: const ValueKey('care_back_button'),
                          color: Colors.white,
                          foregroundColor: AppConfig.warmBrown,
                          size: 56,
                          icon: const Icon(Icons.arrow_back_rounded),
                          onTap: () {
                            widget.controller.clearLastUnlockedSticker();
                            widget.controller.playTap();
                            if (_didPerformCare) {
                              widget.controller.onActivityFinished();
                            }
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: PetType.values.map((type) {
                              final selected = type == _selectedPet;
                              return Flexible(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  child: GestureDetector(
                                    key: ValueKey('switch_pet_${type.name}'),
                                    onTap: () => _selectPet(type),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppConfig.sunnyYellow
                                            : Colors.white
                                                .withValues(alpha: 0.88),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: selected
                                              ? Colors.white
                                              : AppConfig.sunnyYellow,
                                          width: 2.5,
                                        ),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          strings.petName(type),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                            color: AppConfig.warmBrown,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        BigIconButton(
                          color: AppConfig.carrotOrange,
                          size: 56,
                          icon: const Icon(Icons.record_voice_over_rounded),
                          onTap: () => widget.controller.speakPrompt(
                            strings.petGreetingVoice(_selectedPet),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _CareMetersRow(
                    petState: petState,
                    hungerLabel: strings.hungerLabel,
                    cleanLabel: strings.cleanLabel,
                    restLabel: strings.restLabel,
                  ),
                  if (unlockedSticker != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: GestureDetector(
                        onTap: widget.controller.clearLastUnlockedSticker,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppConfig.sunnyYellow,
                              width: 3,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StickerGraphic(type: unlockedSticker, size: 36),
                              const SizedBox(width: 8),
                              Text(
                                '+1 ${strings.stickerName(unlockedSticker)}!',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppConfig.warmBrown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PetAvatar(
                            key: ValueKey('care_avatar_${_selectedPet.name}'),
                            type: _selectedPet,
                            size: 210,
                            activity: _activity,
                            isSleeping: petState.isSleeping,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${strings.petName(_selectedPet)} • ${strings.petSpecies(_selectedPet)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppConfig.warmBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        BigIconButton(
                          key: const ValueKey('care_feed_button'),
                          color: AppConfig.carrotOrange,
                          size: 80,
                          icon: const Icon(Icons.restaurant_rounded),
                          label: strings.feedLabel,
                          onTap: () {
                            _didPerformCare = true;
                            _triggerTempActivity(PetActivity.eating);
                            widget.controller.feedPet(_selectedPet);
                          },
                        ),
                        BigIconButton(
                          key: const ValueKey('care_bathe_button'),
                          color: AppConfig.skyBlue,
                          size: 80,
                          icon: const Icon(Icons.bathtub_rounded),
                          label: strings.batheLabel,
                          onTap: () {
                            _didPerformCare = true;
                            _triggerTempActivity(PetActivity.bathing);
                            widget.controller.bathePet(_selectedPet);
                          },
                        ),
                        BigIconButton(
                          key: const ValueKey('care_sleep_button'),
                          color: petState.isSleeping
                              ? AppConfig.sunnyYellow
                              : AppConfig.nightSky,
                          foregroundColor: petState.isSleeping
                              ? AppConfig.warmBrown
                              : AppConfig.sunnyYellow,
                          size: 80,
                          icon: Icon(
                            petState.isSleeping
                                ? Icons.wb_sunny_rounded
                                : Icons.bedtime_rounded,
                          ),
                          label: strings.sleepLabel,
                          onTap: () {
                            _didPerformCare = true;
                            _activityTimer?.cancel();
                            setState(() => _activity = PetActivity.idle);
                            widget.controller.toggleSleepPet(_selectedPet);
                          },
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

class _CareMetersRow extends StatelessWidget {
  final PetState petState;
  final String hungerLabel;
  final String cleanLabel;
  final String restLabel;

  const _CareMetersRow({
    required this.petState,
    required this.hungerLabel,
    required this.cleanLabel,
    required this.restLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatDots(
            icon: Icons.restaurant_rounded,
            color: AppConfig.carrotOrange,
            value: petState.hunger,
            label: hungerLabel,
          ),
          _StatDots(
            icon: Icons.water_drop_rounded,
            color: AppConfig.skyBlue,
            value: petState.clean,
            label: cleanLabel,
          ),
          _StatDots(
            icon: Icons.bedtime_rounded,
            color: AppConfig.meadowGreen,
            value: petState.rest,
            label: restLabel,
          ),
        ],
      ),
    );
  }
}

class _StatDots extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int value;
  final String label;

  const _StatDots({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppConfig.warmBrown,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(AppConfig.maxPetStat, (index) {
            final filled = index < value;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: filled ? color : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ],
    );
  }
}
