import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_strings.dart';

Future<bool> showParentalGate(BuildContext context, AppStrings strings) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _ParentalGateDialog(strings: strings),
  );
  return result ?? false;
}

class _ParentalGateDialog extends StatefulWidget {
  final AppStrings strings;

  const _ParentalGateDialog({required this.strings});

  @override
  State<_ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<_ParentalGateDialog> {
  final math.Random _rng = math.Random();
  late int _a;
  late int _b;
  late int _answer;
  late List<int> _choices;
  bool _showWrong = false;

  @override
  void initState() {
    super.initState();
    _generateQuestion();
  }

  void _generateQuestion() {
    _a = 3 + _rng.nextInt(7); // 3..9
    _b = 4 + _rng.nextInt(6); // 4..9
    _answer = _a * _b;
    final set = <int>{_answer};
    while (set.length < 4) {
      final offset = (_rng.nextInt(7) + 1) * (_rng.nextBool() ? 1 : -1);
      final candidate = _answer + offset;
      if (candidate > 0) set.add(candidate);
    }
    _choices = set.toList()..shuffle(_rng);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return AlertDialog(
      backgroundColor: AppConfig.creamWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppConfig.skyBlue, width: 3),
      ),
      title: Row(
        children: [
          const Icon(Icons.lock_rounded, color: AppConfig.skyBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              s.parentGateTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppConfig.warmBrown,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.parentGatePrompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppConfig.warmBrown,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: AppConfig.sunnyYellow.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '$_a × $_b = ?',
              key: const ValueKey('parent_gate_question'),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppConfig.warmBrown,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: _choices.map((value) {
              return SizedBox(
                width: 92,
                height: 48,
                child: ElevatedButton(
                  key: ValueKey('parent_gate_choice_$value'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConfig.skyBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    if (value == _answer) {
                      Navigator.of(context).pop(true);
                    } else {
                      setState(() {
                        _showWrong = true;
                        _generateQuestion();
                      });
                    }
                  },
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_showWrong) ...[
            const SizedBox(height: 12),
            Text(
              s.parentGateWrong,
              style: const TextStyle(
                color: AppConfig.carrotOrange,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            s.cancelLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppConfig.warmBrown,
            ),
          ),
        ),
      ],
    );
  }
}
