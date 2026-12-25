import 'dart:ui';

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/pet.dart';
import '../models/room_item.dart';
import '../state/game_controller.dart';
import '../widgets/art/item_art.dart';
import '../widgets/art/pet_avatar.dart';
import '../widgets/big_icon_button.dart';
import '../widgets/parental_gate_dialog.dart';
import 'parent_settings_screen.dart';

class RoomScreen extends StatefulWidget {
  final GameController controller;

  const RoomScreen({super.key, required this.controller});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final GlobalKey _roomAreaKey = GlobalKey();
  final ScrollController _trayController = ScrollController();
  String? _selectedItemId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.speakPrompt(widget.controller.strings.roomVoice);
      }
    });
  }

  @override
  void dispose() {
    _trayController.dispose();
    super.dispose();
  }

  void _scrollTray(double delta) {
    if (!_trayController.hasClients) return;
    final target = (_trayController.offset + delta).clamp(
      0.0,
      _trayController.position.maxScrollExtent,
    );
    _trayController.animateTo(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  void _dropNewItem(RoomItemType type, Offset globalOffset) {
    final box =
        _roomAreaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) {
      widget.controller.addRoomItem(type);
      return;
    }
    final local = box.globalToLocal(globalOffset);
    final nx = (local.dx / box.size.width).clamp(0.10, 0.90);
    final ny = (local.dy / box.size.height).clamp(0.24, 0.86);
    widget.controller.addRoomItem(type, x: nx, y: ny);
  }

  Future<void> _handleRoomTap(RoomTheme theme) async {
    if (widget.controller.isRoomUnlocked(theme)) {
      await widget.controller.selectRoom(theme);
      return;
    }
    widget.controller.playTap();
    final passed = await showParentalGate(context, widget.controller.strings);
    if (!passed || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ParentSettingsScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final strings = widget.controller.strings;
        final items = widget.controller.activeRoomItems;
        final activeRoom = widget.controller.state.activeRoom;

        return Scaffold(
          backgroundColor: AppConfig.creamWhite,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                  child: Row(
                    children: [
                      BigIconButton(
                        key: const ValueKey('room_back_button'),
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
                            strings.roomTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppConfig.warmBrown,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BigIconButton(
                        key: const ValueKey('room_clear_button'),
                        color: AppConfig.softPink,
                        size: 54,
                        icon: const Icon(Icons.cleaning_services_rounded),
                        onTap: () {
                          setState(() => _selectedItemId = null);
                          widget.controller.clearRoom();
                        },
                      ),
                      const SizedBox(width: 8),
                      BigIconButton(
                        color: AppConfig.carrotOrange,
                        size: 54,
                        icon: const Icon(Icons.record_voice_over_rounded),
                        onTap: () =>
                            widget.controller.speakPrompt(strings.roomVoice),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    scrollDirection: Axis.horizontal,
                    children: RoomTheme.values.map((theme) {
                      final selected = theme == activeRoom;
                      final unlocked = widget.controller.isRoomUnlocked(theme);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          key: ValueKey('room_tab_${theme.name}'),
                          onTap: () => _handleRoomTap(theme),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppConfig.skyBlue
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : AppConfig.skyBlue,
                                width: 2.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!unlocked) ...[
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 16,
                                    color: AppConfig.carrotOrange,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  strings.roomThemeName(theme),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: selected
                                        ? Colors.white
                                        : AppConfig.warmBrown,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DragTarget<RoomItemType>(
                      onAcceptWithDetails: (details) =>
                          _dropNewItem(details.data, details.offset),
                      builder: (context, candidateData, _) {
                        return Container(
                          key: _roomAreaKey,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: candidateData.isNotEmpty
                                  ? AppConfig.meadowGreen
                                  : AppConfig.sunnyYellow,
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.10),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final w = constraints.maxWidth;
                              final h = constraints.maxHeight;
                              return Stack(
                                children: [
                                  Positioned.fill(
                                    child: _CozyRoomBackdrop(theme: activeRoom),
                                  ),
                                  Positioned(
                                    left: w * 0.44,
                                    top: h * 0.44,
                                    child: const IgnorePointer(
                                      child: PetAvatar(
                                        type: PetType.hoppel,
                                        size: 96,
                                      ),
                                    ),
                                  ),
                                  for (final item in items)
                                    _DraggablePlacedItem(
                                      key: ValueKey('placed_${item.id}'),
                                      item: item,
                                      roomWidth: w,
                                      roomHeight: h,
                                      selected: _selectedItemId == item.id,
                                      onSelect: () => setState(() {
                                        _selectedItemId =
                                            _selectedItemId == item.id
                                                ? null
                                                : item.id;
                                      }),
                                      onMoved: (nx, ny) => widget.controller
                                          .moveRoomItem(item.id, nx, ny),
                                      onDelete: () {
                                        setState(() => _selectedItemId = null);
                                        widget.controller
                                            .removeRoomItem(item.id);
                                      },
                                    ),
                                ],
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 108,
                  child: Row(
                    children: [
                      const SizedBox(width: 6),
                      _TrayArrowButton(
                        key: const ValueKey('tray_scroll_left'),
                        icon: Icons.chevron_left_rounded,
                        onTap: () => _scrollTray(-180),
                      ),
                      Expanded(
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context).copyWith(
                            dragDevices: {
                              PointerDeviceKind.touch,
                              PointerDeviceKind.mouse,
                              PointerDeviceKind.trackpad,
                            },
                          ),
                          child: ListView.separated(
                            controller: _trayController,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: RoomItemType.values.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final type = RoomItemType.values[index];
                              final label = strings.roomItemLabel(type);
                              final tile = Container(
                                key: ValueKey('tray_item_${type.name}'),
                                width: 86,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: AppConfig.skyBlue,
                                    width: 2.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    RoomItemGraphic(type: type, size: 52),
                                    const SizedBox(height: 2),
                                    Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppConfig.warmBrown,
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              return LongPressDraggable<RoomItemType>(
                                data: type,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: RoomItemGraphic(type: type, size: 78),
                                ),
                                childWhenDragging:
                                    Opacity(opacity: 0.4, child: tile),
                                child: GestureDetector(
                                  onTap: () => widget.controller.addRoomItem(
                                    type,
                                    x: 0.25 + (items.length % 4) * 0.16,
                                    y: 0.58 + (items.length % 2) * 0.16,
                                  ),
                                  child: tile,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      _TrayArrowButton(
                        key: const ValueKey('tray_scroll_right'),
                        icon: Icons.chevron_right_rounded,
                        onTap: () => _scrollTray(180),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CozyRoomBackdrop extends StatelessWidget {
  final RoomTheme theme;

  const _CozyRoomBackdrop({required this.theme});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CozyRoomPainter(theme: theme));
  }
}

class _CozyRoomPainter extends CustomPainter {
  final RoomTheme theme;

  const _CozyRoomPainter({required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final Color wallColor;
    final Color floorColor;
    final Color windowSky;
    final Color windowHill;
    final Color windowOrb;

    switch (theme) {
      case RoomTheme.cozyBedroom:
        wallColor = const Color(0xFFFFF4D6);
        floorColor = const Color(0xFFE7B98A);
        windowSky = AppConfig.skyBlue;
        windowHill = AppConfig.meadowGreen;
        windowOrb = AppConfig.sunnyYellow;
        break;
      case RoomTheme.gardenPlayroom:
        wallColor = const Color(0xFFE5F9E7);
        floorColor = const Color(0xFFD6E6B8);
        windowSky = AppConfig.softSky;
        windowHill = AppConfig.deepMeadow;
        windowOrb = AppConfig.sunnyYellow;
        break;
      case RoomTheme.starryAttic:
        wallColor = const Color(0xFFE9E6FF);
        floorColor = const Color(0xFFC59B76);
        windowSky = AppConfig.nightSky;
        windowHill = const Color(0xFF38824B);
        windowOrb = AppConfig.sunnyYellow;
        break;
    }

    // Wall
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.56),
      Paint()..color = wallColor,
    );
    // Floor
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.56, size.width, size.height * 0.44),
      Paint()..color = floorColor,
    );
    // Baseboard
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.54, size.width, 10),
      Paint()..color = Colors.white,
    );

    // Window
    final winRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.50, size.height * 0.24),
        width: size.width * 0.34,
        height: size.height * 0.26,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(winRect, Paint()..color = windowSky);
    canvas.save();
    canvas.clipRRect(winRect);
    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.39),
      size.width * 0.22,
      Paint()..color = windowHill,
    );
    canvas.drawCircle(
      Offset(size.width * 0.59, size.height * 0.16),
      14,
      Paint()..color = windowOrb,
    );
    if (theme == RoomTheme.starryAttic) {
      canvas.drawCircle(
        Offset(size.width * 0.62, size.height * 0.14),
        12,
        Paint()..color = windowSky,
      );
      final star = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(size.width * 0.40, size.height * 0.16), 2.5, star);
      canvas.drawCircle(Offset(size.width * 0.46, size.height * 0.21), 2.0, star);
    }
    canvas.restore();
    canvas.drawRRect(
      winRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
  }

  @override
  bool shouldRepaint(covariant _CozyRoomPainter oldDelegate) =>
      oldDelegate.theme != theme;
}

class _DraggablePlacedItem extends StatefulWidget {
  final PlacedRoomItem item;
  final double roomWidth;
  final double roomHeight;
  final bool selected;
  final VoidCallback onSelect;
  final void Function(double x, double y) onMoved;
  final VoidCallback onDelete;

  const _DraggablePlacedItem({
    super.key,
    required this.item,
    required this.roomWidth,
    required this.roomHeight,
    required this.selected,
    required this.onSelect,
    required this.onMoved,
    required this.onDelete,
  });

  @override
  State<_DraggablePlacedItem> createState() => _DraggablePlacedItemState();
}

class _DraggablePlacedItemState extends State<_DraggablePlacedItem> {
  double? _dragX;
  double? _dragY;

  @override
  Widget build(BuildContext context) {
    final x = _dragX ?? widget.item.x;
    final y = _dragY ?? widget.item.y;

    return Positioned(
      left: x * widget.roomWidth - 40,
      top: y * widget.roomHeight - 40,
      child: GestureDetector(
        onTap: widget.onSelect,
        onPanStart: (_) {
          _dragX = widget.item.x;
          _dragY = widget.item.y;
        },
        onPanUpdate: (details) {
          setState(() {
            _dragX = ((_dragX ?? widget.item.x) +
                    details.delta.dx / widget.roomWidth)
                .clamp(0.08, 0.92);
            _dragY = ((_dragY ?? widget.item.y) +
                    details.delta.dy / widget.roomHeight)
                .clamp(0.18, 0.88);
          });
        },
        onPanEnd: (_) {
          final fx = _dragX ?? widget.item.x;
          final fy = _dragY ?? widget.item.y;
          _dragX = null;
          _dragY = null;
          widget.onMoved(fx, fy);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: widget.selected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppConfig.carrotOrange,
                        width: 2.5,
                      ),
                    )
                  : null,
              child: RoomItemGraphic(type: widget.item.type, size: 74),
            ),
            if (widget.selected)
              Positioned(
                top: -8,
                right: -8,
                child: GestureDetector(
                  onTap: widget.onDelete,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppConfig.softPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrayArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TrayArrowButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 70,
        decoration: BoxDecoration(
          color: AppConfig.sunnyYellow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2.5),
        ),
        child: Icon(icon, color: AppConfig.warmBrown, size: 28),
      ),
    );
  }
}
