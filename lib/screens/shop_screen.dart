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
    required this.onRerollTap,
    required this.onNextRoundTap,
  });

  final CalculatorOption calculator;
  final DifficultyOption difficulty;
  final GameState gameState;
  final VoidCallback onReturnToMenu;
  final ValueChanged<String> onBuyItemTap;
  final VoidCallback onRerollTap;
  final VoidCallback onNextRoundTap;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ShopItem? _selectedOffer;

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
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          fit: StackFit.expand,
          children: [
            const BackgroundLayer(),
            Padding(
              padding: EdgeInsets.fromLTRB(width * 0.01, 0, width * 0.012, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GameSidebar(
                    width: width * 0.255,
                    height: height,
                    difficulty: widget.difficulty,
                    stage: widget.gameState.currentStage,
                    target: widget.gameState.target,
                    remainingLives: widget.gameState.remainingLives,
                    maxLives: widget.gameState.maxLives,
                    remainingTimeSeconds: widget.gameState.remainingTimeSeconds,
                    timeLimitSeconds: widget.gameState.timeLimitSeconds,
                    bonusObjectives: widget.gameState.bonusObjectives,
                    activeBonusObjectives:
                        widget.gameState.activeBonusObjectives,
                    onMenuTap: widget.onReturnToMenu,
                    money: widget.gameState.money,
                  ),
                  SizedBox(width: width * 0.015),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: height * 0.045,
                        bottom: height * 0.035,
                      ),
                      child: ShopCenterPanel(
                        money: widget.gameState.money,
                        rerollCost: widget.gameState.shopRerollCost,
                        offers: widget.gameState.shopInventory,
                        selectedOffer: _selectedOffer,
                        onOfferTap: (offer) {
                          setState(() {
                            _selectedOffer = offer;
                          });
                        },
                        onRerollTap: widget.onRerollTap,
                        onBuyTap: widget.onBuyItemTap,
                        onNextRoundTap: widget.onNextRoundTap,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.015),
                  Padding(
                    padding: EdgeInsets.only(
                      top: height * 0.006,
                      bottom: height * 0.035,
                    ),
                    child: ShopOwnedPerksPanel(
                      width: width * 0.235,
                      height: height * 0.8,
                      perks: widget.gameState.ownedPerks
                          .map((perk) => perk.name)
                          .toList(growable: false),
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
