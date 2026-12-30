import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_strings.dart';
import '../models/pet.dart';
import '../state/game_controller.dart';
import '../widgets/art/hill_background.dart';
import '../widgets/art/item_art.dart';
import '../widgets/art/pet_avatar.dart';
import '../widgets/big_icon_button.dart';
import '../widgets/parental_gate_dialog.dart';
import '../widgets/privacy_policy_sheet.dart';
import 'carrot_game_screen.dart';
import 'daily_challenges_screen.dart';
import 'leaderboard_screen.dart';
import 'parent_settings_screen.dart';
import 'pet_care_screen.dart';
import 'room_screen.dart';

class HomeScreen extends StatefulWidget {
  final GameController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _spokeWelcome = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.refreshDailyTasksIfNewDay();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spokeWelcome) {
      _spokeWelcome = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.controller.speakPrompt(widget.controller.strings.homeVoiceWelcome);
        }
      });
    }
  }

  void _openPet(PetType type) {
    widget.controller.playTap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PetCareScreen(
          controller: widget.controller,
          initialPet: type,
        ),
      ),
    );
  }

  Future<void> _openParentSettings() async {
    widget.controller.playTap();
    final passed = await showParentalGate(context, widget.controller.strings);
    if (!passed || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ParentSettingsScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    widget.controller.playTap();
    final passed = await showParentalGate(context, widget.controller.strings);
    if (!passed || !mounted) return;
    await showPrivacyPolicySheet(context, widget.controller.strings);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final strings = widget.controller.strings;
        final state = widget.controller.state;
        final completedTasks =
            state.dailyTasks.where((task) => task.isCompleted).length;

        return Scaffold(
          body: HillBackground(
            child: SafeArea(
              child: Column(
                children: [
                  _TopHeader(
                    strings: strings,
                    onSpeakWelcome: () =>
                        widget.controller.speakPrompt(strings.homeVoiceWelcome),
                    onOpenPrivacy: _openPrivacyPolicy,
                    onOpenSettings: _openParentSettings,
                  ),
                  const SizedBox(height: 8),
                  _BrandBanner(strings: strings),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final unlocked = widget.controller.unlockedPets;
                        final manyPets = unlocked.length > 3;
                        final compact = constraints.maxWidth < 370 ||
                            constraints.maxHeight < 420;
                        final petSize = manyPets
                            ? (compact ? 84.0 : 98.0)
                            : (compact ? 104.0 : 124.0);
                        return Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.end,
                              spacing: compact ? 8 : 14,
                              runSpacing: 10,
                              children: unlocked.map((type) {
                                final isHoppel = type == PetType.hoppel && !manyPets;
                                return _HillPetSpot(
                                  key: ValueKey('home_pet_${type.name}'),
                                  type: type,
                                  name: strings.petName(type),
                                  petState: widget.controller.pet(type),
                                  size: isHoppel ? petSize + 10 : petSize,
                                  onTap: () => _openPet(type),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _BottomActivityDock(
                    strings: strings,
                    completedTasks: completedTasks,
                    totalTasks: state.dailyTasks.length,
                    festivalReady: widget.controller.isFestivalComplete(),
                    onCarrots: () {
                      widget.controller.playTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CarrotGameScreen(controller: widget.controller),
                        ),
                      );
                    },
                    onRoom: () {
                      widget.controller.playTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              RoomScreen(controller: widget.controller),
                        ),
                      );
                    },
                    onChallenges: () {
                      widget.controller.playTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DailyChallengesScreen(
                            controller: widget.controller,
                          ),
                        ),
                      );
                    },
                    onLeaderboard: () {
                      widget.controller.playTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LeaderboardScreen(
                            controller: widget.controller,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopHeader extends StatelessWidget {
  final AppStrings strings;
  final VoidCallback onSpeakWelcome;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenSettings;

  const _TopHeader({
    required this.strings,
    required this.onSpeakWelcome,
    required this.onOpenPrivacy,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Row(
        children: [
          _RoundPillButton(
            key: const ValueKey('voice_replay_button'),
            icon: Icons.record_voice_over_rounded,
            color: AppConfig.carrotOrange,
            onTap: onSpeakWelcome,
          ),
          const Spacer(),
          GestureDetector(
            key: const ValueKey('home_privacy_button'),
            onTap: onOpenPrivacy,
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppConfig.skyBlue, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.privacy_tip_rounded,
                    size: 18,
                    color: AppConfig.skyBlue,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    strings.privacyButtonLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: AppConfig.warmBrown,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              _RoundPillButton(
                key: const ValueKey('home_parent_settings_button'),
                icon: Icons.settings_rounded,
                color: AppConfig.skyBlue,
                onTap: onOpenSettings,
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppConfig.sunnyYellow,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    size: 11,
                    color: AppConfig.warmBrown,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundPillButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoundPillButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _BrandBanner extends StatelessWidget {
  final AppStrings strings;

  const _BrandBanner({required this.strings});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppConfig.sunnyYellow, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            strings.appName,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppConfig.warmBrown,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            strings.tagline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppConfig.carrotOrange,
            ),
          ),
        ],
      ),
    );
  }
}

class _HillPetSpot extends StatefulWidget {
  final PetType type;
  final String name;
  final PetState petState;
  final double size;
  final VoidCallback onTap;

  const _HillPetSpot({
    super.key,
    required this.type,
    required this.name,
    required this.petState,
    required this.size,
    required this.onTap,
  });

  @override
  State<_HillPetSpot> createState() => _HillPetSpotState();
}

class _HillPetSpotState extends State<_HillPetSpot> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PetAvatar(
              type: widget.type,
              size: widget.size,
              isSleeping: widget.petState.isSleeping,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppConfig.sunnyYellow, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppConfig.warmBrown,
                    ),
                  ),
                  if (widget.petState.isSleeping) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.bedtime_rounded,
                      size: 16,
                      color: AppConfig.nightSky,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomActivityDock extends StatelessWidget {
  final AppStrings strings;
  final int completedTasks;
  final int totalTasks;
  final bool festivalReady;
  final VoidCallback onCarrots;
  final VoidCallback onRoom;
  final VoidCallback onChallenges;
  final VoidCallback onLeaderboard;

  const _BottomActivityDock({
    required this.strings,
    required this.completedTasks,
    required this.totalTasks,
    required this.festivalReady,
    required this.onCarrots,
    required this.onRoom,
    required this.onChallenges,
    required this.onLeaderboard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Flexible(
            child: BigIconButton(
              key: const ValueKey('nav_carrots_button'),
              color: AppConfig.carrotOrange,
              size: 58,
              icon: const CarrotGraphic(size: 34),
              label: strings.carrotsNav,
              onTap: onCarrots,
            ),
          ),
          Flexible(
            child: BigIconButton(
              key: const ValueKey('nav_room_button'),
              color: AppConfig.skyBlue,
              size: 58,
              icon: const Icon(Icons.chair_rounded),
              label: strings.roomNav,
              onTap: onRoom,
            ),
          ),
          Flexible(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                BigIconButton(
                  key: const ValueKey('nav_challenges_button'),
                  color: AppConfig.sunnyYellow,
                  foregroundColor: AppConfig.warmBrown,
                  size: 58,
                  icon: const Icon(Icons.star_rounded),
                  label: strings.challengesNav,
                  onTap: onChallenges,
                ),
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppConfig.meadowGreen,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      '$completedTasks/$totalTasks',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                BigIconButton(
                  key: const ValueKey('nav_leaderboard_button'),
                  color: AppConfig.meadowGreen,
                  size: 58,
                  icon: const Icon(Icons.emoji_events_rounded),
                  label: strings.leaderboardNav,
                  onTap: onLeaderboard,
                ),
                if (festivalReady)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppConfig.carrotOrange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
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
