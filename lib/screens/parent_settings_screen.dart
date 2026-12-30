import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_strings.dart';
import '../state/game_controller.dart';
import '../widgets/privacy_policy_sheet.dart';

class ParentSettingsScreen extends StatefulWidget {
  final GameController controller;

  const ParentSettingsScreen({super.key, required this.controller});

  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  String? _statusMessage;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _handleBuy() async {
    final s = widget.controller.strings;
    final ok = await widget.controller.purchaseService.buyUnlockBundle();
    if (!mounted) return;
    setState(() {
      _statusMessage = ok ? s.purchaseSuccessMsg : s.storeUnavailableMsg;
    });
  }

  Future<void> _handleRestore() async {
    final s = widget.controller.strings;
    final ok = await widget.controller.purchaseService.restorePurchases();
    if (!mounted) return;
    setState(() {
      _statusMessage = ok ? s.purchaseRestoredMsg : s.storeUnavailableMsg;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final state = widget.controller.state;
        final unlocked = state.hasUnlockedAll;
        final price = widget.controller.purchaseService.formattedPrice;

        return Scaffold(
          backgroundColor: AppConfig.creamWhite,
          appBar: AppBar(
            backgroundColor: AppConfig.skyBlue,
            foregroundColor: Colors.white,
            title: Text(
              s.parentSettingsTitle,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // One-time purchase card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: unlocked
                        ? AppConfig.meadowGreen
                        : AppConfig.carrotOrange,
                    width: 3,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          unlocked
                              ? Icons.verified_rounded
                              : Icons.home_work_rounded,
                          color: unlocked
                              ? AppConfig.meadowGreen
                              : AppConfig.carrotOrange,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.purchaseBundleTitle(isAndroid: _isAndroid),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppConfig.warmBrown,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.purchaseBundleSubtitle(isAndroid: _isAndroid),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppConfig.warmBrown,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (unlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppConfig.meadowGreen.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          s.unlockedLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppConfig.deepMeadow,
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              key: const ValueKey('buy_unlock_button'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConfig.carrotOrange,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _handleBuy,
                              child: Text(
                                price != null
                                    ? '${s.buyOnceLabel} ($price)'
                                    : s.buyOnceLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            key: const ValueKey('restore_purchase_button'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppConfig.warmBrown,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _handleRestore,
                            child: Text(
                              s.restorePurchaseLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _statusMessage!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppConfig.skyBlue,
                        ),
                      ),
                    ],
                    if (kDebugMode) ...[
                      const Divider(height: 24),
                      SwitchListTile(
                        key: const ValueKey('debug_unlock_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          s.debugUnlockLabel,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        value: unlocked,
                        onChanged: widget.controller.setDebugUnlockAll,
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('debug_festival_button'),
                          icon: const Icon(Icons.emoji_events_rounded),
                          label: Text(
                            s.debugFestivalTestLabel,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed: () async {
                            await widget.controller.debugTrigger15DayTop3();
                            if (!mounted) return;
                            setState(() {
                              _statusMessage = s.debugFestivalTestApplied;
                            });
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Language, sound & voice settings
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppConfig.skyBlue, width: 2.5),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.language_rounded,
                        color: AppConfig.skyBlue,
                      ),
                      title: Text(
                        s.languageSettingTitle,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      trailing: SegmentedButton<AppLanguage>(
                        key: const ValueKey('settings_language_segment'),
                        segments: const [
                          ButtonSegment(
                            value: AppLanguage.en,
                            label: Text('EN'),
                          ),
                          ButtonSegment(
                            value: AppLanguage.de,
                            label: Text('DE'),
                          ),
                        ],
                        selected: {state.language},
                        onSelectionChanged: (sel) =>
                            widget.controller.setLanguage(sel.first),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const ValueKey('settings_sound_switch'),
                      secondary: const Icon(
                        Icons.music_note_rounded,
                        color: AppConfig.meadowGreen,
                      ),
                      title: Text(
                        s.soundSettingTitle,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      value: state.soundEnabled,
                      onChanged: (_) => widget.controller.toggleSound(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const ValueKey('settings_voice_switch'),
                      secondary: const Icon(
                        Icons.record_voice_over_rounded,
                        color: AppConfig.carrotOrange,
                      ),
                      title: Text(
                        s.voiceSettingTitle,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      value: state.voiceEnabled,
                      onChanged: (_) => widget.controller.toggleVoice(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Privacy Policy card
              ListTile(
                key: const ValueKey('settings_privacy_tile'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: AppConfig.skyBlue, width: 2.5),
                ),
                tileColor: Colors.white,
                leading: const Icon(
                  Icons.privacy_tip_rounded,
                  color: AppConfig.skyBlue,
                ),
                title: Text(
                  s.privacyTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppConfig.warmBrown,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showPrivacyPolicySheet(context, s),
              ),
            ],
          ),
        );
      },
    );
  }
}
