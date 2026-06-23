import 'package:flutter/material.dart';

import '../core/game/game_operator.dart';
import '../core/game/game_state.dart';
import '../models/game_models.dart';
import '../widgets/game_widgets.dart';
import '../widgets/shared/background_layer.dart';

class BossRewardScreen extends StatelessWidget {
  const BossRewardScreen({
    super.key,
    required this.calculator,
    required this.difficulty,
    required this.gameState,
    required this.onReturnToMenu,
    required this.onSelectRewardTap,
  });

  final CalculatorOption calculator;
  final DifficultyOption difficulty;
  final GameState gameState;
  final VoidCallback onReturnToMenu;
  final ValueChanged<String> onSelectRewardTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final horizontalInset = width * (32 / 756);
        final sidebarWidth = width * (188 / 756);
        final centerWidth = width * (272 / 756);
        final rightPanelWidth = width * (168 / 756);
        final panelGap = width * (32 / 756);

        return Stack(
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
                      padding: EdgeInsets.only(top: height * (68 / 360)),
                      child: _BossRewardPanel(
                        rewards: gameState.pendingBossRewards,
                        onSelectRewardTap: onSelectRewardTap,
                      ),
                    ),
                  ),
                  SizedBox(width: panelGap),
                  SizedBox(
                    width: rightPanelWidth,
                    child: ShopOwnedPerksPanel(
                      width: rightPanelWidth,
                      height: height * (240 / 360),
                      perks: gameState.ownedPerks,
                      onSellTap: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BossRewardPanel extends StatelessWidget {
  const _BossRewardPanel({
    required this.rewards,
    required this.onSelectRewardTap,
  });

  final List<GameOperator> rewards;
  final ValueChanged<String> onSelectRewardTap;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: const Text(
              'BOSS REWARD',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            child: Column(
              children: [
                const Text(
                  'Choose one operator to unlock for the next rounds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                for (final reward in rewards) ...[
                  _BossRewardCard(
                    reward: reward,
                    onChooseTap: () => onSelectRewardTap(reward.id),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BossRewardCard extends StatelessWidget {
  const _BossRewardCard({required this.reward, required this.onChooseTap});

  final GameOperator reward;
  final VoidCallback onChooseTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEDFF0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF390957),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              reward.symbol,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.label,
                  style: const TextStyle(
                    color: Color(0xFF221726),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reward.description,
                  style: const TextStyle(
                    color: Color(0xFF4E3B5A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onChooseTap,
            child: Container(
              width: 74,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF74C7A6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Choose',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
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
