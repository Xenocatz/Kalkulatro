import '../math/equation_token.dart';
import '../config/operator_catalog.dart';
import 'bonus_objective.dart';
import 'calculator_profile.dart';
import 'game_operator.dart';
import 'game_status.dart';
import 'perk.dart';
import 'round_reward.dart';

class GameState {
  GameState({
    required this.currentStage,
    required this.target,
    required this.equationTokens,
    required this.availableNumbers,
    required List<dynamic> defaultOperators,
    required List<dynamic> unlockedExtraOperators,
    required List<dynamic> availableOperators,
    List<dynamic> pendingBossRewards = const [],
    required this.activePerks,
    required this.ownedPerks,
    required this.shopInventory,
    required this.bonusObjectives,
    required this.activeBonusObjectives,
    required this.remainingLives,
    required this.maxLives,
    required this.money,
    required this.extraTimeLimitBonus,
    required this.twoDigitUsesPerRound,
    required this.remainingTwoDigitUsesThisRound,
    required this.roundsClearedCount,
    required this.selectedCalculator,
    required this.isFirstShopRerollFreeAvailable,
    required this.firstShopRerollUsed,
    required this.shopRerollCost,
    required this.shopRerollCountThisShop,
    required this.calculatorBonusMoneyThisRound,
    required this.lastLuckyBonus,
    required this.timeLimitSeconds,
    required this.remainingTimeSeconds,
    required this.phase,
    this.previousPhaseBeforePause,
    this.pauseMessage,
    required this.gameStatus,
    required this.submitResult,
    required this.errorMessage,
    required this.isRoundActive,
    required this.mistakesThisRound,
    required this.operatorsUsedThisRound,
    required this.completedBonusObjectiveCount,
    required this.areBossRequirementsMet,
    required this.bossRequirementMessage,
    required this.bossRequirementFailed,
    required this.lastRoundReward,
    required this.lastClearedStage,
    required this.lastRemainingTime,
    required this.lastSubmittedEquation,
    required this.lastCompletedEquation,
    required this.formulaHintOutput,
    required this.disabledBossObjectiveId,
    required this.effectiveBossObjectiveRequirementCount,
    required this.bossRequirementRerollUsed,
    this.lastUnlockedOperator,
    required this.debugSolution,
  }) : defaultOperators = _normalizeOperators(defaultOperators),
       unlockedExtraOperators = _normalizeOperators(unlockedExtraOperators),
       availableOperators = _normalizeOperators(availableOperators),
       pendingBossRewards = _normalizeOperators(pendingBossRewards);

  factory GameState.initial() {
    return GameState(
      currentStage: 1,
      target: 101,
      equationTokens: [],
      availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: [],
      unlockedExtraOperators: [],
      availableOperators: [],
      pendingBossRewards: [],
      activePerks: [],
      ownedPerks: [],
      shopInventory: [],
      bonusObjectives: [],
      activeBonusObjectives: [],
      remainingLives: 3,
      maxLives: 3,
      money: 0,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 0,
      selectedCalculator: CalculatorType.basic,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: 60,
      remainingTimeSeconds: 60,
      phase: GamePhase.initial,
      previousPhaseBeforePause: null,
      pauseMessage: null,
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
      effectiveBossObjectiveRequirementCount: 3,
      bossRequirementRerollUsed: false,
      lastUnlockedOperator: null,
      debugSolution: null,
    );
  }

  final int currentStage;
  final int target;
  final List<EquationToken> equationTokens;
  final List<int> availableNumbers;
  final List<GameOperator> defaultOperators;
  final List<GameOperator> unlockedExtraOperators;
  final List<GameOperator> availableOperators;
  final List<GameOperator> pendingBossRewards;
  final List<String> activePerks;
  final List<Perk> ownedPerks;
  final List<ShopItem> shopInventory;
  final List<String> bonusObjectives;
  final List<BonusObjective> activeBonusObjectives;
  final int remainingLives;
  final int maxLives;
  final int money;
  final int extraTimeLimitBonus;
  final int twoDigitUsesPerRound;
  final int remainingTwoDigitUsesThisRound;
  final int roundsClearedCount;
  final CalculatorType selectedCalculator;
  final bool isFirstShopRerollFreeAvailable;
  final bool firstShopRerollUsed;
  final int shopRerollCost;
  final int shopRerollCountThisShop;
  final int calculatorBonusMoneyThisRound;
  final int lastLuckyBonus;
  final int timeLimitSeconds;
  final int remainingTimeSeconds;
  final GamePhase phase;
  final GamePhase? previousPhaseBeforePause;
  final String? pauseMessage;
  final GameStatus gameStatus;
  final SubmitResult submitResult;
  final String? errorMessage;
  final bool isRoundActive;
  final int mistakesThisRound;
  final int operatorsUsedThisRound;
  final int completedBonusObjectiveCount;
  final bool areBossRequirementsMet;
  final String? bossRequirementMessage;
  final bool bossRequirementFailed;
  final RoundReward? lastRoundReward;
  final int lastClearedStage;
  final int lastRemainingTime;
  final String? lastSubmittedEquation;
  final String? lastCompletedEquation;
  final String? formulaHintOutput;
  final String? disabledBossObjectiveId;
  final int effectiveBossObjectiveRequirementCount;
  final bool bossRequirementRerollUsed;
  final GameOperator? lastUnlockedOperator;
  final String? debugSolution;

  String get currentInput => equationTokens.map((token) => token.value).join();
  String get displayInput => equationTokens
      .map(
        (token) => switch (token.value) {
          '*' => 'X',
          '/' => '÷',
          _ => token.value,
        },
      )
      .join();
  bool get isGameOver => phase == GamePhase.gameOver;
  bool get isPaused => phase == GamePhase.paused;
  bool get isWin => phase == GamePhase.roundCompletion;
  bool get isBossStage => currentStage % 5 == 0;
  bool get hasPendingBossReward => pendingBossRewards.isNotEmpty;
  List<String> get availableOperatorSymbols => availableOperators
      .map((operator) => operator.symbol)
      .toList(growable: false);
  List<String> get unlockedExtraOperatorIds => unlockedExtraOperators
      .map((operator) => operator.id)
      .toList(growable: false);

  GameState copyWith({
    int? currentStage,
    int? target,
    List<EquationToken>? equationTokens,
    List<int>? availableNumbers,
    List<dynamic>? defaultOperators,
    List<dynamic>? unlockedExtraOperators,
    List<dynamic>? availableOperators,
    List<dynamic>? pendingBossRewards,
    bool clearPendingBossRewards = false,
    List<String>? activePerks,
    List<Perk>? ownedPerks,
    List<ShopItem>? shopInventory,
    List<String>? bonusObjectives,
    List<BonusObjective>? activeBonusObjectives,
    int? remainingLives,
    int? maxLives,
    int? money,
    int? extraTimeLimitBonus,
    int? twoDigitUsesPerRound,
    int? remainingTwoDigitUsesThisRound,
    int? roundsClearedCount,
    CalculatorType? selectedCalculator,
    bool? isFirstShopRerollFreeAvailable,
    bool? firstShopRerollUsed,
    int? shopRerollCost,
    int? shopRerollCountThisShop,
    int? calculatorBonusMoneyThisRound,
    int? lastLuckyBonus,
    int? timeLimitSeconds,
    int? remainingTimeSeconds,
    GamePhase? phase,
    GamePhase? previousPhaseBeforePause,
    bool clearPreviousPhaseBeforePause = false,
    String? pauseMessage,
    bool clearPauseMessage = false,
    GameStatus? gameStatus,
    SubmitResult? submitResult,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? isRoundActive,
    int? mistakesThisRound,
    int? operatorsUsedThisRound,
    int? completedBonusObjectiveCount,
    bool? areBossRequirementsMet,
    String? bossRequirementMessage,
    bool clearBossRequirementMessage = false,
    bool? bossRequirementFailed,
    RoundReward? lastRoundReward,
    bool clearLastRoundReward = false,
    int? lastClearedStage,
    int? lastRemainingTime,
    String? lastSubmittedEquation,
    bool clearLastSubmittedEquation = false,
    String? lastCompletedEquation,
    bool clearLastCompletedEquation = false,
    String? formulaHintOutput,
    bool clearFormulaHintOutput = false,
    String? disabledBossObjectiveId,
    bool clearDisabledBossObjectiveId = false,
    int? effectiveBossObjectiveRequirementCount,
    bool? bossRequirementRerollUsed,
    GameOperator? lastUnlockedOperator,
    bool clearLastUnlockedOperator = false,
    String? debugSolution,
    bool clearDebugSolution = false,
  }) {
    return GameState(
      currentStage: currentStage ?? this.currentStage,
      target: target ?? this.target,
      equationTokens: equationTokens ?? this.equationTokens,
      availableNumbers: availableNumbers ?? this.availableNumbers,
      defaultOperators: defaultOperators ?? this.defaultOperators,
      unlockedExtraOperators:
          unlockedExtraOperators ?? this.unlockedExtraOperators,
      availableOperators: availableOperators ?? this.availableOperators,
      pendingBossRewards: clearPendingBossRewards
          ? const []
          : pendingBossRewards ?? this.pendingBossRewards,
      activePerks: activePerks ?? this.activePerks,
      ownedPerks: ownedPerks ?? this.ownedPerks,
      shopInventory: shopInventory ?? this.shopInventory,
      bonusObjectives: bonusObjectives ?? this.bonusObjectives,
      activeBonusObjectives:
          activeBonusObjectives ?? this.activeBonusObjectives,
      remainingLives: remainingLives ?? this.remainingLives,
      maxLives: maxLives ?? this.maxLives,
      money: money ?? this.money,
      extraTimeLimitBonus: extraTimeLimitBonus ?? this.extraTimeLimitBonus,
      twoDigitUsesPerRound: twoDigitUsesPerRound ?? this.twoDigitUsesPerRound,
      remainingTwoDigitUsesThisRound:
          remainingTwoDigitUsesThisRound ?? this.remainingTwoDigitUsesThisRound,
      roundsClearedCount: roundsClearedCount ?? this.roundsClearedCount,
      selectedCalculator: selectedCalculator ?? this.selectedCalculator,
      isFirstShopRerollFreeAvailable:
          isFirstShopRerollFreeAvailable ?? this.isFirstShopRerollFreeAvailable,
      firstShopRerollUsed: firstShopRerollUsed ?? this.firstShopRerollUsed,
      shopRerollCost: shopRerollCost ?? this.shopRerollCost,
      shopRerollCountThisShop:
          shopRerollCountThisShop ?? this.shopRerollCountThisShop,
      calculatorBonusMoneyThisRound:
          calculatorBonusMoneyThisRound ?? this.calculatorBonusMoneyThisRound,
      lastLuckyBonus: lastLuckyBonus ?? this.lastLuckyBonus,
      timeLimitSeconds: timeLimitSeconds ?? this.timeLimitSeconds,
      remainingTimeSeconds: remainingTimeSeconds ?? this.remainingTimeSeconds,
      phase: phase ?? this.phase,
      previousPhaseBeforePause: clearPreviousPhaseBeforePause
          ? null
          : (previousPhaseBeforePause ?? this.previousPhaseBeforePause),
      pauseMessage: clearPauseMessage
          ? null
          : (pauseMessage ?? this.pauseMessage),
      gameStatus: gameStatus ?? this.gameStatus,
      submitResult: submitResult ?? this.submitResult,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      isRoundActive: isRoundActive ?? this.isRoundActive,
      mistakesThisRound: mistakesThisRound ?? this.mistakesThisRound,
      operatorsUsedThisRound:
          operatorsUsedThisRound ?? this.operatorsUsedThisRound,
      completedBonusObjectiveCount:
          completedBonusObjectiveCount ?? this.completedBonusObjectiveCount,
      areBossRequirementsMet:
          areBossRequirementsMet ?? this.areBossRequirementsMet,
      bossRequirementMessage: clearBossRequirementMessage
          ? null
          : (bossRequirementMessage ?? this.bossRequirementMessage),
      bossRequirementFailed:
          bossRequirementFailed ?? this.bossRequirementFailed,
      lastRoundReward: clearLastRoundReward
          ? null
          : (lastRoundReward ?? this.lastRoundReward),
      lastClearedStage: lastClearedStage ?? this.lastClearedStage,
      lastRemainingTime: lastRemainingTime ?? this.lastRemainingTime,
      lastSubmittedEquation: clearLastSubmittedEquation
          ? null
          : (lastSubmittedEquation ?? this.lastSubmittedEquation),
      lastCompletedEquation: clearLastCompletedEquation
          ? null
          : (lastCompletedEquation ?? this.lastCompletedEquation),
      formulaHintOutput: clearFormulaHintOutput
          ? null
          : (formulaHintOutput ?? this.formulaHintOutput),
      disabledBossObjectiveId: clearDisabledBossObjectiveId
          ? null
          : (disabledBossObjectiveId ?? this.disabledBossObjectiveId),
      effectiveBossObjectiveRequirementCount:
          effectiveBossObjectiveRequirementCount ??
          this.effectiveBossObjectiveRequirementCount,
      bossRequirementRerollUsed:
          bossRequirementRerollUsed ?? this.bossRequirementRerollUsed,
      lastUnlockedOperator: clearLastUnlockedOperator
          ? null
          : (lastUnlockedOperator ?? this.lastUnlockedOperator),
      debugSolution: clearDebugSolution
          ? null
          : (debugSolution ?? this.debugSolution),
    );
  }

  static List<GameOperator> _normalizeOperators(List<dynamic> operators) {
    return operators
        .map((operator) {
          if (operator is GameOperator) {
            return operator;
          }
          if (operator is String) {
            return findOperatorBySymbol(operator) ??
                findOperatorById(operator) ??
                GameOperator(
                  id: operator,
                  symbol: operator,
                  label: operator,
                  description: '',
                  isDefault: false,
                  isUnlocked: true,
                );
          }
          throw ArgumentError.value(operator, 'operators');
        })
        .toList(growable: false);
  }
}
