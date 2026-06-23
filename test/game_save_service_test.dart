import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulatro/core/game/bonus_objective.dart';
import 'package:kalkulatro/core/game/calculator_profile.dart';
import 'package:kalkulatro/core/game/game_state.dart';
import 'package:kalkulatro/core/game/game_status.dart';
import 'package:kalkulatro/core/game/perk.dart';
import 'package:kalkulatro/core/save/game_save_data.dart';
import 'package:kalkulatro/core/save/game_save_service.dart';

void main() {
  test('GameSaveData toJson/fromJson preserves important fields', () {
    final data = GameSaveData(
      id: 'save_1',
      savedAt: DateTime.utc(2026, 6, 21, 10, 30),
      currentStage: 5,
      money: 17,
      currentLives: 2,
      maxLives: 4,
      selectedCalculator: CalculatorType.nebula,
      selectedDifficultyName: 'Novice',
      ownedPerkIds: const ['greedy_billy', 're_target'],
      shopRerollCost: 0,
      shopRerollCountThisShop: 1,
      firstShopRerollUsed: true,
      target: 321,
      availableNumbers: const [1, 2, 3, 4],
      availableOperators: const ['+', '*'],
      activeBonusObjectives: const [
        BonusObjectiveSaveData(
          id: 'perfect_attempt',
          title: 'Perfect Attempt',
          description: 'Clear without mistakes',
          rewardMoney: 3,
          type: BonusObjectiveType.noMistake,
          completed: true,
        ),
      ],
      remainingTimeSeconds: 42,
      timeLimitSeconds: 75,
      gamePhase: GamePhase.shop,
      isBossStage: true,
      clearedRounds: 4,
      shopInventory: const [
        ShopItemSaveData(
          id: 'shop_5_re_target',
          perkId: 're_target',
          purchased: false,
        ),
      ],
      currentInputTokens: const ['1', '+', '2'],
      bonusObjectives: const ['Perfect Attempt\nClear without mistakes\n+\$3'],
      extraTimeLimitBonus: 10,
      twoDigitUsesPerRound: 1,
      remainingTwoDigitUsesThisRound: 1,
      unlockedExtraOperatorIds: const ['modulo'],
    );

    final restored = GameSaveData.fromJson(data.toJson());

    expect(restored.currentStage, 5);
    expect(restored.money, 17);
    expect(restored.currentLives, 2);
    expect(restored.selectedCalculator, CalculatorType.nebula);
    expect(restored.selectedDifficultyName, 'Novice');
    expect(restored.ownedPerkIds, ['greedy_billy', 're_target']);
    expect(restored.shopRerollCost, 0);
    expect(restored.shopRerollCountThisShop, 1);
    expect(restored.firstShopRerollUsed, isTrue);
    expect(restored.gamePhase, GamePhase.shop);
    expect(restored.currentInputTokens, ['1', '+', '2']);
    expect(restored.toJson().containsValue('Timer'), isFalse);
  });

  test('saveGame and loadGame round-trip state', () async {
    final store = InMemorySaveStore();
    final service = GameSaveService(store: store);
    final state = GameState.initial().copyWith(
      currentStage: 4,
      money: 13,
      remainingLives: 2,
      maxLives: 5,
      selectedCalculator: CalculatorType.rose,
      ownedPerks: const [
        Perk(
          id: 'holy_shield',
          name: 'Holy Shield',
          description: '30% chance to avoid damage.',
          price: 6,
          type: PerkType.holyShield,
          icon: Icons.shield_rounded,
        ),
      ],
      target: 222,
      activeBonusObjectives: const [
        BonusObjective(
          id: 'fast_solve',
          title: 'Fast Solve',
          description: 'Finish fast',
          rewardMoney: 2,
          type: BonusObjectiveType.finishWithTimeRemaining,
        ),
      ],
      remainingTimeSeconds: 39,
      timeLimitSeconds: 70,
      phase: GamePhase.playing,
      unlockedExtraOperators: const ['modulo'],
      availableOperators: const ['+', '-', '*', '/', '^', '%'],
    );

    await service.saveGame(state, difficultyName: 'Rookie');
    final save = await service.loadGame(
      calculator: CalculatorType.rose,
      difficultyName: 'Rookie',
    );

    expect(save, isNotNull);
    expect(save!.currentStage, 4);
    expect(save.money, 13);
    expect(save.currentLives, 2);
    expect(save.selectedCalculator, CalculatorType.rose);
    expect(save.ownedPerkIds, ['holy_shield']);
    expect(save.unlockedExtraOperatorIds, ['modulo']);
  });

  test('deleteSave removes persisted save', () async {
    final store = InMemorySaveStore();
    final service = GameSaveService(store: store);

    await store.write(GameSaveService.saveKey, '{"id":"temp"}');
    expect(await service.hasSave(), isTrue);

    await service.deleteSave();

    expect(await service.hasSave(), isFalse);
  });
}

class InMemorySaveStore implements SaveStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<String?> read(String key) async {
    return _values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}
