import 'package:flutter/material.dart';

import '../core/game/game_state.dart';
import '../core/game/perk.dart';
import '../models/game_models.dart';
import '../widgets/game_widgets.dart';
import '../widgets/shared/background_layer.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.calculator,
    required this.difficulty,
    required this.gameState,
    required this.onReturnToMenu,
    required this.onBuyItemTap,
    required this.onSellOwnedPerkTap,
    required this.onRerollTap,
    required this.onNextRoundTap,
  });

  final CalculatorOption calculator;
  final DifficultyOption difficulty;
  final GameState gameState;
  final VoidCallback onReturnToMenu;
  final ValueChanged<String> onBuyItemTap;
  final ValueChanged<String> onSellOwnedPerkTap;
  final VoidCallback onRerollTap;
  final VoidCallback onNextRoundTap;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ShopItem? _selectedOffer;
  HintTooltipData? _activeOfferHint;
  final GlobalKey _tooltipHostKey = GlobalKey();

  @override
  void didUpdateWidget(covariant ShopScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedOffer == null) {
      return;
    }
    final stillExists = widget.gameState.shopInventory.any(
      (offer) => offer.id == _selectedOffer!.id,
    );
    if (!stillExists) {
      _selectedOffer = null;
      _activeOfferHint = null;
    }
  }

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
                    difficulty: widget.difficulty,
                    stage: widget.gameState.currentStage,
                    target: widget.gameState.target,
                    remainingLives: widget.gameState.remainingLives,
                    maxLives: widget.gameState.maxLives,
                    remainingTimeSeconds: widget.gameState.remainingTimeSeconds,
                    timeLimitSeconds: widget.gameState.timeLimitSeconds,
                    isBossStage: widget.gameState.isBossStage,
                    bonusObjectives: widget.gameState.bonusObjectives,
                    activeBonusObjectives:
                        widget.gameState.activeBonusObjectives,
                    onMenuTap: widget.onReturnToMenu,
                    money: widget.gameState.money,
                  ),
                  SizedBox(width: panelGap),
                  SizedBox(
                    width: centerWidth,
                    child: Padding(
                      padding: EdgeInsets.only(top: height * (68 / 360)),
                      child: ShopCenterPanel(
                        tooltipHostKey: _tooltipHostKey,
                        money: widget.gameState.money,
                        rerollCost: widget.gameState.shopRerollCost,
                        offers: widget.gameState.shopInventory,
                        ownedPerkCount: widget.gameState.ownedPerks.length,
                        onOfferTap: (offer, anchorRect) {
                          setState(() {
                            _selectedOffer = offer;
                            _activeOfferHint = HintTooltipData(
                              title: offer.perk.name,
                              text: offer.perk.description,
                              anchorRect: anchorRect,
                            );
                          });
                        },
                        onRerollTap: widget.onRerollTap,
                        onBuyTap: widget.onBuyItemTap,
                        onNextRoundTap: widget.onNextRoundTap,
                      ),
                    ),
                  ),
                  SizedBox(width: panelGap),
                  SizedBox(
                    width: rightPanelWidth,
                    child: ShopOwnedPerksPanel(
                      width: rightPanelWidth,
                      height: height * (240 / 360),
                      perks: widget.gameState.ownedPerks,
                      onSellTap: widget.onSellOwnedPerkTap,
                    ),
                  ),
                ],
              ),
            ),
            if (_activeOfferHint != null)
              PerkStatusOverlay(
                data: _activeOfferHint!,
                onDismiss: () {
                  setState(() {
                    _activeOfferHint = null;
                  });
                },
              ),
          ],
        );
      },
    );
  }
}
