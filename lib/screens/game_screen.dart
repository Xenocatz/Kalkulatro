import 'package:flutter/material.dart';

import '../core/game/game_state.dart';
import '../models/game_models.dart';
import '../widgets/game_widgets.dart';
import '../widgets/shared/background_layer.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({
    super.key,
    required this.calculator,
    required this.difficulty,
    required this.gameState,
    required this.activePerkHint,
    required this.onReturnToMenu,
    required this.onClearTap,
    required this.onEraseTap,
    required this.onSubmitTap,
    required this.onRetryTap,
    required this.onNextStageTap,
    required this.onNumberTap,
    required this.onOperatorTap,
    required this.onPerkTap,
    required this.onDismissPerkOverlay,
  });

  final CalculatorOption calculator;
  final DifficultyOption difficulty;
  final GameState gameState;
  final HintTooltipData? activePerkHint;
  final VoidCallback onReturnToMenu;
  final VoidCallback onClearTap;
  final VoidCallback onEraseTap;
  final VoidCallback onSubmitTap;
  final VoidCallback onRetryTap;
  final VoidCallback onNextStageTap;
  final ValueChanged<int> onNumberTap;
  final ValueChanged<String> onOperatorTap;
  final void Function(String perkName, Rect anchorRect) onPerkTap;
  final VoidCallback onDismissPerkOverlay;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final horizontalInset = width * (32 / 756);
        final sidebarWidth = width * (188 / 756);
        final centerWidth = width * (266 / 756);
        final rightPanelWidth = width * (168 / 756);
        final panelGap = width * (32 / 756);
        final centerScale = (centerWidth / 266).clamp(0.85, 1.6);
        final operatorPanelHeight = 168 * centerScale;
        final operatorPanelTopOffset =
            (height * (31 / 360)) +
            (70 * centerScale) +
            (14 * centerScale) +
            (36 * centerScale) +
            (14 * centerScale);

        return Stack(
          key: _tooltipHostKey,
          fit: StackFit.expand,
          children: [
            const BackgroundLayer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalInset),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GameSidebar(
                    width: sidebarWidth,
                    height: height,
                    difficulty: difficulty,
                    stage: gameState.currentStage,
                    target: gameState.target,
                    remainingLives: gameState.remainingLives,
                    maxLives: gameState.maxLives,
                    remainingTimeSeconds: gameState.remainingTimeSeconds,
                    timeLimitSeconds: gameState.timeLimitSeconds,
                    isBossStage: gameState.isBossStage,
                    bonusObjectives: gameState.bonusObjectives,
                    activeBonusObjectives: gameState.activeBonusObjectives,
                    onMenuTap: onReturnToMenu,
                    money: gameState.money,
                  ),
                  SizedBox(width: panelGap),
                  SizedBox(
                    width: centerWidth,
                    child: Padding(
                      padding: EdgeInsets.only(top: height * (31 / 360)),
                      child: gameState.isWin
                          ? RoundCompletePanel(
                              stage: gameState.lastClearedStage,
                              reward: gameState.lastRoundReward,
                              money: gameState.money,
                              remainingTimeSeconds: gameState.lastRemainingTime,
                              submittedEquation:
                                  gameState.lastSubmittedEquation,
                              bonusObjectives: gameState.activeBonusObjectives,
                              completedBonusObjectiveCount:
                                  gameState.completedBonusObjectiveCount,
                              isBossStage: gameState.isBossStage,
                              bossRequirementMessage:
                                  gameState.bossRequirementMessage,
                              onContinueTap: onNextStageTap,
                            )
                          : GameplayCenterPanel(
                              calculator: calculator,
                              expression: gameState.displayInput,
                              availableNumbers: gameState.availableNumbers,
                              availableOperators: gameState.availableOperators,
                              errorMessage: gameState.errorMessage,
                              isRoundSuccess: gameState.isWin,
                              isRoundActive: gameState.isRoundActive,
                              isGameOver: gameState.isGameOver,
                              onRefreshTap: onClearTap,
                              onEraseTap: onEraseTap,
                              onSubmitTap: onSubmitTap,
                              onRetryTap: onRetryTap,
                              onNextStageTap: onNextStageTap,
                              onNumberTap: onNumberTap,
                              onOperatorTap: onOperatorTap,
                            ),
                    ),
                  ),
                  SizedBox(width: panelGap),
                  SizedBox(
                    width: rightPanelWidth,
                    child: Padding(
                      padding: EdgeInsets.only(top: height * (0 / 360)),
                      child: PerksPanel(
                        width: rightPanelWidth,
                        height: height * (331 / 360),
                        tooltipHostKey: _tooltipHostKey,
                        desiredOperatorPanelHeight: operatorPanelHeight,
                        desiredOperatorTopOffset: operatorPanelTopOffset,
                        slotColor: calculator.slotKeyColor,
                        activePerks: gameState.activePerks,
                        unlockedExtraOperators:
                            gameState.unlockedExtraOperators,
                        onPerkTap: onPerkTap,
                        onOperatorTap: onOperatorTap,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (activePerkHint != null)
              PerkStatusOverlay(
                data: activePerkHint!,
                onDismiss: onDismissPerkOverlay,
              ),
          ],
        );
      },
    );
  }

  static final GlobalKey _tooltipHostKey = GlobalKey();
}
