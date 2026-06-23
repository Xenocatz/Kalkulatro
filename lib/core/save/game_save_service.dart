import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/calculator_profile.dart';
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
  static const String saveKeyPrefix = 'kalkulatro2_runtime_save_slot';

  final SaveStore _store;

  Future<void> saveGame(
    GameState state, {
    required String difficultyName,
  }) async {
    final saveData = GameSaveData(
      id: 'runtime_save',
      savedAt: DateTime.now(),
      currentStage: state.currentStage,
      money: state.money,
      currentLives: state.remainingLives,
      maxLives: state.maxLives,
      selectedCalculator: state.selectedCalculator,
      selectedDifficultyName: difficultyName,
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
    await _store.write(
      _slotKey(
        calculator: state.selectedCalculator,
        difficultyName: difficultyName,
      ),
      jsonEncode(saveData.toJson()),
    );
  }

  Future<GameSaveData?> loadGame({
    CalculatorType? calculator,
    String? difficultyName,
  }) async {
    final raw = await _loadRawSave(
      calculator: calculator,
      difficultyName: difficultyName,
    );
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    return GameSaveData.fromJson(decoded);
  }

  Future<bool> hasSave({
    CalculatorType? calculator,
    String? difficultyName,
  }) async {
    final raw = await _loadRawSave(
      calculator: calculator,
      difficultyName: difficultyName,
    );
    return raw != null && raw.isNotEmpty;
  }

  Future<void> deleteSave({
    CalculatorType? calculator,
    String? difficultyName,
  }) async {
    if (calculator != null && difficultyName != null) {
      await _store.delete(
        _slotKey(calculator: calculator, difficultyName: difficultyName),
      );
      return;
    }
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

  Future<String?> _loadRawSave({
    CalculatorType? calculator,
    String? difficultyName,
  }) async {
    if (calculator != null && difficultyName != null) {
      final slotRaw = await _store.read(
        _slotKey(calculator: calculator, difficultyName: difficultyName),
      );
      if (slotRaw != null && slotRaw.isNotEmpty) {
        return slotRaw;
      }
    }

    final legacyRaw = await _store.read(saveKey);
    if (legacyRaw == null || legacyRaw.isEmpty) {
      return null;
    }
    if (calculator == null || difficultyName == null) {
      return legacyRaw;
    }

    final decoded = jsonDecode(legacyRaw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    final legacySave = GameSaveData.fromJson(decoded);
    if (legacySave.selectedCalculator == calculator &&
        legacySave.selectedDifficultyName == difficultyName) {
      return legacyRaw;
    }
    return null;
  }

  String _slotKey({
    required CalculatorType calculator,
    required String difficultyName,
  }) {
    final normalizedDifficulty = difficultyName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${saveKeyPrefix}__${calculator.name}__$normalizedDifficulty';
  }
}
