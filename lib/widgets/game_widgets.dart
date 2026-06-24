import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/config/perk_catalog.dart';
import '../core/game/bonus_objective.dart';
import '../core/game/game_operator.dart';
import '../core/game/perk.dart';
import '../core/game/round_reward.dart';
import '../models/game_models.dart';
import 'shared/perk_logo.dart';

enum HintTooltipPlacement { above, left }

class HintTooltipData {
  const HintTooltipData({
    required this.text,
    required this.anchorRect,
    this.title,
    this.placement = HintTooltipPlacement.above,
  });

  final String? title;
  final String text;
  final Rect anchorRect;
  final HintTooltipPlacement placement;
}

class GameSidebar extends StatelessWidget {
  const GameSidebar({
    super.key,
    required this.width,
    required this.height,
    required this.difficulty,
    required this.stage,
    required this.target,
    required this.remainingLives,
    required this.maxLives,
    required this.remainingTimeSeconds,
    required this.timeLimitSeconds,
    required this.isBossStage,
    required this.bonusObjectives,
    required this.activeBonusObjectives,
    required this.onMenuTap,
    this.money,
  });

  final double width;
  final double height;
  final DifficultyOption difficulty;
  final int stage;
  final int target;
  final int remainingLives;
  final int maxLives;
  final int remainingTimeSeconds;
  final int timeLimitSeconds;
  final bool isBossStage;
  final List<String> bonusObjectives;
  final List<BonusObjective> activeBonusObjectives;
  final VoidCallback onMenuTap;
  final int? money;

  @override
  Widget build(BuildContext context) {
    final showsLives = difficulty.name != 'Pacifist';
    final heartCount = maxLives < 1 ? 1 : maxLives;
    final heartRowWidth = width * 0.94;
    final maxFittedHeartSize = heartRowWidth / heartCount;
    final activeHeartSize = math
        .min(width * 0.13, maxFittedHeartSize * 0.8)
        .clamp(width * 0.075, width * 0.13);
    final inactiveHeartSize = activeHeartSize * 0.92;

    return Container(
      width: width,
      padding: EdgeInsets.fromLTRB(
        width * 0.03,
        height * 0.03,
        width * 0.03,
        height * 0.03,
      ),
      decoration: const BoxDecoration(color: Color(0xFF66666A)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                key: const Key('game_menu_button'),
                onTap: onMenuTap,
                child: Container(
                  width: width * 0.13,
                  height: width * 0.13,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC7D9E5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.menu_rounded,
                    color: const Color(0xFF2B3745),
                    size: width * 0.09,
                  ),
                ),
              ),
              SizedBox(width: width * 0.02),
              Expanded(
                child: RoundBanner(
                  width: width * 0.73,
                  backgroundColor: difficulty.bottomColor,
                  stage: stage,
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.03),
          if (showsLives) ...[
            SizedBox(
              width: heartRowWidth,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(maxLives, (index) {
                  final isActive = index < remainingLives;
                  return SizedBox(
                    width: activeHeartSize,
                    child: Center(
                      child: Icon(
                        isActive ? Icons.favorite : Icons.heart_broken,
                        color: isActive
                            ? const Color(0xFFDD1E73)
                            : const Color(0xFF452359),
                        size: isActive ? activeHeartSize : inactiveHeartSize,
                      ),
                    ),
                  );
                }),
              ),
            ),
            SizedBox(height: height * 0.025),
          ],
          InfoTile(
            icon: Icons.gps_fixed_rounded,
            value: '$target',
            width: width,
          ),
          SizedBox(height: height * 0.014),
          InfoTile(
            icon: Icons.watch_later_rounded,
            value: formatTime(remainingTimeSeconds, timeLimitSeconds),
            width: width,
          ),
          SizedBox(height: height * 0.03),
          Row(
            children: [
              Container(
                width: width * 0.25,
                height: height * 0.09,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7E95C),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '\$${money ?? 0}',
                      style: TextStyle(
                        color: const Color(0xFF33095D),
                        fontSize: height * 0.043,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: Container(
                  height: height * 0.09,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF74C7A7),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isBossStage ? 'REQUIREMENTS' : 'BONUS\nOBJECTIVES',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: height * 0.027,
                      fontWeight: FontWeight.w900,
                      height: 0.95,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.02),
          Expanded(
            child: ObjectiveList(
              width: width,
              height: height,
              isBossStage: isBossStage,
              bonusObjectives: bonusObjectives,
              activeBonusObjectives: activeBonusObjectives,
            ),
          ),
        ],
      ),
    );
  }
}

class PauseMenuOverlay extends StatelessWidget {
  const PauseMenuOverlay({
    super.key,
    required this.onResumeTap,
    required this.onSaveAndQuitTap,
    required this.onQuitWithoutSavingTap,
  });

  final VoidCallback onResumeTap;
  final VoidCallback onSaveAndQuitTap;
  final VoidCallback onQuitWithoutSavingTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xB3000000),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF5D5770),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Text(
                      'PAUSED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _PauseMenuButton(
                    label: 'Resume',
                    color: const Color(0xFF74C7A7),
                    onTap: onResumeTap,
                  ),
                  const SizedBox(height: 14),
                  _PauseMenuButton(
                    label: 'Save & Quit',
                    color: const Color(0xFFC7D9E5),
                    textColor: const Color(0xFF2B3745),
                    onTap: onSaveAndQuitTap,
                  ),
                  const SizedBox(height: 14),
                  _PauseMenuButton(
                    label: 'Quit Without Saving',
                    color: const Color(0xFFF7E95C),
                    textColor: const Color(0xFF33095D),
                    onTap: onQuitWithoutSavingTap,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PauseMenuButton extends StatelessWidget {
  const _PauseMenuButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.textColor = Colors.white,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class RoundBanner extends StatelessWidget {
  const RoundBanner({
    super.key,
    required this.width,
    required this.backgroundColor,
    required this.stage,
  });

  final double width;
  final Color backgroundColor;
  final int stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: width * 0.22,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: Center(
              child: Text(
                'ROUND',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: width * 0.115,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          for (final digit in stage.toString().padLeft(3, '0').split(''))
            Expanded(
              flex: 2,
              child: Container(
                // margin: const EdgeInsets.only(left: 0),
                color: const Color(0xFF410B59),
                alignment: Alignment.center,
                child: Text(
                  digit,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: width * 0.13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.value,
    required this.width,
  });

  final IconData icon;
  final String value;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: width * 0.19,
      decoration: BoxDecoration(
        color: const Color(0xFF3E0B5C),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Container(
            width: width * 0.18,
            height: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFBC0A66),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
            ),
            child: Icon(icon, color: Colors.black, size: width * 0.1),
          ),
          Expanded(
            child: Center(
              child: Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: width * 0.13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ObjectiveList extends StatelessWidget {
  const ObjectiveList({
    super.key,
    required this.width,
    required this.height,
    required this.isBossStage,
    required this.bonusObjectives,
    required this.activeBonusObjectives,
  });

  final double width;
  final double height;
  final bool isBossStage;
  final List<String> bonusObjectives;
  final List<BonusObjective> activeBonusObjectives;

  @override
  Widget build(BuildContext context) {
    if (bonusObjectives.isEmpty) {
      return _EmptySectionCard(
        height: height,
        message: 'No bonus objectives active\nfor this round',
      );
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(bonusObjectives.length, (index) {
          final objective = bonusObjectives[index];
          final activeObjective = index < activeBonusObjectives.length
              ? activeBonusObjectives[index]
              : null;
          return Padding(
            padding: EdgeInsets.only(bottom: height * 0.008),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      constraints: BoxConstraints(minHeight: height * 0.068),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA4A4A4),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        objective,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: height * 0.02,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.025),
                  Container(
                    width: width * 0.18,
                    constraints: BoxConstraints(minHeight: height * 0.068),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8D8D8D),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: _ObjectiveRewardText(
                      value: activeObjective == null
                          ? ''
                          : (isBossStage
                                ? '\$${activeObjective.rewardMoney}'
                                : '+\$${activeObjective.rewardMoney}'),
                      fontSize: height * 0.025,
                      crossedOut: isBossStage,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class GameplayCenterPanel extends StatelessWidget {
  const GameplayCenterPanel({
    super.key,
    required this.calculator,
    required this.expression,
    required this.availableNumbers,
    required this.availableOperators,
    required this.errorMessage,
    required this.isRoundSuccess,
    required this.isRoundActive,
    required this.isGameOver,
    required this.onRefreshTap,
    required this.onEraseTap,
    required this.onSubmitTap,
    required this.onRetryTap,
    required this.onNextStageTap,
    required this.onNumberTap,
    required this.onOperatorTap,
  });

  final CalculatorOption calculator;
  final String expression;
  final List<int> availableNumbers;
  final List<GameOperator> availableOperators;
  final String? errorMessage;
  final bool isRoundSuccess;
  final bool isRoundActive;
  final bool isGameOver;
  final VoidCallback onRefreshTap;
  final VoidCallback onEraseTap;
  final VoidCallback onSubmitTap;
  final VoidCallback onRetryTap;
  final VoidCallback onNextStageTap;
  final ValueChanged<int> onNumberTap;
  final ValueChanged<String> onOperatorTap;

  @override
  Widget build(BuildContext context) {
    final keys = buildGameplayKeys(
      availableNumbers,
      availableOperators.map((operator) => operator.symbol).toList(),
    );
    final actionLabel = isRoundSuccess
        ? 'NEXT STAGE'
        : isGameOver
        ? 'GAME OVER'
        : isRoundActive
        ? 'CONFIRM'
        : 'RETRY';
    final actionColor = isRoundSuccess
        ? const Color(0xFFF1D73F)
        : isGameOver
        ? const Color(0xFF8D8D8D)
        : isRoundActive
        ? const Color(0xFF74C7A6)
        : const Color(0xFFE65353);
    final actionTap = isRoundSuccess
        ? onNextStageTap
        : isGameOver
        ? null
        : isRoundActive
        ? onSubmitTap
        : onRetryTap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = (constraints.maxWidth / 266).clamp(0.85, 1.6);
        final displayOuterHeight = 70 * scale;
        final displayInnerHeight = 42 * scale;
        final actionHeight = 36 * scale;
        final actionIconSize = 24 * scale;
        final keyGap = 7 * scale;
        final keypadHeight = 168 * scale;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: displayOuterHeight,
              padding: EdgeInsets.all(14 * scale),
              decoration: BoxDecoration(
                color: const Color(0xFF222228),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFDBDBDB)),
              ),
              child: Container(
                height: displayInnerHeight,
                padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAEAEA),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    expression.isEmpty ? 'Build your equation' : expression,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 22 * scale,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2 * scale,
                    ),
                  ),
                ),
              ),
            ),
            if (errorMessage != null) ...[
              SizedBox(height: 8 * scale),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  errorMessage!,
                  style: TextStyle(
                    color: const Color(0xFFFFB9B9),
                    fontSize: 11 * scale,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            SizedBox(height: 14 * scale),
            Row(
              children: [
                SquareActionKey(
                  color: const Color(0xFFFBF158),
                  icon: Icons.refresh_rounded,
                  onTap: onRefreshTap,
                  width: 48 * scale,
                  height: actionHeight,
                  iconSize: actionIconSize,
                ),
                SizedBox(width: keyGap),
                SquareActionKey(
                  color: const Color(0xFFEA5550),
                  icon: Icons.backspace_outlined,
                  onTap: onEraseTap,
                  width: 48 * scale,
                  height: actionHeight,
                  iconSize: actionIconSize,
                ),
                SizedBox(width: 20 * scale),
                Expanded(
                  child: GestureDetector(
                    onTap: actionTap,
                    child: Container(
                      height: actionHeight,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: actionColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        actionLabel,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6 * scale,
                          shadows: const [
                            Shadow(
                              color: Color(0x33000000),
                              blurRadius: 0,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14 * scale),
            SizedBox(
              height: keypadHeight,
              child: Container(
                key: const Key('main_keypad_panel'),
                padding: EdgeInsets.all(14 * scale),
                decoration: BoxDecoration(
                  color: const Color(0xFF222228),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFDBDBDB)),
                ),
                child: Column(
                  children: [
                    for (int r = 0; r < keys.length; r++) ...[
                      Expanded(
                        child: Row(
                          children: [
                            for (int c = 0; c < keys[r].length; c++) ...[
                              Expanded(
                                child: CalcKey(
                                  label: keys[r][c],
                                  color: resolveKeyColor(
                                    keys[r][c],
                                    calculator,
                                  ),
                                  foregroundColor: resolveKeyTextColor(
                                    keys[r][c],
                                  ),
                                  onTap: () => onKeySelected(keys[r][c]),
                                ),
                              ),
                              if (c < keys[r].length - 1)
                                SizedBox(width: keyGap),
                            ],
                          ],
                        ),
                      ),
                      if (r < keys.length - 1) SizedBox(height: keyGap),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void onKeySelected(String key) {
    final number = int.tryParse(key);
    if (number != null) {
      onNumberTap(number);
      return;
    }

    onOperatorTap(key);
  }
}

class RoundCompletePanel extends StatelessWidget {
  const RoundCompletePanel({
    super.key,
    required this.stage,
    required this.reward,
    required this.money,
    required this.remainingTimeSeconds,
    required this.submittedEquation,
    required this.bonusObjectives,
    required this.completedBonusObjectiveCount,
    required this.isBossStage,
    required this.bossRequirementMessage,
    required this.onContinueTap,
  });

  final int stage;
  final RoundReward? reward;
  final int money;
  final int remainingTimeSeconds;
  final String? submittedEquation;
  final List<BonusObjective> bonusObjectives;
  final int completedBonusObjectiveCount;
  final bool isBossStage;
  final String? bossRequirementMessage;
  final VoidCallback onContinueTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 380,
                maxHeight: constraints.maxHeight - 16,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF5D5770).withAlpha(235),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF1F69),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'ROUND COMPLETE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF74C7A6),
                              size: 54,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              reward == null
                                  ? 'Target matched successfully.\nProceed when you are ready.'
                                  : 'Target matched successfully.\nReward collected for this round.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC5C2D1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: reward == null
                                  ? const Text(
                                      'Reward data is not available.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Color(0xFF350B58),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        _RewardLine(
                                          label: 'Base reward',
                                          value: '+\$${reward!.baseReward}',
                                        ),
                                        if (!isBossStage) ...[
                                          const SizedBox(height: 8),
                                          _RewardLine(
                                            label:
                                                'Time bonus (${formatTime(remainingTimeSeconds, remainingTimeSeconds == 0 ? 60 : remainingTimeSeconds)})',
                                            value: '+\$${reward!.timeBonus}',
                                          ),
                                          const SizedBox(height: 8),
                                          _RewardLine(
                                            label: 'Stage bonus',
                                            value: '+\$${reward!.stageBonus}',
                                          ),
                                          const SizedBox(height: 8),
                                          _RewardLine(
                                            label: 'Objective bonus',
                                            value:
                                                '+\$${reward!.bonusObjectiveReward}',
                                          ),
                                          if (reward!.calculatorBonusReward >
                                              0) ...[
                                            const SizedBox(height: 8),
                                            _RewardLine(
                                              label: 'Calculator bonus',
                                              value:
                                                  '+\$${reward!.calculatorBonusReward}',
                                            ),
                                          ],
                                        ],
                                        const SizedBox(height: 10),
                                        const Divider(
                                          color: Color(0x55350B58),
                                          height: 1,
                                        ),
                                        const SizedBox(height: 10),
                                        _RewardLine(
                                          label: 'Total reward',
                                          value: '+\$${reward!.totalReward}',
                                          emphasize: true,
                                        ),
                                        const SizedBox(height: 8),
                                        _RewardLine(
                                          label: 'Current money',
                                          value: '\$$money',
                                          emphasize: true,
                                        ),
                                      ],
                                    ),
                            ),
                            if (bossRequirementMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                bossRequirementMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFD8D0E1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                            if (bonusObjectives.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              for (final objective in bonusObjectives) ...[
                                _RewardLine(
                                  label: isBossStage
                                      ? '${objective.title} ${objective.completed ? "Met" : "Missed"}'
                                      : '${objective.title} ${objective.completed ? "Completed" : "Failed"}',
                                  value: isBossStage
                                      ? '\$${objective.rewardMoney}'
                                      : '+\$${objective.completed ? objective.rewardMoney : 0}',
                                  crossedOut: isBossStage,
                                ),
                                const SizedBox(height: 6),
                              ],
                              Text(
                                '$completedBonusObjectiveCount/${bonusObjectives.length} objectives completed',
                                style: const TextStyle(
                                  color: Color(0xFFD8D0E1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                            if (submittedEquation != null &&
                                submittedEquation!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                submittedEquation!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFD8D0E1),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                            const SizedBox(height: 28),
                            SizedBox(
                              width: 160,
                              child: GestureDetector(
                                onTap: onContinueTap,
                                child: Container(
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF74C7A6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Continue',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Round ${stage.toString().padLeft(3, '0')} cleared',
                              style: const TextStyle(
                                color: Color(0xFFD8D0E1),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RewardLine extends StatelessWidget {
  const _RewardLine({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.crossedOut = false,
  });

  final String label;
  final String value;
  final bool emphasize;
  final bool crossedOut;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF350B58),
              fontSize: emphasize ? 15 : 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: emphasize
                ? const Color(0xFFBB0D64)
                : const Color(0xFF350B58),
            fontSize: emphasize ? 16 : 14,
            fontWeight: FontWeight.w900,
            decoration: crossedOut
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            decorationColor: emphasize
                ? const Color(0xFFBB0D64)
                : const Color(0xFF350B58),
            decorationThickness: crossedOut ? 2 : null,
          ),
        ),
      ],
    );
  }
}

class ShopCenterPanel extends StatelessWidget {
  const ShopCenterPanel({
    super.key,
    required this.tooltipHostKey,
    required this.money,
    required this.rerollCost,
    required this.offers,
    required this.ownedPerkCount,
    required this.onOfferTap,
    required this.onRerollTap,
    required this.onBuyTap,
    required this.onNextRoundTap,
  });

  final GlobalKey tooltipHostKey;
  final int money;
  final int rerollCost;
  final List<ShopItem> offers;
  final int ownedPerkCount;
  final void Function(ShopItem offer, Rect anchorRect) onOfferTap;
  final VoidCallback onRerollTap;
  final ValueChanged<String> onBuyTap;
  final VoidCallback onNextRoundTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 380,
                maxHeight: constraints.maxHeight - 16,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF5D5770).withAlpha(235),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF1F69),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'SHOP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Money: \$$money',
                              style: const TextStyle(
                                color: Color(0xFFFFED48),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Perks: $ownedPerkCount/3',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (offers.isEmpty)
                              const _ShopEmptyState(
                                message: 'Shop inventory is not available yet',
                              )
                            else
                              for (final offer in offers) ...[
                                _ShopOfferRow(
                                  tooltipHostKey: tooltipHostKey,
                                  item: offer,
                                  canAfford: money >= offer.perk.price,
                                  canBuyMorePerks: ownedPerkCount < 3,
                                  onTap: (anchorRect) =>
                                      onOfferTap(offer, anchorRect),
                                  onBuyTap: () => onBuyTap(offer.id),
                                ),
                                const SizedBox(height: 16),
                              ],
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: offers.isEmpty ? null : onRerollTap,
                                    child: Container(
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: offers.isEmpty
                                            ? const Color(0xFF8D8D8D)
                                            : const Color(0xFF74C7A6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Text(
                                                  'Reroll',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Text(
                                                  '\$$rerollCost',
                                                  style: const TextStyle(
                                                    color: Color(0xFFFFED48),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: onNextRoundTap,
                                    child: Container(
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD91C74),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Next Round',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShopOfferRow extends StatelessWidget {
  const _ShopOfferRow({
    required this.tooltipHostKey,
    required this.item,
    required this.canAfford,
    required this.canBuyMorePerks,
    required this.onTap,
    required this.onBuyTap,
  });

  final GlobalKey tooltipHostKey;
  final ShopItem item;
  final bool canAfford;
  final bool canBuyMorePerks;
  final ValueChanged<Rect> onTap;
  final VoidCallback onBuyTap;

  @override
  Widget build(BuildContext context) {
    final rowKey = GlobalKey();
    final isBuyDisabled = item.purchased || !canAfford || !canBuyMorePerks;
    final buttonText = item.purchased
        ? 'Owned'
        : !canBuyMorePerks
        ? 'Full'
        : 'Buy \$${item.perk.price}';

    return MouseRegion(
      onEnter: (_) => onTap(_resolveTooltipAnchorRect(rowKey, tooltipHostKey)),
      child: GestureDetector(
        onTap: () => onTap(_resolveTooltipAnchorRect(rowKey, tooltipHostKey)),
        child: Row(
          key: rowKey,
          children: [
            Expanded(
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEDFF0),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF390957),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(4),
                        ),
                      ),
                      child: Center(
                        child: PerkLogo(
                          size: 24,
                          svgAssetPath: item.perk.svgAssetPath,
                          icon: item.perk.icon,
                          semanticLabel: item.perk.name,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          item.perk.name,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: isBuyDisabled ? null : onBuyTap,
              child: Container(
                width: 72,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: item.purchased
                      ? const Color(0xFF8D8D8D)
                      : canAfford
                      ? (canBuyMorePerks
                            ? const Color(0xFFF0BE49)
                            : const Color(0xFF8D8D8D))
                      : const Color(0xFFB57979),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShopOwnedPerksPanel extends StatelessWidget {
  const ShopOwnedPerksPanel({
    super.key,
    required this.width,
    required this.height,
    required this.perks,
    required this.onSellTap,
  });

  final double width;
  final double height;
  final List<Perk> perks;
  final ValueChanged<String> onSellTap;

  @override
  Widget build(BuildContext context) {
    final perkHeaderHeight = height * 0.135;

    return SizedBox(
      width: width,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: perkHeaderHeight,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFBB0D64),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Text(
              'PERKS ${perks.length}/3',
              style: TextStyle(
                color: Colors.white,
                fontSize: width * 0.09,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            constraints: BoxConstraints(maxHeight: height),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            decoration: BoxDecoration(
              color: const Color(0x66565A88),
              border: Border.all(color: const Color(0xFF3D285B), width: 1.2),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(8),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: perks.isEmpty
                    ? [
                        _EmptySectionCard(
                          height: height,
                          message: 'No owned perks\nfor this run',
                        ),
                      ]
                    : perks
                          .map(
                            (perk) => Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: _PerkInfoCard(
                                perk: perk,
                                textFontSize: width * 0.046,
                                trailing: GestureDetector(
                                  onTap: () => onSellTap(perk.id),
                                  child: Container(
                                    width: 48,
                                    height: 28,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD91C74),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Sell',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopEmptyState extends StatelessWidget {
  const _ShopEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: const Color(0xFFC5C2D1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF350B58),
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class PerkStatusOverlay extends StatelessWidget {
  const PerkStatusOverlay({
    super.key,
    required this.data,
    required this.onDismiss,
  });

  final HintTooltipData data;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    const pointerSize = 12.0;
    const gap = 4.0;
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onDismiss,
            ),
          ),
          IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bubbleWidth = math.min(
                  260.0,
                  constraints.maxWidth * 0.34,
                );
                final desiredHeight =
                    58.0 +
                    (data.text.split('\n').length * 18.0) +
                    (data.title == null ? 0.0 : 26.0);
                final bubbleHeight = desiredHeight.clamp(72.0, 180.0);
                if (data.placement == HintTooltipPlacement.left) {
                  final left = math.max(
                    8.0,
                    data.anchorRect.left - bubbleWidth - pointerSize - gap,
                  );
                  final top = (data.anchorRect.center.dy - (bubbleHeight / 2))
                      .clamp(8.0, constraints.maxHeight - bubbleHeight - 8.0)
                      .toDouble();
                  final pointerTop =
                      (data.anchorRect.center.dy - top - (pointerSize / 2))
                          .clamp(10.0, bubbleHeight - 22.0)
                          .toDouble();
                  return Stack(
                    children: [
                      Positioned(
                        left: left,
                        top: top,
                        child: _HintBubble(
                          width: bubbleWidth,
                          minHeight: bubbleHeight,
                          title: data.title ?? 'PERK STATUS',
                          text: data.text,
                          alignment: CrossAxisAlignment.start,
                        ),
                      ),
                      Positioned(
                        left: left + bubbleWidth,
                        top: top + pointerTop,
                        child: CustomPaint(
                          size: const Size(pointerSize, pointerSize),
                          painter: _SidePointerPainter(),
                        ),
                      ),
                    ],
                  );
                }

                final left = (data.anchorRect.center.dx - (bubbleWidth / 2))
                    .clamp(8.0, constraints.maxWidth - bubbleWidth - 8.0)
                    .toDouble();
                final top = math.max(
                  8.0,
                  data.anchorRect.top - bubbleHeight - pointerSize - gap,
                );
                final pointerLeft =
                    (data.anchorRect.center.dx - left - (pointerSize / 2))
                        .clamp(12.0, bubbleWidth - 24.0)
                        .toDouble();
                return Stack(
                  children: [
                    Positioned(
                      left: left,
                      top: top,
                      child: _HintBubble(
                        width: bubbleWidth,
                        minHeight: bubbleHeight,
                        title: data.title ?? 'PERK STATUS',
                        text: data.text,
                        alignment: CrossAxisAlignment.center,
                      ),
                    ),
                    Positioned(
                      left: left + pointerLeft,
                      top: top + bubbleHeight,
                      child: CustomPaint(
                        size: const Size(pointerSize, pointerSize),
                        painter: _BottomPointerPainter(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HintBubble extends StatelessWidget {
  const _HintBubble({
    required this.width,
    required this.minHeight,
    required this.title,
    required this.text,
    required this.alignment,
  });

  final double width;
  final double minHeight;
  final String title;
  final String text;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFCECECE),
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignment,
        children: [
          Text(
            title,
            textAlign: alignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.left,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            text,
            textAlign: alignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.left,
            style: const TextStyle(
              color: Color(0xFF1F1F1F),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _SidePointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFCECECE);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0xFFCECECE);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SquareActionKey extends StatelessWidget {
  const SquareActionKey({
    super.key,
    required this.color,
    required this.icon,
    required this.onTap,
    required this.width,
    required this.height,
    required this.iconSize,
  });

  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final double width;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }
}

class CalcKey extends StatelessWidget {
  const CalcKey({
    super.key,
    required this.label,
    required this.color,
    required this.foregroundColor,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: label.isEmpty ? null : onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: label.isEmpty ? color.withAlpha(153) : color,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: foregroundColor,
            fontWeight: FontWeight.w900,
            fontSize: label == '()' ? 17 : 18,
          ),
        ),
      ),
    );
  }
}

class SideSlot extends StatelessWidget {
  const SideSlot({
    super.key,
    required this.color,
    required this.label,
    required this.size,
    this.onTap,
  });

  final Color color;
  final String label;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: label.isEmpty ? null : onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: label.isEmpty ? color.withAlpha(96) : color,
          borderRadius: BorderRadius.circular(5),
        ),
        child: label.isEmpty
            ? null
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
      ),
    );
  }
}

class PerksPanel extends StatelessWidget {
  const PerksPanel({
    super.key,
    required this.width,
    required this.height,
    this.tooltipHostKey,
    this.desiredOperatorPanelHeight,
    this.desiredOperatorTopOffset,
    required this.slotColor,
    required this.activePerks,
    required this.unlockedExtraOperators,
    required this.onPerkTap,
    required this.onOperatorTap,
  });

  final double width;
  final double height;
  final GlobalKey? tooltipHostKey;
  final double? desiredOperatorPanelHeight;
  final double? desiredOperatorTopOffset;
  final Color slotColor;
  final List<String> activePerks;
  final List<GameOperator> unlockedExtraOperators;
  final void Function(String perkName, Rect anchorRect) onPerkTap;
  final ValueChanged<String> onOperatorTap;

  @override
  Widget build(BuildContext context) {
    final unlockedExtraOperatorSymbols = unlockedExtraOperators
        .map((operator) => operator.symbol)
        .toList(growable: false);

    return SizedBox(
      width: width,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final headerHeight = constraints.maxHeight * 0.118;
          final perkSectionGap = constraints.maxHeight < 330 ? 8.0 : 10.0;
          final perkBodyVerticalPadding = constraints.maxHeight < 330
              ? 16.0
              : 20.0;
          final perkBodyHorizontalPadding = constraints.maxHeight < 330
              ? 8.0
              : 10.0;
          final perkCardGap = activePerks.length >= 3 ? 4.0 : 6.0;
          final defaultOperatorPanelHeight = (constraints.maxHeight * 0.38)
              .clamp(120.0, 168.0);
          final minPerkSectionHeight = constraints.maxHeight < 330
              ? 92.0
              : 104.0;
          final availableOperatorHeight =
              constraints.maxHeight -
              headerHeight -
              perkSectionGap -
              minPerkSectionHeight;
          final operatorPanelHeight = math
              .min(
                desiredOperatorPanelHeight ?? defaultOperatorPanelHeight,
                availableOperatorHeight,
              )
              .clamp(112.0, constraints.maxHeight);
          final desiredPerkSectionHeight = desiredOperatorTopOffset == null
              ? null
              : (desiredOperatorTopOffset! - headerHeight - perkSectionGap);
          final perkSectionHeight =
              (desiredPerkSectionHeight ??
                      (constraints.maxHeight -
                          headerHeight -
                          perkSectionGap -
                          operatorPanelHeight))
                  .clamp(
                    minPerkSectionHeight,
                    constraints.maxHeight -
                        headerHeight -
                        perkSectionGap -
                        operatorPanelHeight,
                  );
          final listHeight = perkSectionHeight - perkBodyVerticalPadding;
          const visibleCardCount = 3;
          final perkCardHeight =
              ((listHeight - (perkCardGap * (visibleCardCount - 1))) /
                      visibleCardCount)
                  .clamp(28.0, 38.0);
          final perkFontSize = (perkCardHeight * 0.28).clamp(10.0, 13.0);

          return Column(
            children: [
              Container(
                width: double.infinity,
                height: headerHeight,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFBB0D64),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: Text(
                  'PERKS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: width * 0.105,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(
                height: perkSectionHeight,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    perkBodyHorizontalPadding,
                    10,
                    perkBodyHorizontalPadding,
                    perkBodyVerticalPadding - 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x66565A88),
                    border: Border.all(
                      color: const Color(0xFF3D285B),
                      width: 1.2,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(8),
                    ),
                  ),
                  child: activePerks.isEmpty
                      ? _EmptySectionCard(
                          height: height,
                          message: 'No active perks\nin this run',
                        )
                      : ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: activePerks.length,
                          itemBuilder: (context, index) {
                            final cardKey = GlobalKey();
                            final perk = _perkByName(activePerks[index]);
                            final tooltipText =
                                perk?.description ?? activePerks[index];
                            final hostKey = tooltipHostKey ?? cardKey;
                            return MouseRegion(
                              onEnter: (_) => onPerkTap(
                                tooltipText,
                                _resolveTooltipAnchorRect(cardKey, hostKey),
                              ),
                              child: GestureDetector(
                                onTap: () => onPerkTap(
                                  tooltipText,
                                  _resolveTooltipAnchorRect(cardKey, hostKey),
                                ),
                                child: _PerkInfoCard(
                                  key: cardKey,
                                  perk: perk,
                                  fallbackName: activePerks[index],
                                  textFontSize: perkFontSize,
                                  height: perkCardHeight,
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (_, _) =>
                              SizedBox(height: perkCardGap),
                        ),
                ),
              ),
              SizedBox(height: perkSectionGap),
              SizedBox(
                height: operatorPanelHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final slotGap = (constraints.maxHeight < 140 ? 8.0 : 10.0)
                        .floorToDouble();
                    final panelPadding = constraints.maxHeight < 140
                        ? 12.0
                        : 11.0;
                    final slotSize =
                        math
                            .min(
                              42 * (constraints.maxWidth / 168),
                              math.min(
                                (constraints.maxWidth -
                                        (panelPadding * 2) -
                                        (slotGap * 2)) /
                                    3,
                                (constraints.maxHeight -
                                        (panelPadding * 2) -
                                        (slotGap * 2)) /
                                    3,
                              ),
                            )
                            .clamp(12.0, 48.0)
                            .floorToDouble() -
                        1;

                    return Container(
                      key: const Key('extra_operator_panel'),
                      padding: EdgeInsets.all(panelPadding),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F2F34),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFB5B5B5),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: (slotSize * 3) + (slotGap * 2),
                          height: (slotSize * 3) + (slotGap * 2),
                          child: Column(
                            children: [
                              for (int row = 0; row < 3; row++) ...[
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (int col = 0; col < 3; col++) ...[
                                      SideSlot(
                                        color: slotColor,
                                        label: _operatorAt(
                                          unlockedExtraOperatorSymbols,
                                          row * 3 + col,
                                        ),
                                        size: slotSize,
                                        onTap:
                                            _operatorAt(
                                              unlockedExtraOperatorSymbols,
                                              row * 3 + col,
                                            ).isEmpty
                                            ? null
                                            : () => onOperatorTap(
                                                _operatorAt(
                                                  unlockedExtraOperatorSymbols,
                                                  row * 3 + col,
                                                ),
                                              ),
                                      ),
                                      if (col < 2) SizedBox(width: slotGap),
                                    ],
                                  ],
                                ),
                                if (row < 2) SizedBox(height: slotGap),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _operatorAt(List<String> operators, int index) {
    if (index >= operators.length) {
      return '';
    }
    return toDisplayOperator(operators[index]);
  }
}

Perk? _perkByName(String name) {
  for (final perk in perkCatalog) {
    if (perk.name == name) {
      return perk;
    }
  }
  return null;
}

class _PerkInfoCard extends StatelessWidget {
  const _PerkInfoCard({
    super.key,
    required this.textFontSize,
    this.perk,
    this.fallbackName,
    this.height,
    this.trailing,
  });

  final Perk? perk;
  final String? fallbackName;
  final double textFontSize;
  final double? height;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? 44.0;
    final label = perk?.name ?? fallbackName ?? '';

    return Container(
      height: effectiveHeight,
      decoration: BoxDecoration(
        color: const Color(0xFFF0E8F2),
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = (effectiveHeight * 0.56).clamp(16.0, 24.0);
          final iconBoxWidth = (effectiveHeight * 1.15)
              .clamp(32.0, 44.0)
              .clamp(0.0, constraints.maxWidth * 0.36);
          final horizontalPadding = constraints.maxWidth < 90 ? 4.0 : 8.0;

          return Row(
            children: [
              Container(
                width: iconBoxWidth,
                height: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF390957),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(5),
                  ),
                ),
                child: Center(
                  child: perk == null
                      ? const SizedBox.shrink()
                      : PerkLogo(
                          size: iconSize,
                          svgAssetPath: perk!.svgAssetPath,
                          icon: perk!.icon,
                          semanticLabel: perk!.name,
                        ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF221726),
                      fontSize: textFontSize,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: trailing!,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  const _EmptySectionCard({required this.height, required this.message});

  final double height;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFA4A4A4),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: height * 0.022,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

class _ObjectiveRewardText extends StatelessWidget {
  const _ObjectiveRewardText({
    required this.value,
    required this.fontSize,
    required this.crossedOut,
  });

  final String value;
  final double fontSize;
  final bool crossedOut;

  @override
  Widget build(BuildContext context) {
    const textColor = Color(0xFFF7E95F);
    final text = Text(
      value,
      style: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
      ),
    );
    if (!crossedOut || value.isEmpty) {
      return text;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        text,
        FractionallySizedBox(
          widthFactor: 0.92,
          child: Container(
            height: 2.4,
            decoration: BoxDecoration(
              color: textColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ],
    );
  }
}

String formatTime(int remainingTimeSeconds, int timeLimitSeconds) {
  if (timeLimitSeconds <= 0) {
    return '--:--';
  }

  final minutes = remainingTimeSeconds ~/ 60;
  final seconds = remainingTimeSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

Rect _resolveTooltipAnchorRect(GlobalKey itemKey, GlobalKey hostKey) {
  final itemBox = itemKey.currentContext?.findRenderObject() as RenderBox?;
  final hostBox = hostKey.currentContext?.findRenderObject() as RenderBox?;
  if (itemBox == null || hostBox == null) {
    return Rect.zero;
  }

  final topLeft = itemBox.localToGlobal(Offset.zero, ancestor: hostBox);
  return topLeft & itemBox.size;
}

List<List<String>> buildGameplayKeys(
  List<int> availableNumbers,
  List<String> availableOperators,
) {
  final numbers = availableNumbers.map((number) => '$number').toList();
  final operators = availableOperators.map(toDisplayOperator).toList();
  return [
    [
      _valueAt(numbers, 0),
      _valueAt(numbers, 1),
      _valueAt(numbers, 2),
      _valueAt(operators, 0),
      _valueAt(operators, 1),
    ],
    [
      _valueAt(numbers, 3),
      _valueAt(numbers, 4),
      _valueAt(numbers, 5),
      _valueAt(numbers, 9),
      _valueAt(operators, 2),
    ],
    [
      _valueAt(numbers, 6),
      _valueAt(numbers, 7),
      _valueAt(numbers, 8),
      _valueAt(operators, 3),
      _valueAt(operators, 4),
    ],
  ];
}

String toDisplayOperator(String value) {
  return switch (value) {
    '*' => 'X',
    '/' => '÷',
    _ => value,
  };
}

String _valueAt(List<String> values, int index) {
  if (index >= values.length) {
    return '';
  }
  return values[index];
}

Color resolveKeyColor(String label, CalculatorOption calculator) {
  const operationLabels = {'+', '-', 'X', '÷', '^', '%', '!', '√'};
  if (operationLabels.contains(label)) {
    return calculator.operationKeyColor;
  }
  if (label == '()') {
    return calculator.utilityKeyColor;
  }
  return calculator.numberKeyColor;
}

Color resolveKeyTextColor(String label) {
  const whiteLabels = {'+', '-', 'X', '÷', '^', '√', '%', '!'};
  return whiteLabels.contains(label) ? Colors.white : const Color(0xFF2E2E2E);
}
