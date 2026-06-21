import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulatro2/core/config/perk_catalog.dart';
import 'package:kalkulatro2/core/game/bonus_objective.dart';
import 'package:kalkulatro2/core/game/calculator_profile.dart';
import 'package:kalkulatro2/core/game/game_controller.dart';
import 'package:kalkulatro2/core/game/perk.dart';
import 'package:kalkulatro2/core/game/game_status.dart';
import 'package:kalkulatro2/core/game/round_timer.dart';
import 'package:kalkulatro2/core/save/game_save_service.dart';
import 'package:kalkulatro2/data/game_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  RoundTimer buildManualTimer() {
    return RoundTimer(
      periodicTimerFactory: (duration, callback) =>
          Timer.periodic(const Duration(days: 1), callback),
    );
  }

  test('timer timeout updates status when lives remain', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(1),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.tickTimerForTest(controller.state.timeLimitSeconds);

    expect(controller.state.gameStatus, GameStatus.timeout);
    expect(controller.state.phase, GamePhase.playing);
    expect(controller.state.remainingLives, controller.state.maxLives - 1);
    expect(controller.isTimerRunningForTest, isFalse);
    controller.dispose();
  });

  test('timer timeout can lead to game over when no lives remain', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(1),
    );

    controller.startGame(difficulty: difficultyOptions[4]);
    controller.tickTimerForTest(controller.state.timeLimitSeconds);

    expect(controller.state.gameStatus, GameStatus.gameOver);
    expect(controller.state.phase, GamePhase.gameOver);
    expect(controller.state.remainingLives, 0);
    expect(controller.isTimerRunningForTest, isFalse);
    controller.dispose();
  });

  test('submitEquation correct changes phase to roundCompletion', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.phase, GamePhase.roundCompletion);
    expect(controller.state.gameStatus, GameStatus.roundSuccess);
    expect(controller.state.lastRoundReward, isNotNull);
    expect(controller.state.activeBonusObjectives, isNotEmpty);
    expect(controller.isTimerRunningForTest, isFalse);
    controller.dispose();
  });

  test('submitEquation correct does not immediately increase stage', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.currentStage, 1);
    controller.dispose();
  });

  test('continueFromRoundCompletion changes phase to shop', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();

    expect(controller.state.phase, GamePhase.shop);
    expect(controller.state.shopInventory, isNotEmpty);
    expect(controller.isTimerRunningForTest, isFalse);
    controller.dispose();
  });

  test('startNextRound from shop increases stage and returns to playing', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    final previousTarget = controller.state.target;
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.startNextRound();

    expect(controller.state.currentStage, 2);
    expect(controller.state.target, isNot(previousTarget));
    expect(controller.state.debugSolution, isNotNull);
    expect(controller.state.phase, GamePhase.playing);
    expect(controller.state.gameStatus, GameStatus.playing);
    expect(controller.isTimerRunningForTest, isTrue);
    controller.dispose();
  });

  test('wrong answer does not open round completion', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(1),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.inputNumber(1);
    controller.inputOperator('+');
    controller.inputNumber(2);
    controller.submitEquation();

    expect(controller.state.phase, isNot(GamePhase.roundCompletion));
    expect(controller.state.phase, GamePhase.playing);
    controller.dispose();
  });

  test('timeout does not open shop', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(1),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.tickTimerForTest(controller.state.timeLimitSeconds);

    expect(controller.state.phase, isNot(GamePhase.shop));
    controller.dispose();
  });

  test('isBossStage is true on multiples of 5', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    for (var stage = 1; stage < 5; stage++) {
      enterExpression(controller, controller.state.debugSolution!);
      controller.submitEquation();
      controller.continueFromRoundCompletion();
      controller.startNextRound();
    }

    expect(controller.state.currentStage, 5);
    expect(controller.state.isBossStage, isTrue);
    controller.dispose();
  });

  test('startNextRound generates a solvable target', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.startNextRound();

    expect(controller.state.debugSolution, isNotNull);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.phase, GamePhase.roundCompletion);
    controller.dispose();
  });

  test('targets before stage 5 stay below 500', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    expect(controller.state.target, lessThan(500));

    for (var stage = 1; stage < 4; stage++) {
      enterExpression(controller, controller.state.debugSolution!);
      controller.submitEquation();
      controller.continueFromRoundCompletion();
      controller.startNextRound();
      expect(controller.state.currentStage, stage + 1);
      expect(controller.state.target, lessThan(500));
    }

    controller.dispose();
  });

  test('completeRound creates reward with correct total and adds money', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.tickTimerForTest(15);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    final reward = controller.state.lastRoundReward!;
    final expectedTotal =
        reward.baseReward +
        reward.timeBonus +
        reward.stageBonus +
        reward.bonusObjectiveReward;

    expect(reward.totalReward, expectedTotal);
    expect(controller.state.money, expectedTotal);
    controller.dispose();
  });

  test(
    'startRound generates 3 active bonus objectives and resets counters',
    () {
      final controller = GameController(
        roundTimer: buildManualTimer(),
        random: Random(7),
      );

      controller.startGame(difficulty: difficultyOptions[1]);

      expect(controller.state.activeBonusObjectives.length, 3);
      expect(controller.state.mistakesThisRound, 0);
      expect(controller.state.operatorsUsedThisRound, 0);
      expect(controller.state.completedBonusObjectiveCount, 0);
      controller.dispose();
    },
  );

  test('mistakesThisRound increases on wrong submit', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.inputNumber(1);
    controller.inputOperator('+');
    controller.inputNumber(2);
    controller.submitEquation();

    expect(controller.state.mistakesThisRound, 1);
    controller.dispose();
  });

  test('finishWithTimeRemaining completes when enough time remains', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setActiveBonusObjectiveForTest(
      const BonusObjective(
        id: 'fast_solve',
        title: 'Fast Solve',
        description: 'Finish with at least 20 seconds remaining',
        rewardMoney: 2,
        type: BonusObjectiveType.finishWithTimeRemaining,
      ),
    );
    controller.tickTimerForTest(10);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.completedBonusObjectiveCount, 1);
    expect(controller.state.lastRoundReward!.bonusObjectiveReward, 2);
    controller.dispose();
  });

  test('useExactOperatorCount completes when operator count matches', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setActiveBonusObjectiveForTest(
      const BonusObjective(
        id: 'clean_formula',
        title: 'Clean Formula',
        description: 'Use exactly 3 operators',
        rewardMoney: 2,
        type: BonusObjectiveType.useExactOperatorCount,
      ),
    );
    controller.setTargetForTest(144);
    controller.inputNumber(9);
    controller.inputOperator('*');
    controller.inputNumber(8);
    controller.inputOperator('+');
    controller.inputNumber(9);
    controller.inputOperator('*');
    controller.inputNumber(8);
    controller.submitEquation();

    expect(controller.state.completedBonusObjectiveCount, 1);
    expect(controller.state.operatorsUsedThisRound, 3);
    expect(controller.state.lastRoundReward!.bonusObjectiveReward, 2);
    controller.dispose();
  });

  test('noMistake completes when there are no mistakes', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setActiveBonusObjectiveForTest(
      const BonusObjective(
        id: 'perfect_attempt',
        title: 'Perfect Attempt',
        description: 'Clear the round without mistakes',
        rewardMoney: 3,
        type: BonusObjectiveType.noMistake,
      ),
    );
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.mistakesThisRound, 0);
    expect(controller.state.completedBonusObjectiveCount, 1);
    expect(controller.state.lastRoundReward!.bonusObjectiveReward, 3);
    expect(controller.state.lastRoundReward!.totalReward, greaterThan(3));
    controller.dispose();
  });

  test('bonus objective can fail without adding reward', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setActiveBonusObjectiveForTest(
      const BonusObjective(
        id: 'fast_solve',
        title: 'Fast Solve',
        description: 'Finish with at least 20 seconds remaining',
        rewardMoney: 2,
        type: BonusObjectiveType.finishWithTimeRemaining,
      ),
    );
    controller.tickTimerForTest(50);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.completedBonusObjectiveCount, 0);
    expect(controller.state.lastRoundReward!.bonusObjectiveReward, 0);
    controller.dispose();
  });

  test('completeRound stores stage time and submitted equation', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.tickTimerForTest(10);
    final submittedEquation = controller.state.debugSolution!;
    enterExpression(controller, submittedEquation);
    controller.submitEquation();

    expect(controller.state.lastClearedStage, 1);
    expect(controller.state.lastRemainingTime, 50);
    expect(
      controller.state.lastSubmittedEquation,
      submittedEquation.replaceAll('*', 'X').replaceAll('/', '÷'),
    );
    controller.dispose();
  });

  test('buyShopItem reduces money and adds owned perk', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();

    final item = controller.state.shopInventory.first;
    final moneyBefore = controller.state.money;
    controller.buyShopItem(item.id);

    expect(controller.state.money, moneyBefore - item.perk.price);
    expect(
      controller.state.ownedPerks.map((perk) => perk.id),
      contains(item.perk.id),
    );
    controller.dispose();
  });

  test('money does not change when buying without enough cash', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.openShop();
    final originalMoney = controller.state.money;
    controller.buyShopItem(controller.state.shopInventory.first.id);

    expect(controller.state.money, originalMoney);
    expect(controller.state.ownedPerks, isEmpty);
    controller.dispose();
  });

  test('item cannot be purchased twice', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    final item = controller.state.shopInventory.first;

    controller.buyShopItem(item.id);
    final moneyAfterFirstBuy = controller.state.money;
    controller.buyShopItem(item.id);

    expect(controller.state.money, moneyAfterFirstBuy);
    expect(
      controller.state.ownedPerks
          .where((perk) => perk.id == item.perk.id)
          .length,
      1,
    );
    controller.dispose();
  });

  test('extra life perk increases lives', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.grantPerkForTest(
      perkCatalog.firstWhere((perk) => perk.type == PerkType.extraLife),
    );

    expect(controller.state.maxLives, 4);
    expect(controller.state.remainingLives, 4);
    controller.dispose();
  });

  test('time boost increases next round time limit', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.grantPerkForTest(
      perkCatalog.firstWhere((perk) => perk.type == PerkType.timeBoost),
    );
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.startNextRound();

    expect(controller.state.timeLimitSeconds, 70);
    expect(controller.state.remainingTimeSeconds, 70);
    controller.dispose();
  });

  test('two digit permit increases round allowance', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.grantPerkForTest(
      perkCatalog.firstWhere((perk) => perk.type == PerkType.twoDigitPermit),
    );
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.startNextRound();

    expect(controller.state.twoDigitUsesPerRound, 1);
    expect(controller.state.remainingTwoDigitUsesThisRound, 1);
    controller.inputNumber(1);
    controller.inputNumber(2);
    expect(controller.state.displayInput, '12');
    expect(controller.state.remainingTwoDigitUsesThisRound, 0);
    controller.dispose();
  });

  test('startNextRound clears shop inventory', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    expect(controller.state.shopInventory, isNotEmpty);

    controller.startNextRound();

    expect(controller.state.shopInventory, isEmpty);
    controller.dispose();
  });

  test('perk catalog contains all referenced perks', () {
    const expectedIds = {
      'rule_breaker',
      'greedy_billy',
      'double_jeopardy',
      'healing_hands',
      'enlightened_sight',
      'life_insurance',
      'the_twin',
      'injury_time',
      'healthy_diet',
      'holy_shield',
      'the_manipulator',
      're_target',
    };

    expect(
      perkCatalog.map((perk) => perk.id).toSet(),
      containsAll(expectedIds),
    );
  });

  test('Greedy Billy adds +1 per completed objective', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'greedy_billy'),
    ]);
    controller.setActiveBonusObjectivesForTest(const [
      BonusObjective(
        id: 'perfect_attempt',
        title: 'Perfect Attempt',
        description: 'Clear the round without mistakes',
        rewardMoney: 3,
        type: BonusObjectiveType.noMistake,
      ),
      BonusObjective(
        id: 'no_division',
        title: 'No Division',
        description: 'Do not use division',
        rewardMoney: 2,
        type: BonusObjectiveType.noDivision,
      ),
    ]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(controller.state.completedBonusObjectiveCount, 2);
    expect(controller.state.lastRoundReward!.bonusObjectiveReward, 7);
    controller.dispose();
  });

  test('Double Jeopardy doubles round reward', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'double_jeopardy'),
    ]);
    controller.setActiveBonusObjectiveForTest(
      const BonusObjective(
        id: 'perfect_attempt',
        title: 'Perfect Attempt',
        description: 'Clear the round without mistakes',
        rewardMoney: 3,
        type: BonusObjectiveType.noMistake,
      ),
    );
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    final reward = controller.state.lastRoundReward!;
    expect(reward.multiplier, 2);
    expect(
      reward.totalReward,
      (reward.baseReward +
              reward.timeBonus +
              reward.stageBonus +
              reward.bonusObjectiveReward) *
          2,
    );
    controller.dispose();
  });

  test('Double Jeopardy doubles damage', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'double_jeopardy'),
    ]);
    controller.loseLife();

    expect(controller.state.remainingLives, 1);
    controller.dispose();
  });

  test('Healing Hands restores one heart every 3 cleared rounds', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'healing_hands'),
    ]);
    controller.setRemainingLivesForTest(2);

    for (var index = 0; index < 3; index++) {
      enterExpression(controller, controller.state.debugSolution!);
      controller.submitEquation();
      if (index < 2) {
        controller.continueFromRoundCompletion();
        controller.startNextRound();
      }
    }

    expect(controller.state.roundsClearedCount, 3);
    expect(controller.state.remainingLives, 3);
    controller.dispose();
  });

  test('Life Insurance prevents game over once', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[4]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'life_insurance'),
    ]);
    controller.loseLife();

    expect(controller.state.phase, GamePhase.playing);
    expect(controller.state.remainingLives, 1);
    expect(
      controller.state.ownedPerks
          .firstWhere((perk) => perk.id == 'life_insurance')
          .isConsumed,
      isTrue,
    );

    controller.resetRound();
    controller.loseLife();
    expect(controller.state.phase, GamePhase.gameOver);
    controller.dispose();
  });

  test('The Twin increases two digit allowance by one', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.grantPerkForTest(
      perkCatalog.firstWhere((perk) => perk.id == 'the_twin'),
    );
    controller.startRound();

    expect(controller.state.remainingTwoDigitUsesThisRound, 1);
    controller.inputNumber(1);
    controller.inputNumber(2);
    expect(controller.state.displayInput, '12');
    controller.dispose();
  });

  test('Injury Time adds 15 seconds on normal rounds', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'injury_time'),
    ]);
    controller.startRound();

    expect(controller.state.timeLimitSeconds, 75);
    controller.dispose();
  });

  test('Injury Time adds 10 seconds on boss rounds', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'injury_time'),
    ]);
    controller.setCurrentStageForTest(5);
    controller.startRound();

    expect(controller.state.timeLimitSeconds, 70);
    controller.dispose();
  });

  test('Healthy Diet increases current and max hearts when bought', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.grantPerkForTest(
      perkCatalog.firstWhere((perk) => perk.id == 'healthy_diet'),
    );

    expect(controller.state.maxLives, 4);
    expect(controller.state.remainingLives, 4);
    controller.dispose();
  });

  test('Holy Shield can prevent damage', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: FixedShieldRandom(),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'holy_shield'),
    ]);
    controller.loseLife();

    expect(controller.state.remainingLives, controller.state.maxLives);
    expect(controller.state.phase, GamePhase.playing);
    controller.dispose();
  });

  test('The Manipulator rerolls boss requirements for \$5', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'the_manipulator'),
    ]);
    controller.setCurrentStageForTest(5);
    controller.setMoneyForTest(10);
    controller.startRound();
    final initialIds = controller.state.activeBonusObjectives
        .map((objective) => objective.id)
        .toList(growable: false);

    controller.rerollBossRequirements();

    expect(controller.state.money, 5);
    expect(controller.state.bossRequirementRerollUsed, isTrue);
    expect(
      controller.state.activeBonusObjectives.map((objective) => objective.id),
      isNot(equals(initialIds)),
    );
    controller.dispose();
  });

  test('The Manipulator cannot be used twice in one boss round', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 'the_manipulator'),
    ]);
    controller.setCurrentStageForTest(5);
    controller.setMoneyForTest(10);
    controller.startRound();

    controller.rerollBossRequirements();
    final moneyAfterFirstUse = controller.state.money;
    final idsAfterFirstUse = controller.state.activeBonusObjectives
        .map((objective) => objective.id)
        .toList(growable: false);
    controller.rerollBossRequirements();

    expect(controller.state.money, moneyAfterFirstUse);
    expect(
      controller.state.activeBonusObjectives.map((objective) => objective.id),
      equals(idsAfterFirstUse),
    );
    controller.dispose();
  });

  test('Re-target rerolls target for \$3', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 're_target'),
    ]);
    controller.setMoneyForTest(10);
    controller.inputNumber(1);
    final originalTarget = controller.state.target;

    controller.rerollTarget();

    expect(controller.state.money, 7);
    expect(controller.state.target, isNot(originalTarget));
    expect(controller.state.equationTokens, isEmpty);
    controller.dispose();
  });

  test('Re-target does nothing when money is insufficient', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.setOwnedPerksForTest([
      perkCatalog.firstWhere((perk) => perk.id == 're_target'),
    ]);
    controller.setMoneyForTest(2);
    final originalTarget = controller.state.target;

    controller.rerollTarget();

    expect(controller.state.money, 2);
    expect(controller.state.target, originalTarget);
    controller.dispose();
  });

  test(
    'Enlightened Sight stores formula hint output without exposing solution',
    () {
      final controller = GameController(
        roundTimer: buildManualTimer(),
        random: Random(7),
      );

      controller.startGame(difficulty: difficultyOptions[1]);
      controller.setOwnedPerksForTest([
        perkCatalog.firstWhere((perk) => perk.id == 'enlightened_sight'),
      ]);
      controller.inputNumber(1);
      controller.inputOperator('+');
      controller.inputNumber(2);

      expect(controller.state.formulaHintOutput, '3');
      expect(
        controller.state.formulaHintOutput,
        isNot(controller.state.debugSolution),
      );
      controller.dispose();
    },
  );

  test('Basic Calc does not add starting buffs', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.basic,
    );

    expect(controller.state.selectedCalculator, CalculatorType.basic);
    expect(controller.state.money, 0);
    expect(controller.state.maxLives, 3);
    expect(controller.state.timeLimitSeconds, 60);
    controller.dispose();
  });

  test('Sea Calc gives +30 seconds on normal rounds', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.sea,
    );

    expect(controller.state.timeLimitSeconds, 90);
    controller.dispose();
  });

  test('Sea Calc gives +20 seconds on boss rounds', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.sea,
    );
    controller.setCurrentStageForTest(5);
    controller.startRound();

    expect(controller.state.timeLimitSeconds, 80);
    controller.dispose();
  });

  test('Golden Calc starts with \$10', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.golden,
    );

    expect(controller.state.money, 10);
    controller.dispose();
  });

  test('Golden Calc does not grant \$10 again each round', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.golden,
    );
    final startingMoney = controller.state.money;
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();

    expect(
      controller.state.money,
      startingMoney + controller.state.lastRoundReward!.totalReward,
    );
    controller.dispose();
  });

  test('Lucky Calc gives \$7 when random succeeds', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: ControlledRandom(0.0),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.lucky,
    );
    controller.setTargetForTest(3);
    controller.inputNumber(1);
    controller.inputOperator('+');
    controller.inputNumber(2);
    controller.submitEquation();

    expect(controller.state.lastLuckyBonus, 7);
    expect(controller.state.lastRoundReward!.calculatorBonusReward, 7);
    controller.dispose();
  });

  test('Lucky Calc does not give bonus when random fails', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: ControlledRandom(0.99),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.lucky,
    );
    controller.setTargetForTest(3);
    controller.inputNumber(1);
    controller.inputOperator('+');
    controller.inputNumber(2);
    controller.submitEquation();

    expect(controller.state.lastLuckyBonus, 0);
    expect(controller.state.lastRoundReward!.calculatorBonusReward, 0);
    controller.dispose();
  });

  test('Nebula Calc makes first shop reroll free', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.nebula,
    );
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    final moneyBefore = controller.state.money;

    controller.rerollShopInventory();

    expect(controller.state.money, moneyBefore);
    expect(controller.state.firstShopRerollUsed, isTrue);
    expect(controller.state.isFirstShopRerollFreeAvailable, isFalse);
    controller.dispose();
  });

  test('Nebula Calc gives +\$1 if all 3 objectives are completed', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.nebula,
    );
    controller.setTargetForTest(3);
    controller.setActiveBonusObjectivesForTest(const [
      BonusObjective(
        id: 'perfect_attempt',
        title: 'Perfect Attempt',
        description: 'Clear the round without mistakes',
        rewardMoney: 3,
        type: BonusObjectiveType.noMistake,
      ),
      BonusObjective(
        id: 'no_division',
        title: 'No Division',
        description: 'Do not use division',
        rewardMoney: 2,
        type: BonusObjectiveType.noDivision,
      ),
      BonusObjective(
        id: 'short_formula',
        title: 'Short Formula',
        description: 'Use at most 4 numbers',
        rewardMoney: 2,
        type: BonusObjectiveType.shortFormula,
      ),
    ]);
    controller.inputNumber(1);
    controller.inputOperator('+');
    controller.inputNumber(2);
    controller.submitEquation();

    expect(controller.state.completedBonusObjectiveCount, 3);
    expect(controller.state.lastRoundReward!.calculatorBonusReward, 1);
    controller.dispose();
  });

  test('Nebula Calc does not give +\$1 if objectives are incomplete', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.nebula,
    );
    controller.setTargetForTest(3);
    controller.setActiveBonusObjectivesForTest(const [
      BonusObjective(
        id: 'perfect_attempt',
        title: 'Perfect Attempt',
        description: 'Clear the round without mistakes',
        rewardMoney: 3,
        type: BonusObjectiveType.noMistake,
      ),
      BonusObjective(
        id: 'no_division',
        title: 'No Division',
        description: 'Do not use division',
        rewardMoney: 2,
        type: BonusObjectiveType.noDivision,
      ),
      BonusObjective(
        id: 'clean_formula',
        title: 'Clean Formula',
        description: 'Use exactly 3 operators',
        rewardMoney: 2,
        type: BonusObjectiveType.useExactOperatorCount,
      ),
    ]);
    controller.inputNumber(1);
    controller.inputOperator('+');
    controller.inputNumber(2);
    controller.submitEquation();

    expect(controller.state.completedBonusObjectiveCount, 2);
    expect(controller.state.lastRoundReward!.calculatorBonusReward, 0);
    controller.dispose();
  });

  test('Rose Calc adds 2 hearts at start run', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.rose,
    );

    expect(controller.state.maxLives, 5);
    expect(controller.state.remainingLives, 5);
    controller.dispose();
  });

  test('Rose Calc boss damage becomes double', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.rose,
    );
    controller.setCurrentStageForTest(5);
    controller.loseLife();

    expect(controller.state.remainingLives, 3);
    controller.dispose();
  });

  test('selectedCalculator is stored in GameState', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.sea,
    );

    expect(controller.state.selectedCalculator, CalculatorType.sea);
    controller.dispose();
  });

  test('startGame defaults to Basic Calc when selection is omitted', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);

    expect(controller.state.selectedCalculator, CalculatorType.basic);
    controller.dispose();
  });

  test('load phase shop does not start timer', () async {
    final store = InMemorySaveStore();
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
      saveService: GameSaveService(store: store),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();

    final restored = await controller.restoreSavedGame();

    expect(restored, isTrue);
    expect(controller.state.phase, GamePhase.shop);
    expect(controller.isTimerRunningForTest, isFalse);
    controller.dispose();
  });

  test('load phase playing resumes timer from remainingTimeSeconds', () async {
    final store = InMemorySaveStore();
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
      saveService: GameSaveService(store: store),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    controller.tickTimerForTest(5);
    final remainingBeforeSave = controller.state.remainingTimeSeconds;
    await controller.loadSavedGameData();
    await GameSaveService(store: store).saveGame(controller.state);

    final restored = await controller.restoreSavedGame();

    expect(restored, isTrue);
    expect(controller.state.phase, GamePhase.playing);
    expect(controller.state.remainingTimeSeconds, remainingBeforeSave);
    expect(controller.isTimerRunningForTest, isTrue);
    controller.dispose();
  });

  test('rerollShop changes inventory', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.setMoneyForTest(20);
    final previousIds = controller.state.shopInventory
        .map((item) => item.perk.id)
        .toSet();

    controller.rerollShopInventory();

    expect(
      controller.state.shopInventory.map((item) => item.perk.id).toSet(),
      isNot(equals(previousIds)),
    );
    controller.dispose();
  });

  test('rerollShop reduces money by reroll cost', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.setMoneyForTest(10);

    controller.rerollShopInventory();

    expect(controller.state.money, 8);
    expect(controller.state.shopRerollCost, 2);
    controller.dispose();
  });

  test('rerollShop fails when money is insufficient', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.setMoneyForTest(1);
    final previousIds = controller.state.shopInventory
        .map((item) => item.perk.id)
        .toList(growable: false);

    controller.rerollShopInventory();

    expect(controller.state.money, 1);
    expect(
      controller.state.shopInventory.map((item) => item.perk.id).toList(),
      equals(previousIds),
    );
    controller.dispose();
  });

  test('Nebula Calc second reroll is paid', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(
      difficulty: difficultyOptions[1],
      selectedCalculator: CalculatorType.nebula,
    );
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.setMoneyForTest(10);

    controller.rerollShopInventory();
    final moneyAfterFirst = controller.state.money;
    controller.rerollShopInventory();

    expect(moneyAfterFirst, 10);
    expect(controller.state.money, 8);
    expect(controller.state.shopRerollCountThisShop, 2);
    controller.dispose();
  });

  test('reroll count resets on next round', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.setMoneyForTest(10);
    controller.rerollShopInventory();

    controller.startNextRound();

    expect(controller.state.shopRerollCountThisShop, 0);
    expect(controller.state.firstShopRerollUsed, isFalse);
    expect(controller.state.shopRerollCost, 2);
    controller.dispose();
  });

  test('purchased item remains purchased after reroll when it reappears', () {
    final controller = GameController(
      roundTimer: buildManualTimer(),
      random: Random(7),
    );

    controller.startGame(difficulty: difficultyOptions[1]);
    enterExpression(controller, controller.state.debugSolution!);
    controller.submitEquation();
    controller.continueFromRoundCompletion();
    controller.setMoneyForTest(100);
    final boughtItem = controller.state.shopInventory.first;

    controller.buyShopItem(boughtItem.id);
    while (!controller.state.shopInventory.any(
      (item) => item.perk.id == boughtItem.perk.id && item.purchased,
    )) {
      controller.rerollShopInventory();
    }

    final rerolledItem = controller.state.shopInventory.firstWhere(
      (item) => item.perk.id == boughtItem.perk.id,
    );
    final moneyBeforeRetry = controller.state.money;
    controller.buyShopItem(rerolledItem.id);

    expect(rerolledItem.purchased, isTrue);
    expect(controller.state.money, moneyBeforeRetry);
    controller.dispose();
  });
}

void enterExpression(GameController controller, String expression) {
  for (final char in expression.split('')) {
    final number = int.tryParse(char);
    if (number != null) {
      controller.inputNumber(number);
      continue;
    }

    controller.inputOperator(char);
  }
}

class ControlledRandom implements Random {
  ControlledRandom(this.value);

  final double value;
  final Random _delegate = Random(1);

  @override
  bool nextBool() => _delegate.nextBool();

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => _delegate.nextInt(max);
}

class FixedShieldRandom extends ControlledRandom {
  FixedShieldRandom() : super(0.0);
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
