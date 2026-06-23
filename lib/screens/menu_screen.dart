import 'package:flutter/material.dart';

import '../core/save/game_save_data.dart';
import '../models/game_models.dart';
import '../widgets/menu_widgets.dart';
import '../widgets/shared/background_layer.dart';
import '../widgets/shared/math_mark.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.showGamePopup,
    required this.showSettingsPopup,
    required this.showCollectionsPopup,
    required this.activeTab,
    required this.collectionTab,
    required this.calculator,
    required this.difficulty,
    required this.savedGameData,
    required this.selectedCollectionPerk,
    required this.selectedCollectionCalculator,
    required this.collectionPerks,
    required this.collectionCalculators,
    required this.ownedCollectionPerkIds,
    required this.onPlayTap,
    required this.onSettingsTap,
    required this.onCollectionTap,
    required this.onQuitTap,
    required this.onSelectNewGame,
    required this.onSelectSavedGame,
    required this.onSelectCollectionPerksTab,
    required this.onSelectCollectionCalculatorsTab,
    required this.onCollectionPerkTap,
    required this.onCollectionCalculatorTap,
    required this.onClearCollectionSelection,
    required this.onPreviousCalculator,
    required this.onNextCalculator,
    required this.onPreviousDifficulty,
    required this.onNextDifficulty,
    required this.onPopupBackTap,
    required this.onPopupPlayTap,
    required this.soundOn,
    required this.animationOn,
    required this.onSoundChanged,
    required this.onAnimationChanged,
    required this.onSettingsSaveTap,
    required this.onSettingsBackTap,
  });

  final bool showGamePopup;
  final bool showSettingsPopup;
  final bool showCollectionsPopup;
  final MenuTab activeTab;
  final CollectionTab collectionTab;
  final CalculatorOption calculator;
  final DifficultyOption difficulty;
  final GameSaveData? savedGameData;
  final PerkOption? selectedCollectionPerk;
  final CalculatorOption? selectedCollectionCalculator;
  final List<PerkOption> collectionPerks;
  final List<CalculatorOption> collectionCalculators;
  final List<String> ownedCollectionPerkIds;
  final VoidCallback onPlayTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onCollectionTap;
  final VoidCallback onQuitTap;
  final VoidCallback onSelectNewGame;
  final VoidCallback onSelectSavedGame;
  final VoidCallback onSelectCollectionPerksTab;
  final VoidCallback onSelectCollectionCalculatorsTab;
  final ValueChanged<PerkOption> onCollectionPerkTap;
  final ValueChanged<CalculatorOption> onCollectionCalculatorTap;
  final VoidCallback onClearCollectionSelection;
  final VoidCallback onPreviousCalculator;
  final VoidCallback onNextCalculator;
  final VoidCallback onPreviousDifficulty;
  final VoidCallback onNextDifficulty;
  final VoidCallback onPopupBackTap;
  final VoidCallback onPopupPlayTap;
  final bool soundOn;
  final bool animationOn;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<bool> onAnimationChanged;
  final VoidCallback onSettingsSaveTap;
  final VoidCallback onSettingsBackTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final titleSize = width * 0.053;
        final panelWidth = width * (516 / 756);
        final panelHeight = height * (80 / 360);

        return Stack(
          fit: StackFit.expand,
          children: [
            const BackgroundLayer(),
            Positioned(
              top: height * 0.11,
              left: 0,
              right: 0,
              child: MathMark(size: width * 0.19),
            ),
            Positioned(
              top: height * 0.31,
              left: 0,
              right: 0,
              child: Text(
                'KALKULATRO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                  shadows: const [
                    Shadow(
                      color: Color(0xFF2A0B39),
                      blurRadius: 0,
                      offset: Offset(4, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: (width - panelWidth) / 2,
              right: (width - panelWidth) / 2,
              bottom: height * 0.085,
              child: MenuPanel(
                width: panelWidth,
                height: panelHeight,
                onPlayTap: onPlayTap,
                onSettingsTap: onSettingsTap,
                onCollectionTap: onCollectionTap,
                onQuitTap: onQuitTap,
              ),
            ),
            if (showGamePopup) ...[
              const ModalBarrier(dismissible: false, color: Color(0x59000000)),
              Center(
                child: GamePopup(
                  activeTab: activeTab,
                  calculator: calculator,
                  difficulty: difficulty,
                  savedGameData: savedGameData,
                  onSelectNewGame: onSelectNewGame,
                  onSelectSavedGame: onSelectSavedGame,
                  onPreviousCalculator: onPreviousCalculator,
                  onNextCalculator: onNextCalculator,
                  onPreviousDifficulty: onPreviousDifficulty,
                  onNextDifficulty: onNextDifficulty,
                  onBackTap: onPopupBackTap,
                  onPlayTap: onPopupPlayTap,
                ),
              ),
            ],
            if (showSettingsPopup) ...[
              const ModalBarrier(dismissible: false, color: Color(0x59000000)),
              Center(
                child: SettingsPopup(
                  soundOn: soundOn,
                  animationOn: animationOn,
                  onSoundChanged: onSoundChanged,
                  onAnimationChanged: onAnimationChanged,
                  onSaveTap: onSettingsSaveTap,
                  onBackTap: onSettingsBackTap,
                ),
              ),
            ],
            if (showCollectionsPopup) ...[
              const ModalBarrier(dismissible: false, color: Color(0x59000000)),
              Center(
                child: CollectionsPopup(
                  activeTab: collectionTab,
                  selectedPerk: selectedCollectionPerk,
                  selectedCalculator: selectedCollectionCalculator,
                  perks: collectionPerks,
                  calculators: collectionCalculators,
                  ownedPerkIds: ownedCollectionPerkIds,
                  selectedCalculatorType: calculator.type,
                  savedCalculatorType: savedGameData?.selectedCalculator,
                  onSelectPerksTab: onSelectCollectionPerksTab,
                  onSelectCalculatorsTab: onSelectCollectionCalculatorsTab,
                  onPerkTap: onCollectionPerkTap,
                  onCalculatorTap: onCollectionCalculatorTap,
                  onClearSelection: onClearCollectionSelection,
                  onBackTap: onSettingsBackTap,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
