import 'package:flutter/material.dart';

class BigIconButton extends StatefulWidget {
  final Color color;
  final Widget icon;
  final String? label;
  final VoidCallback onTap;
  final double size;
  final Color foregroundColor;

  const BigIconButton({
    super.key,
    required this.color,
    required this.icon,
    required this.onTap,
    this.label,
    this.size = 76,
    this.foregroundColor = Colors.white,
  });

  @override
  State<BigIconButton> createState() => _BigIconButtonState();
}

class _BigIconButtonState extends State<BigIconButton> {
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
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: IconTheme(
                  data: IconThemeData(
                    color: widget.foregroundColor,
                    size: widget.size * 0.48,
                  ),
                  child: widget.icon,
                ),
              ),
            ),
            if (widget.label != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  widget.label!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4A3728),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
