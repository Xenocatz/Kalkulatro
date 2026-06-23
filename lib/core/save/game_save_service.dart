import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/game_state.dart';
import '../math/equation_token.dart';
import 'game_save_data.dart';

abstract class SaveStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SharedPreferencesSaveStore implements SaveStore {
  const SharedPreferencesSaveStore();

  static final Map<String, String> _memoryFallback = <String, String>{};

  @override
  Future<String?> read(String key) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getString(key);
    } on MissingPluginException {
      return _memoryFallback[key];
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(key, value);
    } on MissingPluginException {
      _memoryFallback[key] = value;
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(key);
    } on MissingPluginException {
      _memoryFallback.remove(key);
    }
  }
}

class GameSaveService {
  GameSaveService({SaveStore? store})
    : _store = store ?? const SharedPreferencesSaveStore();

  static const String saveKey = 'kalkulatro2_runtime_save';

  final SaveStore _store;

  Future<void> saveGame(GameState state) async {
    final saveData = GameSaveData(
      id: 'runtime_save',
      savedAt: DateTime.now(),
      currentStage: state.currentStage,
      money: state.money,
      currentLives: state.remainingLives,
      maxLives: state.maxLives,
      selectedCalculator: state.selectedCalculator,
      ownedPerkIds: state.ownedPerks
          .map((perk) => perk.id)
          .toList(growable: false),
      shopRerollCost: state.shopRerollCost,
      shopRerollCountThisShop: state.shopRerollCountThisShop,
      firstShopRerollUsed: state.firstShopRerollUsed,
      target: state.target,
      availableNumbers: state.availableNumbers,
      availableOperators: state.availableOperatorSymbols,
      activeBonusObjectives: state.activeBonusObjectives
          .map(BonusObjectiveSaveData.fromBonusObjective)
          .toList(growable: false),
      remainingTimeSeconds: state.remainingTimeSeconds,
      timeLimitSeconds: state.timeLimitSeconds,
      gamePhase: state.phase,
      isBossStage: state.isBossStage,
      clearedRounds: state.roundsClearedCount,
      shopInventory: state.shopInventory
          .map(ShopItemSaveData.fromShopItem)
          .toList(growable: false),
      currentInputTokens: state.equationTokens
          .map((token) => token.value)
          .toList(growable: false),
      bonusObjectives: state.bonusObjectives,
      extraTimeLimitBonus: state.extraTimeLimitBonus,
      twoDigitUsesPerRound: state.twoDigitUsesPerRound,
      remainingTwoDigitUsesThisRound: state.remainingTwoDigitUsesThisRound,
      unlockedExtraOperatorIds: state.unlockedExtraOperatorIds,
    );
    await _store.write(saveKey, jsonEncode(saveData.toJson()));
  }

  Future<GameSaveData?> loadGame() async {
    final raw = await _store.read(saveKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    return GameSaveData.fromJson(decoded);
  }

  Future<bool> hasSave() async {
    final raw = await _store.read(saveKey);
    return raw != null && raw.isNotEmpty;
  }

  Future<void> deleteSave() async {
    await _store.delete(saveKey);
  }

  List<EquationToken> restoreTokens(List<String> values) {
    return values
        .map((value) {
          if (int.tryParse(value) != null) {
            return EquationToken.number(value);
          }
          return switch (value) {
            '(' => const EquationToken.leftParenthesis(),
            ')' => const EquationToken.rightParenthesis(),
            _ => EquationToken.operator(value),
          };
        })
        .toList(growable: false);
  }
}
