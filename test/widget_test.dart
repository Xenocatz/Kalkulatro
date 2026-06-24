import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kalkulatro/core/game/bonus_objective.dart';
import 'package:kalkulatro/core/game/calculator_profile.dart';
import 'package:kalkulatro/core/game/game_state.dart';
import 'package:kalkulatro/core/game/perk.dart';
import 'package:kalkulatro/core/game/game_status.dart';
import 'package:kalkulatro/core/game/round_reward.dart';
import 'package:kalkulatro/core/save/game_save_data.dart';
import 'package:kalkulatro/data/game_data.dart';
import 'package:kalkulatro/main.dart';
import 'package:kalkulatro/models/game_models.dart';
import 'package:kalkulatro/screens/game_screen.dart';
import 'package:kalkulatro/screens/shop_screen.dart';
import 'package:kalkulatro/widgets/game_widgets.dart';
import 'package:kalkulatro/widgets/menu_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _noop() {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('new game popup fits shorter landscape layout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(478, 304);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const KalkulatroApp());
    await tester.tap(find.text('PLAY').first);
    await tester.pump();

    expect(find.text('New Game'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('play button opens new game popup', (WidgetTester tester) async {
    await tester.pumpWidget(const KalkulatroApp());

    expect(find.text('KALKULATRO'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('QUIT'), findsOneWidget);
    expect(find.text('COLLECTION'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);

    await tester.tap(find.text('PLAY').first);
    await tester.pump();

    expect(find.text('New Game'), findsOneWidget);
    expect(find.text('Saved Game'), findsOneWidget);
    expect(find.text('Basic Calc'), findsOneWidget);
    expect(find.text('Nothing special'), findsOneWidget);
    expect(find.text('Rookie'), findsOneWidget);
    expect(find.text('Base Level Difficulty'), findsOneWidget);
  });

  testWidgets(
    'saved game popup does not show dummy stats when no save exists',
    (WidgetTester tester) async {
      await tester.pumpWidget(const KalkulatroApp());

      await tester.tap(find.text('PLAY').first);
      await tester.pump();
      await tester.tap(find.text('Saved Game'));
      await tester.pump();

      expect(find.text('Round  : 8'), findsNothing);
      expect(find.text('Money  : \$14'), findsNothing);
      expect(find.text('Hearts  : 3'), findsNothing);
      expect(find.text('no saved game yet'), findsOneWidget);
    },
  );

  testWidgets('saved game popup fits shorter landscape layout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(478, 304);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final savedGameData = GameSaveData(
      id: 'save-1',
      savedAt: DateTime(2026, 6, 21),
      currentStage: 2,
      money: 14,
      currentLives: 3,
      maxLives: 3,
      selectedCalculator: CalculatorType.basic,
      selectedDifficultyName: 'Rookie',
      ownedPerkIds: [],
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      firstShopRerollUsed: false,
      target: 101,
      availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: ['+', '-', '*', '/', '^'],
      activeBonusObjectives: [],
      remainingTimeSeconds: 60,
      timeLimitSeconds: 60,
      gamePhase: GamePhase.playing,
      isBossStage: false,
      clearedRounds: 1,
      shopInventory: [],
      currentInputTokens: [],
      bonusObjectives: [],
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      unlockedExtraOperators: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: GamePopup(
              activeTab: MenuTab.savedGame,
              calculator: CalculatorOption(
                type: CalculatorType.basic,
                name: 'Basic Calc',
                assetPath: 'assets/Calculators/Group 6.png',
                description: 'Nothing special',
                savedRound: 8,
                savedMoney: 14,
                savedHearts: 3,
                numberKeyColor: Color(0xFFDADADA),
                operationKeyColor: Color(0xFF9A9A9A),
                utilityKeyColor: Color(0xFFF1F1F1),
                slotKeyColor: Color(0xFF66666B),
                perks: defaultPerks,
              ),
              difficulty: DifficultyOption(
                name: 'Rookie',
                description: 'Base Level Difficulty',
                topColor: Color(0xFFD0E7DE),
                bottomColor: Color(0xFF73C6A5),
              ),
              savedGameData: savedGameData,
              onSelectNewGame: _noop,
              onSelectSavedGame: _noop,
              onPreviousCalculator: _noop,
              onNextCalculator: _noop,
              onPreviousDifficulty: _noop,
              onNextDifficulty: _noop,
              onBackTap: _noop,
              onPlayTap: _noop,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Round  : 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings button opens settings popup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KalkulatroApp());

    await tester.tap(find.text('SETTINGS'));
    await tester.pump();

    expect(find.text('SETTINGS'), findsAtLeastNWidgets(2));
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Animation'), findsOneWidget);
    expect(find.text('SAVE'), findsOneWidget);
    expect(find.text('BACK'), findsOneWidget);
  });

  testWidgets('collection button opens collections popup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KalkulatroApp());

    await tester.tap(find.text('COLLECTION'));
    await tester.pump();

    expect(find.text('COLLECTIONS'), findsOneWidget);
    expect(find.text('PERKS'), findsOneWidget);
    expect(find.text('CALCULATORS'), findsOneWidget);
    expect(find.text('Rule Breaker'), findsOneWidget);
    expect(find.text('Disable random boss Requirment'), findsNothing);
    await tester.tap(find.text('Rule Breaker'));
    await tester.pump();
    expect(find.textContaining('Status:'), findsNothing);
    final popupTopLeft = tester.getTopLeft(find.byType(CollectionsPopup));
    await tester.tapAt(popupTopLeft + const Offset(24, 120));
    await tester.pump();
    expect(find.textContaining('Status:'), findsNothing);
    for (int i = 0; i < 4 && find.text('Re-target').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(PageView).first, const Offset(-500, 0));
      await tester.pumpAndSettle();
    }
    expect(find.text('Re-target'), findsOneWidget);

    await tester.tap(find.text('CALCULATORS'));
    await tester.pump();
    for (
      int i = 0;
      i < 2 && find.bySemanticsLabel('Rose').evaluate().isEmpty;
      i++
    ) {
      await tester.drag(find.byType(PageView).first, const Offset(-500, 0));
      await tester.pumpAndSettle();
    }
    expect(find.bySemanticsLabel('Rose'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('popup play opens gameplay screen', (WidgetTester tester) async {
    await tester.pumpWidget(const KalkulatroApp());

    await tester.tap(find.text('PLAY').first);
    await tester.pump();

    await tester.tap(find.text('PLAY').last);
    await tester.pump();

    expect(find.text('ROUND'), findsOneWidget);
    expect(find.text('CONFIRM'), findsOneWidget);
    expect(find.text('PERKS'), findsOneWidget);
    expect(find.text('No active perks\nin this run'), findsOneWidget);
    expect(find.text('Build your equation'), findsOneWidget);
  });

  testWidgets(
    'menu button opens pause menu instead of navigating to main menu',
    (WidgetTester tester) async {
      await tester.pumpWidget(const KalkulatroApp());

      await tester.tap(find.text('PLAY').first);
      await tester.pump();
      await tester.tap(find.text('PLAY').last);
      await tester.pump();

      await tester.tap(find.byKey(const Key('game_menu_button')));
      await tester.pump();

      expect(find.text('PAUSED'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Save & Quit'), findsOneWidget);
      expect(find.text('Quit Without Saving'), findsOneWidget);
      expect(find.text('KALKULATRO'), findsNothing);
    },
  );

  testWidgets('bonus objective shows money reward instead of live badge', (
    WidgetTester tester,
  ) async {
    final activeObjective = const BonusObjective(
      id: 'perfect_attempt',
      title: 'Perfect Attempt',
      description: 'Clear the round without mistakes',
      rewardMoney: 3,
      type: BonusObjectiveType.noMistake,
    );

    final playingState = GameState(
      currentStage: 2,
      target: 153,
      equationTokens: const [],
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: const ['+', '-', '*', '/', '^'],
      unlockedExtraOperators: const [],
      availableOperators: const ['+', '-', '*', '/', '^'],
      activePerks: const [],
      ownedPerks: const [],
      shopInventory: const [],
      bonusObjectives: const [
        'Perfect Attempt\nClear the round without mistakes',
      ],
      activeBonusObjectives: [activeObjective],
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
      phase: GamePhase.playing,
      gameStatus: GameStatus.playing,
      submitResult: SubmitResult.idle,
      errorMessage: null,
      isRoundActive: true,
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
      debugSolution: null,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: playingState,
          activePerkHint: null,
          onReturnToMenu: () {},
          onClearTap: () {},
          onEraseTap: () {},
          onSubmitTap: () {},
          onRetryTap: () {},
          onNextStageTap: () {},
          onNumberTap: (_) {},
          onOperatorTap: (_) {},
          onPerkTap: (_, rect) {},
          onDismissPerkOverlay: () {},
        ),
      ),
    );

    expect(
      find.text('Perfect Attempt\nClear the round without mistakes'),
      findsOneWidget,
    );
    expect(find.text('+\$3'), findsOneWidget);
    expect(find.text('LIVE'), findsNothing);
  });

  testWidgets('pacifist gameplay sidebar hides heart icons', (
    WidgetTester tester,
  ) async {
    final playingState = GameState.initial().copyWith(
      phase: GamePhase.playing,
      gameStatus: GameStatus.playing,
      isRoundActive: true,
      remainingLives: 999,
      maxLives: 999,
      timeLimitSeconds: 0,
      remainingTimeSeconds: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions.first,
          gameState: playingState,
          activePerkHint: null,
          onReturnToMenu: () {},
          onClearTap: () {},
          onEraseTap: () {},
          onSubmitTap: () {},
          onRetryTap: () {},
          onNextStageTap: () {},
          onNumberTap: (_) {},
          onOperatorTap: (_) {},
          onPerkTap: (_, rect) {},
          onDismissPerkOverlay: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.byIcon(Icons.heart_broken), findsNothing);
  });

  testWidgets('non-pacifist gameplay sidebar still shows heart icons', (
    WidgetTester tester,
  ) async {
    final playingState = GameState.initial().copyWith(
      phase: GamePhase.playing,
      gameStatus: GameStatus.playing,
      isRoundActive: true,
      remainingLives: 2,
      maxLives: 3,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: playingState,
          activePerkHint: null,
          onReturnToMenu: () {},
          onClearTap: () {},
          onEraseTap: () {},
          onSubmitTap: () {},
          onRetryTap: () {},
          onNextStageTap: () {},
          onNumberTap: (_) {},
          onOperatorTap: (_) {},
          onPerkTap: (_, rect) {},
          onDismissPerkOverlay: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    expect(find.byIcon(Icons.heart_broken), findsOneWidget);
  });

  testWidgets('gameplay sidebar hearts shrink spacing to avoid overflow', (
    WidgetTester tester,
  ) async {
    final playingState = GameState.initial().copyWith(
      phase: GamePhase.playing,
      gameStatus: GameStatus.playing,
      isRoundActive: true,
      remainingLives: 5,
      maxLives: 7,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: playingState,
          activePerkHint: null,
          onReturnToMenu: () {},
          onClearTap: () {},
          onEraseTap: () {},
          onSubmitTap: () {},
          onRetryTap: () {},
          onNextStageTap: () {},
          onNumberTap: (_) {},
          onOperatorTap: (_) {},
          onPerkTap: (_, rect) {},
          onDismissPerkOverlay: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite), findsNWidgets(5));
    expect(find.byIcon(Icons.heart_broken), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'extra operator panel matches main keypad size and top alignment',
    (WidgetTester tester) async {
      final playingState = GameState.initial().copyWith(
        phase: GamePhase.playing,
        gameStatus: GameStatus.playing,
        isRoundActive: true,
        unlockedExtraOperators: const ['+', '-', '*', '/', '^', '%'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            calculator: calculatorOptions.first,
            difficulty: difficultyOptions[1],
            gameState: playingState,
            activePerkHint: null,
            onReturnToMenu: () {},
            onClearTap: () {},
            onEraseTap: () {},
            onSubmitTap: () {},
            onRetryTap: () {},
            onNextStageTap: () {},
            onNumberTap: (_) {},
            onOperatorTap: (_) {},
            onPerkTap: (_, rect) {},
            onDismissPerkOverlay: () {},
          ),
        ),
      );

      final mainKeypadHeight = tester
          .getSize(find.byKey(const Key('main_keypad_panel')))
          .height;
      final extraOperatorHeight = tester
          .getSize(find.byKey(const Key('extra_operator_panel')))
          .height;
      final mainKeypadTop = tester
          .getTopLeft(find.byKey(const Key('main_keypad_panel')))
          .dy;
      final extraOperatorTop = tester
          .getTopLeft(find.byKey(const Key('extra_operator_panel')))
          .dy;

      expect(extraOperatorHeight, equals(mainKeypadHeight));
      expect(extraOperatorTop, equals(mainKeypadTop));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('round complete panel appears after correct answer', (
    WidgetTester tester,
  ) async {
    final successState = GameState(
      currentStage: 2,
      target: 153,
      equationTokens: const [],
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: const ['+', '-', '*', '/', '^'],
      unlockedExtraOperators: const [],
      availableOperators: const ['+', '-', '*', '/', '^'],
      activePerks: const [],
      ownedPerks: const [],
      shopInventory: const [],
      bonusObjectives: const [],
      activeBonusObjectives: const [
        BonusObjective(
          id: 'fast_solve',
          title: 'Fast Solve',
          description: 'Finish with at least 20 seconds remaining',
          rewardMoney: 2,
          type: BonusObjectiveType.finishWithTimeRemaining,
          completed: true,
        ),
      ],
      remainingLives: 1,
      maxLives: 3,
      money: 9,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 1,
      selectedCalculator: CalculatorType.basic,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: 60,
      remainingTimeSeconds: 60,
      phase: GamePhase.roundCompletion,
      gameStatus: GameStatus.roundSuccess,
      submitResult: SubmitResult.success,
      errorMessage: null,
      isRoundActive: false,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 2,
      completedBonusObjectiveCount: 1,
      areBossRequirementsMet: true,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: const RoundReward(
        baseReward: 3,
        timeBonus: 2,
        stageBonus: 0,
        bonusObjectiveReward: 2,
      ),
      lastClearedStage: 2,
      lastRemainingTime: 32,
      lastSubmittedEquation: '9^3',
      lastCompletedEquation: '9^3',
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: 3,
      bossRequirementRerollUsed: false,
      debugSolution: '9^3',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: successState,
          activePerkHint: null,
          onReturnToMenu: () {},
          onClearTap: () {},
          onEraseTap: () {},
          onSubmitTap: () {},
          onRetryTap: () {},
          onNextStageTap: () {},
          onNumberTap: (_) {},
          onOperatorTap: (_) {},
          onPerkTap: (_, rect) {},
          onDismissPerkOverlay: () {},
        ),
      ),
    );

    expect(find.text('ROUND COMPLETE'), findsOneWidget);
    expect(find.text('Total reward'), findsOneWidget);
    expect(find.text('+\$7'), findsOneWidget);
    expect(find.text('\$9'), findsAtLeastNWidgets(1));
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('round complete panel fits shorter landscape layout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(820, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final successState = GameState(
      currentStage: 2,
      target: 153,
      equationTokens: const [],
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: const ['+', '-', '*', '/', '^'],
      unlockedExtraOperators: const [],
      availableOperators: const ['+', '-', '*', '/', '^'],
      activePerks: const [],
      ownedPerks: const [],
      shopInventory: const [
        ShopItem(
          id: 'shop_2_rule_breaker',
          perk: Perk(
            id: 'rule_breaker',
            name: 'Rule Breaker',
            description: 'Disable random Boss\'s requirement',
            price: 5,
            type: PerkType.ruleBreaker,
            icon: Icons.gavel_rounded,
            svgAssetPath: 'assets/SVG/Rule Breaker.svg',
          ),
          purchased: false,
        ),
      ],
      bonusObjectives: const [],
      activeBonusObjectives: const [
        BonusObjective(
          id: 'fast_solve',
          title: 'Fast Solve',
          description: 'Finish with at least 20 seconds remaining',
          rewardMoney: 2,
          type: BonusObjectiveType.finishWithTimeRemaining,
          completed: true,
        ),
      ],
      remainingLives: 1,
      maxLives: 3,
      money: 9,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 1,
      selectedCalculator: CalculatorType.basic,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: 60,
      remainingTimeSeconds: 60,
      phase: GamePhase.roundCompletion,
      gameStatus: GameStatus.roundSuccess,
      submitResult: SubmitResult.success,
      errorMessage: null,
      isRoundActive: false,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 2,
      completedBonusObjectiveCount: 1,
      areBossRequirementsMet: true,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: const RoundReward(
        baseReward: 3,
        timeBonus: 2,
        stageBonus: 0,
        bonusObjectiveReward: 2,
      ),
      lastClearedStage: 2,
      lastRemainingTime: 32,
      lastSubmittedEquation: '9^3',
      lastCompletedEquation: '9^3',
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: 3,
      bossRequirementRerollUsed: false,
      debugSolution: '9^3',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: successState,
          activePerkHint: null,
          onReturnToMenu: () {},
          onClearTap: () {},
          onEraseTap: () {},
          onSubmitTap: () {},
          onRetryTap: () {},
          onNextStageTap: () {},
          onNumberTap: (_) {},
          onOperatorTap: (_) {},
          onPerkTap: (_, rect) {},
          onDismissPerkOverlay: () {},
        ),
      ),
    );

    expect(find.text('ROUND COMPLETE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shop screen renders', (WidgetTester tester) async {
    final successState = GameState(
      currentStage: 2,
      target: 153,
      equationTokens: const [],
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: const ['+', '-', '*', '/', '^'],
      unlockedExtraOperators: const [],
      availableOperators: const ['+', '-', '*', '/', '^'],
      activePerks: const [],
      ownedPerks: const [],
      shopInventory: const [
        ShopItem(
          id: 'shop_2_greedy_billy',
          perk: Perk(
            id: 'greedy_billy',
            name: 'Greedy Billy',
            description: 'Add an extra \$ for each bonus objective',
            price: 4,
            type: PerkType.greedyBilly,
            icon: Icons.attach_money_rounded,
            svgAssetPath: 'assets/SVG/Greedy Billy.svg',
          ),
          purchased: false,
        ),
      ],
      bonusObjectives: const [],
      activeBonusObjectives: const [
        BonusObjective(
          id: 'fast_solve',
          title: 'Fast Solve',
          description: 'Finish with at least 20 seconds remaining',
          rewardMoney: 2,
          type: BonusObjectiveType.finishWithTimeRemaining,
        ),
      ],
      remainingLives: 1,
      maxLives: 3,
      money: 9,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 1,
      selectedCalculator: CalculatorType.basic,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: 60,
      remainingTimeSeconds: 60,
      phase: GamePhase.shop,
      gameStatus: GameStatus.roundSuccess,
      submitResult: SubmitResult.success,
      errorMessage: null,
      isRoundActive: false,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 2,
      completedBonusObjectiveCount: 0,
      areBossRequirementsMet: false,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: const RoundReward(
        baseReward: 3,
        timeBonus: 2,
        stageBonus: 0,
        bonusObjectiveReward: 0,
      ),
      lastClearedStage: 2,
      lastRemainingTime: 32,
      lastSubmittedEquation: '9^3',
      lastCompletedEquation: '9^3',
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: 3,
      bossRequirementRerollUsed: false,
      debugSolution: '9^3',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: successState,
          onReturnToMenu: () {},
          onBuyItemTap: (_) {},
          onSellOwnedPerkTap: (_) {},
          onRerollTap: () {},
          onNextRoundTap: () {},
        ),
      ),
    );

    expect(find.text('SHOP'), findsOneWidget);
    expect(find.text('Greedy Billy'), findsOneWidget);
    expect(find.text('Reroll'), findsOneWidget);
    expect(find.text('Next Round'), findsOneWidget);
    expect(find.text('No owned perks\nfor this run'), findsOneWidget);
    expect(find.text('Money: \$9'), findsOneWidget);
    expect(find.text('\$9'), findsOneWidget);
  });

  testWidgets('shop reroll button calls callback', (WidgetTester tester) async {
    var rerollTapped = false;
    final successState = GameState(
      currentStage: 2,
      target: 153,
      equationTokens: const [],
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: const ['+', '-', '*', '/', '^'],
      unlockedExtraOperators: const [],
      availableOperators: const ['+', '-', '*', '/', '^'],
      activePerks: const [],
      ownedPerks: const [],
      shopInventory: const [
        ShopItem(
          id: 'shop_2_rule_breaker',
          perk: Perk(
            id: 'rule_breaker',
            name: 'Rule Breaker',
            description: 'Disable random Boss\'s requirement',
            price: 5,
            type: PerkType.ruleBreaker,
            icon: Icons.gavel_rounded,
            svgAssetPath: 'assets/SVG/Rule Breaker.svg',
          ),
          purchased: false,
        ),
      ],
      bonusObjectives: const [],
      activeBonusObjectives: const [],
      remainingLives: 1,
      maxLives: 3,
      money: 9,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 1,
      selectedCalculator: CalculatorType.basic,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: 60,
      remainingTimeSeconds: 60,
      phase: GamePhase.shop,
      gameStatus: GameStatus.roundSuccess,
      submitResult: SubmitResult.success,
      errorMessage: null,
      isRoundActive: false,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 2,
      completedBonusObjectiveCount: 0,
      areBossRequirementsMet: false,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: const RoundReward(
        baseReward: 3,
        timeBonus: 2,
        stageBonus: 0,
        bonusObjectiveReward: 0,
      ),
      lastClearedStage: 2,
      lastRemainingTime: 32,
      lastSubmittedEquation: '9^3',
      lastCompletedEquation: '9^3',
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: 3,
      bossRequirementRerollUsed: false,
      debugSolution: '9^3',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: successState,
          onReturnToMenu: () {},
          onBuyItemTap: (_) {},
          onSellOwnedPerkTap: (_) {},
          onRerollTap: () {
            rerollTapped = true;
          },
          onNextRoundTap: () {},
        ),
      ),
    );

    await tester.tap(find.text('Reroll'));
    await tester.pump();

    expect(rerollTapped, isTrue);
  });

  testWidgets('shop screen fits shorter landscape layout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(820, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final shopState = GameState(
      currentStage: 2,
      target: 338,
      equationTokens: const [],
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      defaultOperators: const ['+', '-', '*', '/', '^'],
      unlockedExtraOperators: const [],
      availableOperators: const ['+', '-', '*', '/', '^'],
      activePerks: const [],
      ownedPerks: const [
        Perk(
          id: 'rule_breaker',
          name: 'Rule Breaker',
          description: 'Disable random Boss\'s requirement',
          price: 5,
          type: PerkType.ruleBreaker,
          icon: Icons.gavel_rounded,
          svgAssetPath: 'assets/SVG/Rule Breaker.svg',
        ),
      ],
      shopInventory: const [
        ShopItem(
          id: 'rule_breaker',
          perk: Perk(
            id: 'rule_breaker',
            name: 'Rule Breaker',
            description: 'Disable random Boss\'s requirement',
            price: 5,
            type: PerkType.ruleBreaker,
            icon: Icons.gavel_rounded,
            svgAssetPath: 'assets/SVG/Rule Breaker.svg',
          ),
          purchased: false,
        ),
        ShopItem(
          id: 'greedy_billy',
          perk: Perk(
            id: 'greedy_billy',
            name: 'Greedy Billy',
            description: 'Add an extra \$ for each bonus objective',
            price: 4,
            type: PerkType.greedyBilly,
            icon: Icons.attach_money_rounded,
            svgAssetPath: 'assets/SVG/Greedy Billy.svg',
          ),
          purchased: true,
        ),
        ShopItem(
          id: 'enlightened_sight',
          perk: Perk(
            id: 'enlightened_sight',
            name: 'Enlightened Sight',
            description: 'Get output hint for your formula',
            price: 5,
            type: PerkType.enlightenedSight,
            icon: Icons.visibility_rounded,
            svgAssetPath: 'assets/SVG/Enlightened Sight.svg',
          ),
          purchased: false,
        ),
      ],
      bonusObjectives: const [],
      activeBonusObjectives: const [
        BonusObjective(
          id: 'clean_formula',
          title: 'Clean Formula',
          description: 'Use exactly 3 operators',
          rewardMoney: 2,
          type: BonusObjectiveType.useExactOperatorCount,
        ),
      ],
      remainingLives: 3,
      maxLives: 3,
      money: 9,
      extraTimeLimitBonus: 0,
      twoDigitUsesPerRound: 0,
      remainingTwoDigitUsesThisRound: 0,
      roundsClearedCount: 1,
      selectedCalculator: CalculatorType.basic,
      isFirstShopRerollFreeAvailable: false,
      firstShopRerollUsed: false,
      shopRerollCost: 2,
      shopRerollCountThisShop: 0,
      calculatorBonusMoneyThisRound: 0,
      lastLuckyBonus: 0,
      timeLimitSeconds: 60,
      remainingTimeSeconds: 25,
      phase: GamePhase.shop,
      gameStatus: GameStatus.roundSuccess,
      submitResult: SubmitResult.success,
      errorMessage: null,
      isRoundActive: false,
      mistakesThisRound: 0,
      operatorsUsedThisRound: 0,
      completedBonusObjectiveCount: 0,
      areBossRequirementsMet: false,
      bossRequirementMessage: null,
      bossRequirementFailed: false,
      lastRoundReward: const RoundReward(
        baseReward: 3,
        timeBonus: 2,
        stageBonus: 0,
        bonusObjectiveReward: 0,
      ),
      lastClearedStage: 2,
      lastRemainingTime: 32,
      lastSubmittedEquation: '9^3',
      lastCompletedEquation: '9^3',
      formulaHintOutput: null,
      disabledBossObjectiveId: null,
      effectiveBossObjectiveRequirementCount: 3,
      bossRequirementRerollUsed: false,
      debugSolution: '9^3',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(
          calculator: calculatorOptions.first,
          difficulty: difficultyOptions[1],
          gameState: shopState,
          onReturnToMenu: () {},
          onBuyItemTap: (_) {},
          onSellOwnedPerkTap: (_) {},
          onRerollTap: () {},
          onNextRoundTap: () {},
        ),
      ),
    );

    expect(find.text('SHOP'), findsOneWidget);
    expect(find.text('Money: \$9'), findsOneWidget);
    expect(find.text('\$9'), findsOneWidget);
    expect(find.bySemanticsLabel('Rule Breaker'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('game screen perk list fits shorter portrait layout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 92,
              height: 300,
              child: PerksPanel(
                width: 92,
                height: 300,
                tooltipHostKey: GlobalKey(),
                slotColor: calculatorOptions.first.slotKeyColor,
                activePerks: const [
                  'Healing Hands',
                  'Double Jeopardy',
                  'Rule Breaker',
                ],
                unlockedExtraOperators: const [],
                onPerkTap: (_, rect) {},
                onOperatorTap: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Healing Hands'), findsOneWidget);
    expect(find.text('Double Jeopardy'), findsOneWidget);
    expect(find.text('Rule Breaker'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
