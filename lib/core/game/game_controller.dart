import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../models/game_models.dart';
import '../config/operator_catalog.dart';
import '../config/calculator_catalog.dart';
import '../config/bonus_objective_catalog.dart';
import '../config/game_config.dart';
import '../config/perk_catalog.dart';
import '../math/equation_evaluator.dart';
import '../math/equation_token.dart';
import '../math/equation_validator.dart';
import '../save/game_save_data.dart';
import '../save/game_save_service.dart';
import 'bonus_objective.dart';
import 'calculator_profile.dart';
import 'generated_target.dart';
import 'game_operator.dart';
import 'game_state.dart';
import 'game_status.dart';
import 'perk.dart';
import 'round_reward.dart';
import 'round_timer.dart';
import 'solvable_target_generator.dart';

class GameController extends ChangeNotifier {
  static const int _bonusObjectivesPerRound = 3;
  static const int _bossRequiredCompletedObjectives = 3;
  static const int _bossRequirementRerollCost = 5;
  static const int _targetRerollCost = 3;
  static const int _shopRerollCost = 2;
  static const int _maxOwnedPerks = 3;
  static const double _shopSellRefundRate = 0.5;
  static const int _bossRoundBaseReward = 5;
  static const int _earlyRoundTargetMaxExclusive = 500;
  static const double _holyShieldAvoidChance = 0.3;
  static const double _luckyCalcBonusChance = 0.33;

  GameController({
    EquationValidator? validator,
    EquationEvaluator? evaluator,
    RoundTimer? roundTimer,
    Random? random,
    SolvableTargetGenerator? targetGenerator,
    GameSaveService? saveService,
  }) : _validator = validator ?? const EquationValidator(),
       _evaluator = evaluator ?? const EquationEvaluator(),
       _roundTimer = roundTimer ?? RoundTimer(),
       _random = random ?? Random(),
       _saveService = saveService ?? GameSaveService(),
       _targetGenerator =
           targetGenerator ??
           SolvableTargetGenerator(
             validator: validator,
             evaluator: evaluator,
             random: random,
           );

  static const double _epsilon = 0.000001;

  final EquationValidator _validator;
  final EquationEvaluator _evaluator;
  final RoundTimer _roundTimer;
  final Random _random;
  final GameSaveService _saveService;
  final SolvableTargetGenerator _targetGenerator;
  String _selectedDifficultyName = 'Rookie';

  GameState _state = GameState.initial();
  GameConfig _config = const GameConfig(
    defaultTimeLimitSeconds: 60,
    defaultMaxLives: 3,
    targetMin: 101,
    targetMax: 999,
    availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
    defaultOperators: ['+', '-', '*', '/', '^'],
  );

  GameState get state => _state;

  void startGame({
    required DifficultyOption difficulty,
    CalculatorType selectedCalculator = CalculatorType.basic,
  }) {
    _selectedDifficultyName = difficulty.name;
    _config = GameConfig.forDifficulty(difficulty);
    final calculatorType =
        calculatorCatalog[selectedCalculator]?.type ?? CalculatorType.basic;
    final initialMoney = calculatorType == CalculatorType.golden ? 10 : 0;
    final initialLifeBonus = calculatorType == CalculatorType.rose ? 2 : 0;
    final defaultOperators = buildDefaultOperators();
    final generatedTarget = _generateTargetForCurrentConfig(
      unlockedExtraOperators: const [],
      defaultOperators: defaultOperators,
    );
    _state = GameState(
      currentStage: 1,
      target: generatedTarget.target,
      equationTokens: const [],
      availableNumbers: _config.availableNumbers,
      defaultOperators: defaultOperators,
      unlockedExtraOperators: const [],
      availableOperators: buildAvailableOperators(
        defaultOperators: defaultOperators,
        unlockedExtraOperators: const [],
      ),
      pendingBossRewards: const [],
      activePerks: const [],
      ownedPerks: const [],
      shopInventory: const [],
      bonusObjectives: const [],
      activeBonusObjectives: const [],
      remainingLives: _config.defaultMaxLives + initialLifeBonus,
      maxLives: _config.defaultMaxLives + initialLifeBonus,
      money: initialMoney,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 0,
      selectedCalculator: calculatorType,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: _shopRerollCost,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: _config.defaultTimeLimitSeconds,
      remainingTimeSeconds: _config.defaultTimeLimitSeconds,
      phase: GamePhase.initial,
      gameStatus: GameStatus.initial,
      submitResult: SubmitResult.idle,
      errorMessage: null,
      isRoundActive: false,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 0,
      completedBonusObjectiveCount: 0,
      areBossRequirementsMet: false,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: null,
      lastClearedStage: 0,
      lastRemainingTime: 0,
      lastSubmittedEquation: null,
      lastCompletedEquation: null,
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: _bossRequiredCompletedObjectives,
      bossRequirementRerollUsed: false,
      lastUnlockedOperator: null,
      debugSolution: generatedTarget.debugSolution,
    );
    unawaited(
      _saveService.deleteSave(
        calculator: selectedCalculator,
        difficultyName: _selectedDifficultyName,
      ),
    );
    startRound();
  }

  void startRound() {
    final activeBonusObjectives = _generateBonusObjectives();
    final bossRuleState = _buildBossObjectiveState(activeBonusObjectives);
    final timeLimitSeconds = _resolveTimeLimitSeconds();
    _setState(
      _state.copyWith(
        equationTokens: [],
        timeLimitSeconds: timeLimitSeconds,
        remainingTimeSeconds: timeLimitSeconds,
        phase: GamePhase.playing,
        gameStatus: GameStatus.playing,
        submitResult: SubmitResult.idle,
        clearErrorMessage: true,
        isRoundActive: true,
        remainingTwoDigitUsesThisRound: _state.twoDigitUsesPerRound,
        mistakesThisRound: 0,
        operatorsUsedThisRound: 0,
        completedBonusObjectiveCount: 0,
        areBossRequirementsMet: false,
        clearBossRequirementMessage: true,
        bossRequirementFailed: false,
        clearLastRoundReward: true,
        lastClearedStage: 0,
        lastRemainingTime: 0,
        clearLastSubmittedEquation: true,
        clearLastCompletedEquation: true,
        clearFormulaHintOutput: true,
        clearPendingBossRewards: true,
        clearLastUnlockedOperator: true,
        calculatorBonusMoneyThisRound: 0,
        lastLuckyBonus: 0,
        activeBonusObjectives: bossRuleState.objectives,
        bonusObjectives: _buildObjectiveLabels(
          bossRuleState.objectives,
          disabledObjectiveId: bossRuleState.disabledObjectiveId,
        ),
        disabledBossObjectiveId: bossRuleState.disabledObjectiveId,
        effectiveBossObjectiveRequirementCount: bossRuleState.requiredCount,
        bossRequirementRerollUsed: false,
        debugSolution: _state.debugSolution,
      ),
    );

    if (!_config.timerEnabled) {
      return;
    }

    _roundTimer.start(
      initialSeconds: _state.timeLimitSeconds,
      onTick: (remainingSeconds) {
        _setState(_state.copyWith(remainingTimeSeconds: remainingSeconds));
      },
      onTimeout: handleTimeout,
    );
  }

  void resetRound() {
    if (_state.isGameOver) {
      return;
    }
    startRound();
  }

  void openPauseMenu() {
    final phase = _state.phase;
    if (phase != GamePhase.playing &&
        phase != GamePhase.roundCompletion &&
        phase != GamePhase.bossReward &&
        phase != GamePhase.shop &&
        phase != GamePhase.gameOver) {
      return;
    }

    if (phase == GamePhase.paused) {
      return;
    }

    pauseTimer();
    _setState(
      _state.copyWith(
        phase: GamePhase.paused,
        previousPhaseBeforePause: phase,
        clearPauseMessage: true,
      ),
    );
  }

  void resumeGame() {
    if (_state.phase != GamePhase.paused) {
      return;
    }

    final previousPhase = _state.previousPhaseBeforePause ?? GamePhase.playing;
    _setState(
      _state.copyWith(
        phase: previousPhase,
        clearPreviousPhaseBeforePause: true,
        clearPauseMessage: true,
      ),
    );
    resumeTimerIfNeeded();
  }

  Future<void> saveAndQuit() async {
    final restorableState = _state.phase == GamePhase.paused
        ? _state.copyWith(
            phase: _state.previousPhaseBeforePause ?? GamePhase.playing,
            clearPreviousPhaseBeforePause: true,
            clearPauseMessage: true,
          )
        : _state.copyWith(
            clearPreviousPhaseBeforePause: true,
            clearPauseMessage: true,
          );

    _roundTimer.stop();
    await _saveService.saveGame(
      restorableState,
      difficultyName: _selectedDifficultyName,
    );
    _setState(restorableState);
  }

  void quitWithoutSaving() {
    _roundTimer.stop();
    _setState(GameState.initial());
  }

  void pauseTimer() {
    _roundTimer.stop();
  }

  void resumeTimerIfNeeded() {
    if (_state.phase != GamePhase.playing || !_config.timerEnabled) {
      return;
    }

    _roundTimer.start(
      initialSeconds: _state.remainingTimeSeconds,
      onTick: (remainingSeconds) {
        _setState(_state.copyWith(remainingTimeSeconds: remainingSeconds));
      },
      onTimeout: handleTimeout,
    );
  }

  void inputNumber(int number) {
    if (!_state.isRoundActive ||
        _state.isGameOver ||
        _state.phase != GamePhase.playing) {
      return;
    }

    final last = _state.equationTokens.isEmpty
        ? null
        : _state.equationTokens.last;
    if (last?.isNumber == true) {
      if (_state.remainingTwoDigitUsesThisRound <= 0 ||
          last!.value.length >= 2) {
        _setError('Add an operator before entering another digit.');
        return;
      }

      final updatedTokens = List<EquationToken>.from(_state.equationTokens)
        ..removeLast()
        ..add(EquationToken.number('${last.value}$number'));
      _setState(
        _state.copyWith(
          equationTokens: updatedTokens,
          remainingTwoDigitUsesThisRound:
              _state.remainingTwoDigitUsesThisRound - 1,
          formulaHintOutput: _computeFormulaHintOutput(updatedTokens),
          submitResult: SubmitResult.idle,
          clearErrorMessage: true,
        ),
      );
      return;
    }

    if (last?.isRightParenthesis == true) {
      _setError('Add an operator before entering another digit.');
      return;
    }

    _appendToken(EquationToken.number('$number'));
  }

  void inputOperator(String operator) {
    if (!_state.isRoundActive ||
        _state.isGameOver ||
        _state.phase != GamePhase.playing) {
      return;
    }

    if (operator == '()') {
      _inputParenthesis();
      return;
    }

    final normalized = _normalizeOperator(operator);
    final availableSymbols = _state.availableOperatorSymbols;
    if (!availableSymbols.contains(operator) &&
        !availableSymbols.contains(normalized)) {
      _setError('Operator $operator is not available in this round.');
      return;
    }

    final last = _state.equationTokens.isEmpty
        ? null
        : _state.equationTokens.last;
    if (last == null || last.isOperator || last.isLeftParenthesis) {
      _setError('Operator cannot be placed here.');
      return;
    }

    _appendToken(EquationToken.operator(normalized));
  }

  void backspace() {
    if (_state.equationTokens.isEmpty ||
        !_state.isRoundActive ||
        _state.phase != GamePhase.playing) {
      return;
    }

    final updatedTokens = List<EquationToken>.from(_state.equationTokens);
    var remainingTwoDigitUses = _state.remainingTwoDigitUsesThisRound;
    final last = updatedTokens.removeLast();
    if (last.isNumber && last.value.length > 1) {
      updatedTokens.add(EquationToken.number(last.value.substring(0, 1)));
      remainingTwoDigitUses += 1;
    }
    _setState(
      _state.copyWith(
        equationTokens: updatedTokens,
        remainingTwoDigitUsesThisRound: remainingTwoDigitUses,
        formulaHintOutput: _computeFormulaHintOutput(updatedTokens),
        submitResult: SubmitResult.idle,
        clearErrorMessage: true,
      ),
    );
  }

  void clearInput() {
    if (!_state.isRoundActive || _state.phase != GamePhase.playing) {
      return;
    }

    _setState(
      _state.copyWith(
        equationTokens: const [],
        remainingTwoDigitUsesThisRound: _state.twoDigitUsesPerRound,
        clearFormulaHintOutput: true,
        submitResult: SubmitResult.idle,
        clearErrorMessage: true,
      ),
    );
  }

  void submitEquation() {
    if (!_state.isRoundActive ||
        _state.isGameOver ||
        _state.phase != GamePhase.playing) {
      return;
    }

    final validation = _validator.validate(
      _state.equationTokens,
      maxOperandDigits: _state.twoDigitUsesPerRound > 0 ? 2 : 1,
    );
    if (!validation.isValid) {
      _setState(
        _state.copyWith(
          submitResult: SubmitResult.invalid,
          errorMessage: validation.errorMessage,
        ),
      );
      return;
    }

    try {
      final result = _evaluator.evaluate(_state.equationTokens);
      if ((result - _state.target).abs() <= _epsilon) {
        completeRound();
        return;
      }

      loseLife(
        failureStatus: GameStatus.roundFailed,
        message:
            'Result ${_formatNumber(result)} does not match target ${_state.target}.',
        incrementMistake: true,
      );
    } on EquationEvaluationException catch (error) {
      _setState(
        _state.copyWith(
          submitResult: SubmitResult.invalid,
          errorMessage: error.message,
        ),
      );
    }
  }

  void completeRound() {
    if (_state.phase != GamePhase.playing) {
      return;
    }

    _roundTimer.stop();
    final operatorCount = _state.equationTokens
        .where((token) => token.isOperator)
        .length;
    final evaluatedObjectives = _evaluateBonusObjectives(
      objectives: _state.activeBonusObjectives,
      remainingTimeSeconds: _state.remainingTimeSeconds,
      operatorsUsedThisRound: operatorCount,
      mistakesThisRound: _state.mistakesThisRound,
      equationTokens: _state.equationTokens,
      remainingLives: _state.remainingLives,
      maxLives: _state.maxLives,
    );
    final completedBonusObjectiveCount = evaluatedObjectives
        .where((objective) => objective.completed)
        .length;
    final areBossRequirementsMet =
        !_state.isBossStage ||
        completedBonusObjectiveCount >=
            _state.effectiveBossObjectiveRequirementCount;
    final completedObjectives = evaluatedObjectives
        .where((objective) => objective.completed)
        .toList(growable: false);
    final greedyBillyBonus = _hasActivePerk('greedy_billy')
        ? completedObjectives.length
        : 0;
    final bonusObjectiveReward =
        completedObjectives.fold<int>(
          0,
          (sum, objective) => sum + objective.rewardMoney,
        ) +
        greedyBillyBonus;

    if (_state.isBossStage && !areBossRequirementsMet) {
      loseLife(
        failureStatus: GameStatus.roundFailed,
        message: _buildBossRequirementMessage(),
      );
      _setState(
        _state.copyWith(
          activeBonusObjectives: evaluatedObjectives,
          bonusObjectives: _buildObjectiveLabels(
            evaluatedObjectives,
            disabledObjectiveId: _state.disabledBossObjectiveId,
          ),
          operatorsUsedThisRound: operatorCount,
          completedBonusObjectiveCount: completedBonusObjectiveCount,
          areBossRequirementsMet: false,
          bossRequirementMessage: _buildBossRequirementMessage(),
          bossRequirementFailed: true,
        ),
      );
      return;
    }

    final luckyBonus =
        _state.selectedCalculator == CalculatorType.lucky &&
            _random.nextDouble() < _luckyCalcBonusChance
        ? 7
        : 0;
    final reward = _calculateRoundReward(
      currentStage: _state.currentStage,
      remainingTimeSeconds: _state.remainingTimeSeconds,
      bonusObjectiveReward: bonusObjectiveReward,
      completedBonusObjectiveCount: completedBonusObjectiveCount,
      totalObjectiveCount: evaluatedObjectives.length,
      luckyBonus: luckyBonus,
    );
    final totalCalculatorBonus = reward.calculatorBonusReward;
    final roundsClearedCount = _state.roundsClearedCount + 1;
    final shouldHealFromHands =
        _hasActivePerk('healing_hands') && roundsClearedCount % 3 == 0;
    final healedLives = shouldHealFromHands
        ? min(_state.maxLives, _state.remainingLives + 1)
        : _state.remainingLives;
    final pendingBossRewards = _state.isBossStage
        ? generateBossOperatorRewards()
        : const <GameOperator>[];
    _setState(
      _state.copyWith(
        money: _state.money + reward.totalReward,
        remainingLives: healedLives,
        roundsClearedCount: roundsClearedCount,
        calculatorBonusMoneyThisRound: totalCalculatorBonus,
        lastLuckyBonus: luckyBonus,
        phase: GamePhase.roundCompletion,
        gameStatus: GameStatus.roundSuccess,
        submitResult: SubmitResult.success,
        clearErrorMessage: true,
        isRoundActive: false,
        operatorsUsedThisRound: operatorCount,
        activeBonusObjectives: evaluatedObjectives,
        bonusObjectives: _buildObjectiveLabels(
          evaluatedObjectives,
          disabledObjectiveId: _state.disabledBossObjectiveId,
        ),
        completedBonusObjectiveCount: completedBonusObjectiveCount,
        areBossRequirementsMet: areBossRequirementsMet,
        bossRequirementMessage: _state.isBossStage
            ? _buildBossRequirementMessage()
            : null,
        bossRequirementFailed: false,
        lastRoundReward: reward,
        lastClearedStage: _state.currentStage,
        lastRemainingTime: _state.remainingTimeSeconds,
        lastSubmittedEquation: _state.displayInput,
        lastCompletedEquation: _state.displayInput,
        pendingBossRewards: pendingBossRewards,
        clearLastUnlockedOperator: true,
      ),
    );
  }

  List<GameOperator> generateBossOperatorRewards() {
    return buildBossRewardCandidates(
      _state.unlockedExtraOperatorIds,
    ).take(3).toList(growable: false);
  }

  void selectBossOperatorReward(String operatorId) {
    if (_state.phase != GamePhase.bossReward) {
      return;
    }

    final selected = _state.pendingBossRewards.firstWhere(
      (operator) => operator.id == operatorId,
      orElse: () => const GameOperator(
        id: '',
        symbol: '',
        label: '',
        description: '',
        isDefault: false,
        isUnlocked: false,
      ),
    );

    if (selected.id.isEmpty) {
      return;
    }

    final updatedUnlocked = [
      ..._state.unlockedExtraOperators,
      selected.copyWith(isUnlocked: true),
    ];

    _setState(
      _state.copyWith(
        unlockedExtraOperators: updatedUnlocked,
        availableOperators: buildAvailableOperators(
          defaultOperators: _state.defaultOperators,
          unlockedExtraOperators: updatedUnlocked,
        ),
        clearPendingBossRewards: true,
        lastUnlockedOperator: selected.copyWith(isUnlocked: true),
      ),
    );
    openShop();
  }

  void continueFromRoundCompletion() {
    if (_state.phase != GamePhase.roundCompletion) {
      return;
    }

    if (_state.lastClearedStage % 5 == 0) {
      if (_state.hasPendingBossReward) {
        _setState(
          _state.copyWith(
            phase: GamePhase.bossReward,
            gameStatus: GameStatus.roundSuccess,
            isRoundActive: false,
          ),
        );
        unawaited(
          _saveService.saveGame(
            _state,
            difficultyName: _selectedDifficultyName,
          ),
        );
        return;
      }
      _setState(_state.copyWith(lastUnlockedOperator: null));
    }

    openShop();
  }

  void openShop() {
    _roundTimer.stop();
    _setState(
      _state.copyWith(
        phase: GamePhase.shop,
        isRoundActive: false,
        shopInventory: _state.shopInventory.isEmpty
            ? _generateShopInventory()
            : _syncShopInventoryPurchaseState(_state.shopInventory),
        clearPendingBossRewards: true,
        isFirstShopRerollFreeAvailable:
            _state.selectedCalculator == CalculatorType.nebula,
        firstShopRerollUsed: false,
        shopRerollCost: _resolveShopRerollCost(
          firstShopRerollUsed: false,
          isFirstShopRerollFreeAvailable:
              _state.selectedCalculator == CalculatorType.nebula,
        ),
        shopRerollCountThisShop: 0,
      ),
    );
    unawaited(
      _saveService.saveGame(_state, difficultyName: _selectedDifficultyName),
    );
  }

  void startNextRound() {
    if (_state.phase != GamePhase.shop) {
      return;
    }

    final generatedTarget = _generateTargetForCurrentConfig();
    _setState(
      _state.copyWith(
        currentStage: _state.currentStage + 1,
        target: generatedTarget.target,
        equationTokens: const [],
        submitResult: SubmitResult.idle,
        clearErrorMessage: true,
        shopInventory: const [],
        shopRerollCost: _shopRerollCost,
        shopRerollCountThisShop: 0,
        firstShopRerollUsed: false,
        isFirstShopRerollFreeAvailable: false,
        clearLastCompletedEquation: true,
        clearPendingBossRewards: true,
        debugSolution: generatedTarget.debugSolution,
      ),
    );
    startRound();
    unawaited(
      _saveService.saveGame(_state, difficultyName: _selectedDifficultyName),
    );
  }

  void skipShop() {
    startNextRound();
  }

  void nextStage() {
    startNextRound();
  }

  void rerollShopInventory() {
    if (_state.phase != GamePhase.shop) {
      return;
    }

    final rerollCost = _state.shopRerollCost;
    if (_state.money < rerollCost) {
      _setError('Not enough money to reroll the shop.');
      return;
    }

    final previousPerkIds = _state.shopInventory
        .map((item) => item.perk.id)
        .toList(growable: false);
    final purchasedPerkIds = _state.shopInventory
        .where((item) => item.purchased)
        .map((item) => item.perk.id)
        .toSet();
    final rerolledInventory = _generateShopInventory(
      excludedPerkIds: previousPerkIds,
      purchasedPerkIds: purchasedPerkIds,
    );
    final nextFirstShopRerollUsed = true;
    final nextFreeAvailable = false;

    _setState(
      _state.copyWith(
        money: _state.money - rerollCost,
        shopInventory: rerolledInventory,
        isFirstShopRerollFreeAvailable: nextFreeAvailable,
        firstShopRerollUsed: nextFirstShopRerollUsed,
        shopRerollCost: _resolveShopRerollCost(
          firstShopRerollUsed: nextFirstShopRerollUsed,
          isFirstShopRerollFreeAvailable: nextFreeAvailable,
        ),
        shopRerollCountThisShop: _state.shopRerollCountThisShop + 1,
        clearErrorMessage: true,
      ),
    );
    unawaited(
      _saveService.saveGame(_state, difficultyName: _selectedDifficultyName),
    );
  }

  void rerollBossRequirements() {
    if (_state.phase != GamePhase.playing ||
        !_state.isBossStage ||
        !_hasActivePerk('the_manipulator') ||
        _state.money < _bossRequirementRerollCost ||
        _state.bossRequirementRerollUsed) {
      return;
    }

    final rerolledObjectives = _generateBonusObjectives();
    final bossRuleState = _buildBossObjectiveState(rerolledObjectives);
    _setState(
      _state.copyWith(
        money: _state.money - _bossRequirementRerollCost,
        activeBonusObjectives: bossRuleState.objectives,
        bonusObjectives: _buildObjectiveLabels(
          bossRuleState.objectives,
          disabledObjectiveId: bossRuleState.disabledObjectiveId,
        ),
        disabledBossObjectiveId: bossRuleState.disabledObjectiveId,
        effectiveBossObjectiveRequirementCount: bossRuleState.requiredCount,
        bossRequirementRerollUsed: true,
        completedBonusObjectiveCount: 0,
        areBossRequirementsMet: false,
        clearBossRequirementMessage: true,
        bossRequirementFailed: false,
      ),
    );
  }

  void rerollTarget() {
    if (_state.phase != GamePhase.playing ||
        !_hasActivePerk('re_target') ||
        _state.money < _targetRerollCost) {
      return;
    }

    final generatedTarget = _generateTargetForCurrentConfig();
    _setState(
      _state.copyWith(
        money: _state.money - _targetRerollCost,
        target: generatedTarget.target,
        equationTokens: const [],
        remainingTwoDigitUsesThisRound: _state.twoDigitUsesPerRound,
        clearFormulaHintOutput: true,
        submitResult: SubmitResult.idle,
        clearErrorMessage: true,
        debugSolution: generatedTarget.debugSolution,
      ),
    );
  }

  void buyShopItem(String shopItemId) {
    if (_state.phase != GamePhase.shop) {
      return;
    }

    final index = _state.shopInventory.indexWhere(
      (item) => item.id == shopItemId,
    );
    if (index == -1) {
      return;
    }

    final item = _state.shopInventory[index];
    if (item.purchased) {
      _setError('Item already purchased.');
      return;
    }

    if (_state.ownedPerks.length >= _maxOwnedPerks) {
      _setError('You can only own $_maxOwnedPerks perks per run.');
      return;
    }

    if (_state.money < item.perk.price) {
      _setError('Not enough money for ${item.perk.name}.');
      return;
    }

    var nextState = _state.copyWith(
      money: _state.money - item.perk.price,
      shopInventory: _syncShopInventoryPurchaseStateForOwnedPerks(
        List<ShopItem>.from(_state.shopInventory)
          ..[index] = item.copyWith(purchased: true),
        ownedPerks: [..._state.ownedPerks, item.perk],
      ),
      ownedPerks: List<Perk>.from(_state.ownedPerks)..add(item.perk),
      activePerks: _buildActivePerkNames([..._state.ownedPerks, item.perk]),
      clearErrorMessage: true,
    );

    nextState = _applyPerkEffects(nextState, item.perk);

    _setState(nextState);
    unawaited(
      _saveService.saveGame(_state, difficultyName: _selectedDifficultyName),
    );
  }

  void sellOwnedPerk(String perkId) {
    if (_state.phase != GamePhase.shop) {
      return;
    }

    final perkIndex = _state.ownedPerks.indexWhere((perk) => perk.id == perkId);
    if (perkIndex == -1) {
      return;
    }

    final perk = _state.ownedPerks[perkIndex];
    final updatedOwnedPerks = List<Perk>.from(_state.ownedPerks)
      ..removeAt(perkIndex);
    final refundedMoney = _state.money + _sellRefundFor(perk);

    var nextState = _state.copyWith(
      money: refundedMoney,
      ownedPerks: updatedOwnedPerks,
      activePerks: _buildActivePerkNames(updatedOwnedPerks),
      shopInventory: _syncShopInventoryPurchaseStateForOwnedPerks(
        _state.shopInventory,
        ownedPerks: updatedOwnedPerks,
      ),
      clearErrorMessage: true,
    );

    nextState = _removePerkEffects(nextState, perk);

    _setState(nextState);
    unawaited(
      _saveService.saveGame(_state, difficultyName: _selectedDifficultyName),
    );
  }

  void loseLife({
    GameStatus failureStatus = GameStatus.roundFailed,
    String? message,
    bool incrementMistake = false,
  }) {
    final damageAmount = _resolveDamageAmount();
    final nextLives = max(0, _state.remainingLives - damageAmount);
    final nextMistakes = incrementMistake
        ? _state.mistakesThisRound + 1
        : _state.mistakesThisRound;

    if (damageAmount == 0) {
      _roundTimer.stop();
      _setState(
        _state.copyWith(
          phase: GamePhase.playing,
          gameStatus: failureStatus,
          submitResult: SubmitResult.failed,
          errorMessage: message,
          isRoundActive: false,
          mistakesThisRound: nextMistakes,
        ),
      );
      return;
    }

    if (nextLives <= 0) {
      final insuredState = _consumeLifeInsuranceIfAvailable(
        failureStatus: failureStatus,
        message: message,
        mistakesThisRound: nextMistakes,
      );
      if (insuredState != null) {
        _roundTimer.stop();
        _setState(insuredState);
        return;
      }

      _roundTimer.stop();
      _setState(
        _state.copyWith(
          remainingLives: 0,
          phase: GamePhase.gameOver,
          gameStatus: GameStatus.gameOver,
          submitResult: SubmitResult.failed,
          errorMessage: message ?? 'No lives remaining.',
          isRoundActive: false,
          mistakesThisRound: nextMistakes,
        ),
      );
      return;
    }

    _roundTimer.stop();
    _setState(
      _state.copyWith(
        remainingLives: nextLives,
        phase: GamePhase.playing,
        gameStatus: failureStatus,
        submitResult: SubmitResult.failed,
        errorMessage: message,
        isRoundActive: false,
        mistakesThisRound: nextMistakes,
      ),
    );
  }

  void handleTimeout() {
    if (_state.isGameOver ||
        !_state.isRoundActive ||
        _state.phase != GamePhase.playing) {
      return;
    }

    loseLife(
      failureStatus: GameStatus.timeout,
      message: 'Time is up for this round.',
    );
  }

  void disposeTimer() {
    _roundTimer.dispose();
  }

  @override
  void dispose() {
    disposeTimer();
    super.dispose();
  }

  @visibleForTesting
  void tickTimerForTest([int ticks = 1]) {
    _roundTimer.tickForTest(ticks);
  }

  @visibleForTesting
  bool get isTimerRunningForTest => _roundTimer.isRunning;

  Future<GameSaveData?> loadSavedGameData({
    required CalculatorType calculator,
    required String difficultyName,
  }) {
    return _saveService.loadGame(
      calculator: calculator,
      difficultyName: difficultyName,
    );
  }

  Future<bool> hasSavedGame({
    required CalculatorType calculator,
    required String difficultyName,
  }) {
    return _saveService.hasSave(
      calculator: calculator,
      difficultyName: difficultyName,
    );
  }

  Future<void> deleteSavedGame({
    required CalculatorType calculator,
    required String difficultyName,
  }) {
    return _saveService.deleteSave(
      calculator: calculator,
      difficultyName: difficultyName,
    );
  }

  Future<bool> restoreSavedGame({
    required CalculatorType calculator,
    required String difficultyName,
  }) async {
    final saveData = await _saveService.loadGame(
      calculator: calculator,
      difficultyName: difficultyName,
    );
    if (saveData == null) {
      return false;
    }

    _restoreFromSaveData(saveData);
    return true;
  }

  @visibleForTesting
  void setActiveBonusObjectiveForTest(BonusObjective? objective) {
    _setState(
      _state.copyWith(
        activeBonusObjectives: objective == null ? const [] : [objective],
        bonusObjectives: objective == null
            ? const []
            : _buildObjectiveLabels([objective]),
        disabledBossObjectiveId: null,
        effectiveBossObjectiveRequirementCount:
            _bossRequiredCompletedObjectives,
      ),
    );
  }

  @visibleForTesting
  void setActiveBonusObjectivesForTest(List<BonusObjective> objectives) {
    _setState(
      _state.copyWith(
        activeBonusObjectives: objectives,
        bonusObjectives: _buildObjectiveLabels(objectives),
        disabledBossObjectiveId: null,
        effectiveBossObjectiveRequirementCount:
            _bossRequiredCompletedObjectives,
      ),
    );
  }

  @visibleForTesting
  void setMistakesThisRoundForTest(int value) {
    _setState(_state.copyWith(mistakesThisRound: value));
  }

  @visibleForTesting
  void setTargetForTest(int value) {
    _setState(_state.copyWith(target: value));
  }

  @visibleForTesting
  void setCurrentStageForTest(int value) {
    _setState(_state.copyWith(currentStage: value));
  }

  @visibleForTesting
  void setMoneyForTest(int value) {
    _setState(_state.copyWith(money: value));
  }

  @visibleForTesting
  void setRemainingLivesForTest(int value) {
    _setState(_state.copyWith(remainingLives: value));
  }

  @visibleForTesting
  void setUnlockedExtraOperatorsForTest(List<String> operatorIds) {
    final unlockedExtras = buildUnlockedExtraOperators(operatorIds);
    _setState(
      _state.copyWith(
        unlockedExtraOperators: unlockedExtras,
        availableOperators: buildAvailableOperators(
          defaultOperators: _state.defaultOperators,
          unlockedExtraOperators: unlockedExtras,
        ),
      ),
    );
  }

  @visibleForTesting
  void setOwnedPerksForTest(List<Perk> perks) {
    _setState(
      _state.copyWith(
        ownedPerks: perks,
        activePerks: _buildActivePerkNames(perks),
      ),
    );
  }

  @visibleForTesting
  void grantPerkForTest(Perk perk) {
    var nextState = _state.copyWith(
      ownedPerks: List<Perk>.from(_state.ownedPerks)..add(perk),
      activePerks: _buildActivePerkNames([..._state.ownedPerks, perk]),
    );

    nextState = _applyPerkEffects(nextState, perk);

    _setState(nextState);
  }

  void _appendToken(EquationToken token) {
    final updatedTokens = List<EquationToken>.from(_state.equationTokens)
      ..add(token);
    _setState(
      _state.copyWith(
        equationTokens: updatedTokens,
        formulaHintOutput: _computeFormulaHintOutput(updatedTokens),
        submitResult: SubmitResult.idle,
        clearErrorMessage: true,
      ),
    );
  }

  void _inputParenthesis() {
    final openCount = _state.equationTokens
        .where((token) => token.isLeftParenthesis)
        .length;
    final closeCount = _state.equationTokens
        .where((token) => token.isRightParenthesis)
        .length;
    final last = _state.equationTokens.isEmpty
        ? null
        : _state.equationTokens.last;

    if (last == null || last.isOperator || last.isLeftParenthesis) {
      _appendToken(const EquationToken.leftParenthesis());
      return;
    }

    if (openCount > closeCount && (last.isNumber || last.isRightParenthesis)) {
      _appendToken(const EquationToken.rightParenthesis());
      return;
    }

    _setError('Parenthesis cannot be placed here.');
  }

  String _normalizeOperator(String operator) {
    return switch (operator) {
      'X' => '*',
      '÷' => '/',
      _ => operator,
    };
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  void _setError(String message) {
    _setState(
      _state.copyWith(
        submitResult: SubmitResult.invalid,
        errorMessage: message,
      ),
    );
  }

  void _setState(GameState nextState) {
    _state = nextState;
    notifyListeners();
  }

  void _restoreFromSaveData(GameSaveData saveData) {
    _roundTimer.stop();
    _selectedDifficultyName = saveData.selectedDifficultyName;
    final ownedPerks = perkCatalog
        .where((perk) => saveData.ownedPerkIds.contains(perk.id))
        .toList(growable: false);
    final shopInventory = saveData.shopInventory
        .map((item) {
          final perk = perkCatalog.firstWhere(
            (candidate) => candidate.id == item.perkId,
            orElse: () => perkCatalog.first,
          );
          return ShopItem(id: item.id, perk: perk, purchased: item.purchased);
        })
        .toList(growable: false);
    final activeObjectives = saveData.activeBonusObjectives
        .map((objective) => objective.toBonusObjective())
        .toList(growable: false);

    _state = GameState(
      currentStage: saveData.currentStage,
      target: saveData.target,
      equationTokens: _saveService.restoreTokens(saveData.currentInputTokens),
      availableNumbers: saveData.availableNumbers,
      defaultOperators: buildDefaultOperators(),
      unlockedExtraOperators: buildUnlockedExtraOperators(
        saveData.unlockedExtraOperatorIds,
      ),
      availableOperators: buildAvailableOperators(
        defaultOperators: buildDefaultOperators(),
        unlockedExtraOperators: buildUnlockedExtraOperators(
          saveData.unlockedExtraOperatorIds,
        ),
      ),
      pendingBossRewards: const [],
      activePerks: ownedPerks
          .where((perk) => !perk.isConsumed)
          .map((perk) => perk.name)
          .toList(growable: false),
      ownedPerks: ownedPerks,
      shopInventory: shopInventory,
      bonusObjectives: saveData.bonusObjectives,
      activeBonusObjectives: activeObjectives,
      remainingLives: saveData.currentLives,
      maxLives: saveData.maxLives,
      money: saveData.money,
      extraTimeLimitBonus: saveData.extraTimeLimitBonus,
      twoDigitUsesPerRound: saveData.twoDigitUsesPerRound,
      remainingTwoDigitUsesThisRound: saveData.remainingTwoDigitUsesThisRound,
      roundsClearedCount: saveData.clearedRounds,
      selectedCalculator: saveData.selectedCalculator,
      isFirstShopRerollFreeAvailable:
          saveData.gamePhase == GamePhase.shop &&
          saveData.selectedCalculator == CalculatorType.nebula &&
          !saveData.firstShopRerollUsed,
      firstShopRerollUsed: saveData.firstShopRerollUsed,
      shopRerollCost: saveData.shopRerollCost,
      shopRerollCountThisShop: saveData.shopRerollCountThisShop,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: saveData.timeLimitSeconds,
      remainingTimeSeconds: saveData.remainingTimeSeconds,
      phase: saveData.gamePhase,
      previousPhaseBeforePause: null,
      pauseMessage: null,
      gameStatus: switch (saveData.gamePhase) {
        GamePhase.playing => GameStatus.playing,
        GamePhase.paused => GameStatus.playing,
        GamePhase.bossReward => GameStatus.roundSuccess,
        GamePhase.shop => GameStatus.roundSuccess,
        GamePhase.roundCompletion => GameStatus.roundSuccess,
        GamePhase.gameOver => GameStatus.gameOver,
        GamePhase.initial => GameStatus.initial,
      },
      submitResult: switch (saveData.gamePhase) {
        GamePhase.roundCompletion => SubmitResult.success,
        GamePhase.gameOver => SubmitResult.failed,
        _ => SubmitResult.idle,
      },
      errorMessage: null,
      isRoundActive: saveData.gamePhase == GamePhase.playing,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 0,
      completedBonusObjectiveCount: activeObjectives
          .where((objective) => objective.completed)
          .length,
      areBossRequirementsMet: !saveData.isBossStage,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: null,
      lastClearedStage: saveData.currentStage,
      lastRemainingTime: saveData.remainingTimeSeconds,
      lastSubmittedEquation: null,
      lastCompletedEquation: null,
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: _bossRequiredCompletedObjectives,
      bossRequirementRerollUsed: false,
      lastUnlockedOperator: null,
      debugSolution: null,
    );
    notifyListeners();

    resumeTimerIfNeeded();
  }

  RoundReward _calculateRoundReward({
    required int currentStage,
    required int remainingTimeSeconds,
    required int bonusObjectiveReward,
    required int completedBonusObjectiveCount,
    required int totalObjectiveCount,
    required int luckyBonus,
  }) {
    if (_state.isBossStage) {
      return const RoundReward(
        baseReward: _bossRoundBaseReward,
        timeBonus: 0,
        stageBonus: 0,
        bonusObjectiveReward: 0,
        calculatorBonusReward: 0,
        multiplier: 1,
      );
    }

    const baseReward = 3;
    final timeBonus = remainingTimeSeconds ~/ 15;
    final stageBonus = currentStage ~/ 5;
    final calculatorBonusReward =
        _state.selectedCalculator == CalculatorType.nebula &&
            totalObjectiveCount == _bonusObjectivesPerRound &&
            completedBonusObjectiveCount == _bonusObjectivesPerRound
        ? 1
        : 0;
    final multiplier = _hasActivePerk('double_jeopardy') ? 2 : 1;
    return RoundReward(
      baseReward: baseReward,
      timeBonus: timeBonus,
      stageBonus: stageBonus,
      bonusObjectiveReward: bonusObjectiveReward,
      calculatorBonusReward: calculatorBonusReward + luckyBonus,
      multiplier: multiplier,
    );
  }

  GeneratedTarget _generateTargetForCurrentConfig({
    List<GameOperator>? unlockedExtraOperators,
    List<GameOperator>? defaultOperators,
  }) {
    final defaults = defaultOperators ?? _state.defaultOperators;
    final unlockedExtras =
        unlockedExtraOperators ?? _state.unlockedExtraOperators;
    return _targetGenerator.generate(
      availableNumbers: _config.availableNumbers,
      availableOperators: List.unmodifiable([
        ...defaults.map((operator) => operator.symbol),
        ...unlockedExtras.map((operator) => operator.symbol),
      ]),
      minTarget: _config.targetMin,
      maxTarget: _state.currentStage < 5
          ? _earlyRoundTargetMaxExclusive - 1
          : _config.targetMax,
    );
  }

  List<ShopItem> _generateShopInventory({
    List<String> excludedPerkIds = const [],
    Set<String> purchasedPerkIds = const {},
  }) {
    final availablePerks = List<Perk>.from(perkCatalog);
    final preferredPerks = availablePerks
        .where((perk) => !excludedPerkIds.contains(perk.id))
        .toList(growable: false);
    final fallbackPerks = availablePerks
        .where((perk) => excludedPerkIds.contains(perk.id))
        .toList(growable: false);

    final selectedPerks = <Perk>[..._pickShopPerks(preferredPerks, 3)];
    if (selectedPerks.length < 3) {
      selectedPerks.addAll(
        _pickShopPerks(fallbackPerks, 3 - selectedPerks.length),
      );
    }

    return selectedPerks
        .map(
          (perk) => ShopItem(
            id: 'shop_${_state.currentStage}_${perk.id}',
            perk: perk,
            purchased:
                purchasedPerkIds.contains(perk.id) ||
                _state.ownedPerks.any((ownedPerk) => ownedPerk.id == perk.id),
          ),
        )
        .toList(growable: false);
  }

  GameState _applyPerkEffects(GameState state, Perk perk) {
    switch (perk.type) {
      case PerkType.theTwin:
        return state.copyWith(
          twoDigitUsesPerRound: state.twoDigitUsesPerRound + 1,
          remainingTwoDigitUsesThisRound: state.remainingTwoDigitUsesThisRound,
        );
      case PerkType.healthyDiet:
        return state.copyWith(
          maxLives: state.maxLives + 1,
          remainingLives: state.remainingLives + 1,
        );
      case PerkType.ruleBreaker:
      case PerkType.greedyBilly:
      case PerkType.doubleJeopardy:
      case PerkType.healingHands:
      case PerkType.enlightenedSight:
      case PerkType.lifeInsurance:
      case PerkType.injuryTime:
      case PerkType.holyShield:
      case PerkType.theManipulator:
      case PerkType.reTarget:
        return state;
    }
  }

  GameState _removePerkEffects(GameState state, Perk perk) {
    switch (perk.type) {
      case PerkType.theTwin:
        final nextUses = max(0, state.twoDigitUsesPerRound - 1);
        return state.copyWith(
          twoDigitUsesPerRound: nextUses,
          remainingTwoDigitUsesThisRound: min(
            state.remainingTwoDigitUsesThisRound,
            nextUses,
          ),
        );
      case PerkType.healthyDiet:
        final nextMaxLives = max(0, state.maxLives - 1);
        return state.copyWith(
          maxLives: nextMaxLives,
          remainingLives: min(state.remainingLives, nextMaxLives),
        );
      case PerkType.ruleBreaker:
      case PerkType.greedyBilly:
      case PerkType.doubleJeopardy:
      case PerkType.healingHands:
      case PerkType.enlightenedSight:
      case PerkType.lifeInsurance:
      case PerkType.injuryTime:
      case PerkType.holyShield:
      case PerkType.theManipulator:
      case PerkType.reTarget:
        return state;
    }
  }

  List<String> _buildActivePerkNames(List<Perk> perks) {
    return perks
        .where((perk) => !perk.isConsumed)
        .map((perk) => perk.name)
        .toList(growable: false);
  }

  List<ShopItem> _syncShopInventoryPurchaseState(List<ShopItem> inventory) {
    return _syncShopInventoryPurchaseStateForOwnedPerks(
      inventory,
      ownedPerks: _state.ownedPerks,
    );
  }

  List<ShopItem> _syncShopInventoryPurchaseStateForOwnedPerks(
    List<ShopItem> inventory, {
    required List<Perk> ownedPerks,
  }) {
    final ownedPerkIds = ownedPerks.map((perk) => perk.id).toSet();
    return inventory
        .map(
          (item) =>
              item.copyWith(purchased: ownedPerkIds.contains(item.perk.id)),
        )
        .toList(growable: false);
  }

  int _sellRefundFor(Perk perk) {
    return max(1, (perk.price * _shopSellRefundRate).round());
  }

  int _resolveTimeLimitSeconds() {
    final calculatorTimeBonus = switch (_state.selectedCalculator) {
      CalculatorType.sea => _state.isBossStage ? 20 : 30,
      _ => 0,
    };
    final injuryTimeBonus = _hasActivePerk('injury_time')
        ? (_state.isBossStage ? 10 : 15)
        : 0;
    return _config.defaultTimeLimitSeconds +
        calculatorTimeBonus +
        _state.extraTimeLimitBonus +
        injuryTimeBonus;
  }

  List<BonusObjective> _generateBonusObjectives() {
    if (bonusObjectiveCatalog.isEmpty) {
      return const [];
    }

    final shuffled = List<BonusObjective>.from(bonusObjectiveCatalog)
      ..shuffle(_random);
    final count = shuffled.length < _bonusObjectivesPerRound
        ? shuffled.length
        : _bonusObjectivesPerRound;
    return shuffled.take(count).toList(growable: false);
  }

  List<BonusObjective> _evaluateBonusObjectives({
    required List<BonusObjective> objectives,
    required int remainingTimeSeconds,
    required int operatorsUsedThisRound,
    required int mistakesThisRound,
    required List<EquationToken> equationTokens,
    required int remainingLives,
    required int maxLives,
  }) {
    return objectives
        .map((objective) {
          final completed = switch (objective.type) {
            BonusObjectiveType.finishWithTimeRemaining =>
              remainingTimeSeconds >= 20,
            BonusObjectiveType.useExactOperatorCount =>
              operatorsUsedThisRound == 3,
            BonusObjectiveType.noMistake => mistakesThisRound == 0,
            BonusObjectiveType.shortFormula =>
              equationTokens.where((token) => token.isNumber).length <= 4,
            BonusObjectiveType.riskySolve => (maxLives - remainingLives) <= 1,
            BonusObjectiveType.powerUser => equationTokens.any(
              (token) => token.isOperator && token.value == '^',
            ),
            BonusObjectiveType.noDivision => equationTokens.every(
              (token) => !(token.isOperator && token.value == '/'),
            ),
          };
          return objective.copyWith(completed: completed);
        })
        .toList(growable: false);
  }

  bool _hasActivePerk(String perkId) {
    return _state.ownedPerks.any(
      (perk) => perk.id == perkId && !perk.isConsumed,
    );
  }

  int _resolveDamageAmount() {
    if (_hasActivePerk('holy_shield') &&
        _random.nextDouble() < _holyShieldAvoidChance) {
      return 0;
    }
    var damageAmount = 1;
    if (_hasActivePerk('double_jeopardy')) {
      damageAmount *= 2;
    }
    if (_state.selectedCalculator == CalculatorType.rose &&
        _state.isBossStage) {
      damageAmount *= 2;
    }
    return damageAmount;
  }

  int _resolveShopRerollCost({
    bool? firstShopRerollUsed,
    bool? isFirstShopRerollFreeAvailable,
  }) {
    final hasFreeReroll =
        isFirstShopRerollFreeAvailable ?? _state.isFirstShopRerollFreeAvailable;
    final hasUsedFreeReroll = firstShopRerollUsed ?? _state.firstShopRerollUsed;
    if (_state.selectedCalculator == CalculatorType.nebula &&
        hasFreeReroll &&
        !hasUsedFreeReroll) {
      return 0;
    }
    return _shopRerollCost;
  }

  List<Perk> _pickShopPerks(List<Perk> source, int count) {
    if (source.isEmpty || count <= 0) {
      return const [];
    }
    final shuffled = List<Perk>.from(source)..shuffle(_random);
    return shuffled.take(min(count, shuffled.length)).toList(growable: false);
  }

  GameState? _consumeLifeInsuranceIfAvailable({
    required GameStatus failureStatus,
    required String? message,
    required int mistakesThisRound,
  }) {
    final insuranceIndex = _state.ownedPerks.indexWhere(
      (perk) => perk.id == 'life_insurance' && !perk.isConsumed,
    );
    if (insuranceIndex == -1) {
      return null;
    }

    final updatedPerks = List<Perk>.from(_state.ownedPerks);
    updatedPerks[insuranceIndex] = updatedPerks[insuranceIndex].copyWith(
      isConsumed: true,
    );
    return _state.copyWith(
      ownedPerks: updatedPerks,
      activePerks: updatedPerks
          .where((perk) => !perk.isConsumed)
          .map((perk) => perk.name)
          .toList(growable: false),
      remainingLives: 1,
      phase: GamePhase.playing,
      gameStatus: failureStatus,
      submitResult: SubmitResult.failed,
      errorMessage: message,
      isRoundActive: false,
      mistakesThisRound: mistakesThisRound,
    );
  }

  List<String> _buildObjectiveLabels(
    List<BonusObjective> objectives, {
    String? disabledObjectiveId,
  }) {
    return objectives
        .map((objective) {
          final disabledTag = objective.id == disabledObjectiveId
              ? '\nDisabled by Rule Breaker'
              : '';
          final rewardLine = _state.isBossStage
              ? ''
              : '\n+\$${objective.rewardMoney}';
          return '${objective.title}\n${objective.description}$disabledTag$rewardLine';
        })
        .toList(growable: false);
  }

  ({
    List<BonusObjective> objectives,
    String? disabledObjectiveId,
    int requiredCount,
  })
  _buildBossObjectiveState(List<BonusObjective> objectives) {
    if (!_state.isBossStage ||
        !_hasActivePerk('rule_breaker') ||
        objectives.isEmpty) {
      return (
        objectives: objectives,
        disabledObjectiveId: null,
        requiredCount: _bossRequiredCompletedObjectives,
      );
    }

    final disabledObjective = objectives[_random.nextInt(objectives.length)];
    return (
      objectives: objectives,
      disabledObjectiveId: disabledObjective.id,
      requiredCount: max(0, _bossRequiredCompletedObjectives - 1),
    );
  }

  String _buildBossRequirementMessage() {
    if (!_state.isBossStage) {
      return 'Boss Requirement: Complete bonus objectives';
    }
    final disabledText = _state.disabledBossObjectiveId == null
        ? ''
        : ' (1 disabled by Rule Breaker)';
    return 'Boss Requirement: Complete '
        '${_state.effectiveBossObjectiveRequirementCount}/'
        '${_state.activeBonusObjectives.length} objectives$disabledText';
  }

  String? _computeFormulaHintOutput(List<EquationToken> tokens) {
    if (!_hasActivePerk('enlightened_sight') || tokens.isEmpty) {
      return null;
    }

    final last = tokens.last;
    if (!last.isNumber && !last.isRightParenthesis) {
      return null;
    }

    final openCount = tokens.where((token) => token.isLeftParenthesis).length;
    final closeCount = tokens.where((token) => token.isRightParenthesis).length;
    if (openCount != closeCount || !tokens.any((token) => token.isOperator)) {
      return null;
    }

    final validation = _validator.validate(
      tokens,
      maxOperandDigits: _state.twoDigitUsesPerRound > 0 ? 2 : 1,
    );
    if (!validation.isValid) {
      return null;
    }

    try {
      final value = _evaluator.evaluate(tokens);
      return _formatNumber(value);
    } on EquationEvaluationException {
      return null;
    }
  }
}
