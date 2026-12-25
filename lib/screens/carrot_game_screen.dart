import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../config/app_config.dart';
import '../models/pet.dart';
import '../state/game_controller.dart';
import '../widgets/art/hill_background.dart';
import '../widgets/art/item_art.dart';
import '../widgets/art/pet_avatar.dart';
import '../widgets/big_icon_button.dart';

class _FallingCarrot {
  final int id;
  double x; // 0.1..0.9
  double y; // 0.0..1.05
  final double speed;

  _FallingCarrot({
    required this.id,
    required this.x,
    required this.y,
    required this.speed,
  });
}

class CarrotGameScreen extends StatefulWidget {
  final GameController controller;

  const CarrotGameScreen({super.key, required this.controller});

  @override
  State<CarrotGameScreen> createState() => _CarrotGameScreenState();
}

class _CarrotGameScreenState extends State<CarrotGameScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  double _spawnCooldown = 0.4;
  int _nextCarrotId = 1;

  double _hoppelX = 0.5;
  int _moveDir = 0; // -1 left, 0 still, 1 right
  int _caughtInRound = 0;
  int _savedThisRound = 0;
  bool _roundComplete = false;

  final List<_FallingCarrot> _carrots = [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.speakPrompt(
          widget.controller.strings.carrotGameVoice,
        );
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_roundComplete) return;
    final dt = _lastTick == Duration.zero
        ? 0.016
        : ((elapsed - _lastTick).inMicroseconds / 1000000.0)
            .clamp(0.0, 0.05);
    _lastTick = elapsed;

    var changed = false;

    if (_moveDir != 0) {
      _hoppelX = (_hoppelX + _moveDir * dt * 0.72).clamp(0.12, 0.88);
      changed = true;
    }

    _spawnCooldown -= dt;
    if (_spawnCooldown <= 0 && _carrots.length < 3) {
      _carrots.add(
        _FallingCarrot(
          id: _nextCarrotId++,
          x: 0.14 + _rng.nextDouble() * 0.72,
          y: -0.05,
          speed: 0.21 + _rng.nextDouble() * 0.08,
        ),
      );
      _spawnCooldown = 1.15;
      changed = true;
    }

    final remaining = <_FallingCarrot>[];
    var newlyCaught = 0;
    for (final c in _carrots) {
      c.y += c.speed * dt;
      final caught = c.y >= 0.72 &&
          c.y <= 0.88 &&
          (c.x - _hoppelX).abs() <= 0.14;
      if (caught) {
        newlyCaught++;
        changed = true;
      } else if (c.y <= 1.05) {
        remaining.add(c);
        changed = true;
      }
    }

    if (newlyCaught > 0) {
      _carrots
        ..clear()
        ..addAll(remaining);
      _caughtInRound += newlyCaught;
      widget.controller.playCarrotSound();
      _flushSavedCarrots();

      if (_caughtInRound >= AppConfig.carrotRoundGoal) {
        _roundComplete = true;
        _carrots.clear();
        widget.controller.speakPrompt(
          widget.controller.strings.carrotGameCompleteVoice,
        );
        widget.controller.onActivityFinished();
      }
    } else {
      _carrots
        ..clear()
        ..addAll(remaining);
    }

    if (changed && mounted) {
      setState(() {});
    }
  }

  void _flushSavedCarrots() {
    final unsaved = _caughtInRound - _savedThisRound;
    if (unsaved > 0) {
      _savedThisRound = _caughtInRound;
      widget.controller.recordCarrotsCaught(unsaved);
    }
  }

  void _resetRound() {
    widget.controller.playTap();
    setState(() {
      _caughtInRound = 0;
      _savedThisRound = 0;
      _roundComplete = false;
      _carrots.clear();
      _spawnCooldown = 0.35;
      _lastTick = Duration.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.controller.strings;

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
                      key: const ValueKey('carrot_back_button'),
                      color: Colors.white,
                      foregroundColor: AppConfig.warmBrown,
                      size: 54,
                      icon: const Icon(Icons.arrow_back_rounded),
                      onTap: () {
                        _flushSavedCarrots();
                        widget.controller.playTap();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppConfig.carrotOrange,
                            width: 2.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CarrotGraphic(size: 28),
                            const SizedBox(width: 8),
                            Text(
                              '$_caughtInRound / ${AppConfig.carrotRoundGoal}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppConfig.warmBrown,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    BigIconButton(
                      color: AppConfig.carrotOrange,
                      size: 54,
                      icon: const Icon(Icons.record_voice_over_rounded),
                      onTap: () =>
                          widget.controller.speakPrompt(strings.carrotGameVoice),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: (details) {
                        if (_roundComplete) return;
                        setState(() {
                          _hoppelX = (_hoppelX + details.delta.dx / w)
                              .clamp(0.12, 0.88);
                        });
                      },
                      onTapDown: (details) {
                        if (_roundComplete) return;
                        setState(() {
                          _hoppelX =
                              (details.localPosition.dx / w).clamp(0.12, 0.88);
                        });
                      },
                      child: Stack(
                        children: [
                          for (final carrot in _carrots)
                            Positioned(
                              left: carrot.x * w - 26,
                              top: carrot.y * h - 26,
                              child: const CarrotGraphic(size: 52),
                            ),
                          Positioned(
                            left: _hoppelX * w - 58,
                            top: h * 0.72,
                            child: PetAvatar(
                              key: const ValueKey('carrot_hoppel'),
                              type: PetType.hoppel,
                              size: 116,
                              activity: _roundComplete
                                  ? PetActivity.eating
                                  : PetActivity.idle,
                            ),
                          ),
                          if (_roundComplete)
                            Center(
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.96),
                                  borderRadius: BorderRadius.circular(32),
                                  border: Border.all(
                                    color: AppConfig.sunnyYellow,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CarrotGraphic(size: 42),
                                        SizedBox(width: 8),
                                        Icon(
                                          Icons.star_rounded,
                                          size: 46,
                                          color: AppConfig.sunnyYellow,
                                        ),
                                        SizedBox(width: 8),
                                        CarrotGraphic(size: 42),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      strings.carrotGameCompleteTitle,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: AppConfig.warmBrown,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        BigIconButton(
                                          key: const ValueKey(
                                              'carrot_play_again'),
                                          color: AppConfig.meadowGreen,
                                          size: 68,
                                          icon: const Icon(Icons.replay_rounded),
                                          label: strings.playAgain,
                                          onTap: _resetRound,
                                        ),
                                        const SizedBox(width: 24),
                                        BigIconButton(
                                          color: AppConfig.skyBlue,
                                          size: 68,
                                          icon: const Icon(Icons.home_rounded),
                                          onTap: () {
                                            widget.controller.playTap();
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 4, 28, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      key: const ValueKey('carrot_move_left'),
                      onTapDown: (_) => setState(() => _moveDir = -1),
                      onTapUp: (_) => setState(() => _moveDir = 0),
                      onTapCancel: () => setState(() => _moveDir = 0),
                      onTap: () => setState(
                        () => _hoppelX = (_hoppelX - 0.10).clamp(0.12, 0.88),
                      ),
                      child: _ArrowPad(icon: Icons.arrow_back_rounded),
                    ),
                    GestureDetector(
                      key: const ValueKey('carrot_move_right'),
                      onTapDown: (_) => setState(() => _moveDir = 1),
                      onTapUp: (_) => setState(() => _moveDir = 0),
                      onTapCancel: () => setState(() => _moveDir = 0),
                      onTap: () => setState(
                        () => _hoppelX = (_hoppelX + 0.10).clamp(0.12, 0.88),
                      ),
                      child: _ArrowPad(icon: Icons.arrow_forward_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArrowPad extends StatelessWidget {
  final IconData icon;

  const _ArrowPad({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 66,
      decoration: BoxDecoration(
        color: AppConfig.sunnyYellow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 38, color: AppConfig.warmBrown),
    );
  }
}
