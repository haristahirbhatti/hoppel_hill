import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/game_state.dart';

class StorageService {
  static const String _stateKey = 'hoppel_hill_game_state_v1';

  String todayKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<GameState> loadState({
    AppLanguage defaultLanguage = AppLanguage.en,
    DateTime? now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = todayKey(now);
    final raw = prefs.getString(_stateKey);
    if (raw == null || raw.isEmpty) {
      return GameState.initial(
        todayKey: key,
        language: defaultLanguage,
      );
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GameState.fromJson(decoded, key);
      }
    } catch (_) {
      // Fall back cleanly if stored JSON is corrupted.
    }

    return GameState.initial(
      todayKey: key,
      language: defaultLanguage,
    );
  }

  Future<void> saveState(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_stateKey, jsonEncode(state.toJson()));
  }
}
