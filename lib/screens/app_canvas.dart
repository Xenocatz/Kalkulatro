import 'package:flutter/material.dart';

import '../core/game/game_controller.dart';
import '../core/game/game_status.dart';
import '../core/save/game_save_data.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../widgets/game_widgets.dart';
import 'boss_reward_screen.dart';
import 'game_screen.dart';
import 'menu_screen.dart';
import 'shop_screen.dart';

class AppCanvas extends StatefulWidget {
  const AppCanvas({super.key});

  @override
  State<AppCanvas> createState() => _AppCanvasState();
}

class _AppCanvasState extends State<AppCanvas> {
  late final GameController _gameController;
  AppScreen _screen = AppScreen.menu;
  bool _showGamePopup = false;
  bool _showSettingsPopup = false;
  bool _showCollectionsPopup = false;
  MenuTab _activeTab = MenuTab.newGame;
  CollectionTab _collectionTab = CollectionTab.perks;
  int _selectedCalculatorIndex = 0;
  int _selectedDifficultyIndex = 1;
  int? _selectedCollectionPerkIndex;
  int? _selectedCollectionCalculatorIndex;
  String? _activePerkText;
  GameSaveData? _savedGameData;
  bool _soundOn = true;
  bool _animationOn = false;

  @override
  void initState() {
    super.initState();
    _gameController = GameController()..addListener(_handleGameStateChanged);
    _refreshSavedGameData();
  }

  CalculatorOption get _selectedCalculator =>
      calculatorOptions[_selectedCalculatorIndex];

  DifficultyOption get _selectedDifficulty =>
      difficultyOptions[_selectedDifficultyIndex];
  CalculatorOption get _displayedPopupCalculator {
    if (_activeTab == MenuTab.savedGame && _savedGameData != null) {
      return calculatorOptions.firstWhere(
        (option) => option.type == _savedGameData!.selectedCalculator,
        orElse: () => _selectedCalculator,
      );
    }
    return _selectedCalculator;
  }

  bool get _showPauseMenu => _gameController.state.phase == GamePhase.paused;

  PerkOption? get _selectedCollectionPerk =>
      _selectedCollectionPerkIndex == null
      ? null
      : collectionPerks[_selectedCollectionPerkIndex!];
  CalculatorOption? get _selectedCollectionCalculator =>
      _selectedCollectionCalculatorIndex == null
      ? null
      : calculatorOptions[_selectedCollectionCalculatorIndex!];

  void _handleGameStateChanged() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _refreshSavedGameData() async {
    final saveData = await _gameController.loadSavedGameData();
    if (!mounted) {
      return;
    }
    setState(() {
      _savedGameData = saveData;
    });
  }

  void _openPopup() {
    _refreshSavedGameData();
    setState(() {
      _showGamePopup = true;
      _showSettingsPopup = false;
      _showCollectionsPopup = false;
      _activeTab = MenuTab.newGame;
    });
  }

  void _closePopup() {
    setState(() {
      _showGamePopup = false;
    });
  }

  void _openSettings() {
    setState(() {
      _showSettingsPopup = true;
      _showGamePopup = false;
      _showCollectionsPopup = false;
    });
  }

  void _closeSettings() {
    setState(() {
      _showSettingsPopup = false;
    });
  }

  void _openCollections() {
    setState(() {
      _showCollectionsPopup = true;
      _showGamePopup = false;
      _showSettingsPopup = false;
      _selectedCollectionPerkIndex = null;
      _selectedCollectionCalculatorIndex = null;
    });
  }

  void _closeCollections() {
    setState(() {
      _showCollectionsPopup = false;
    });
  }

  void _changeCalculator(int delta) {
    setState(() {
      final length = calculatorOptions.length;
      _selectedCalculatorIndex =
          (_selectedCalculatorIndex + delta + length) % length;
    });
  }

  void _changeDifficulty(int delta) {
    setState(() {
      final length = difficultyOptions.length;
      _selectedDifficultyIndex =
          (_selectedDifficultyIndex + delta + length) % length;
    });
  }

  Future<void> _startGame() async {
    if (_activeTab == MenuTab.savedGame) {
      final restored = await _gameController.restoreSavedGame();
      if (!restored || !mounted) {
        return;
      }
      final savedCalculator = calculatorOptions.indexWhere(
        (option) => option.type == _gameController.state.selectedCalculator,
      );
      setState(() {
        if (savedCalculator != -1) {
          _selectedCalculatorIndex = savedCalculator;
        }
        _showGamePopup = false;
        _showSettingsPopup = false;
        _showCollectionsPopup = false;
        _screen = switch (_gameController.state.phase) {
          GamePhase.shop => AppScreen.shop,
          GamePhase.bossReward => AppScreen.bossReward,
          _ => AppScreen.game,
        };
        _activePerkText = null;
      });
      return;
    }

    await _gameController.deleteSavedGame();
    _gameController.startGame(
      difficulty: _selectedDifficulty,
      selectedCalculator: _selectedCalculator.type,
    );
    await _refreshSavedGameData();
    if (!mounted) {
      return;
    }
    setState(() {
      _showGamePopup = false;
      _showSettingsPopup = false;
      _showCollectionsPopup = false;
      _screen = AppScreen.game;
      _activePerkText = null;
    });
  }

  void _returnToMenu() {
    setState(() {
      _screen = AppScreen.menu;
      _activePerkText = null;
    });
  }

  void _openPauseMenu() {
    _gameController.openPauseMenu();
  }

  void _resumeGame() {
    _gameController.resumeGame();
  }

  Future<void> _saveAndQuit() async {
    await _gameController.saveAndQuit();
    await _refreshSavedGameData();
    if (!mounted) {
      return;
    }
    _returnToMenu();
  }

  Future<void> _quitWithoutSaving() async {
    _gameController.quitWithoutSaving();
    await _refreshSavedGameData();
    if (!mounted) {
      return;
    }
    _returnToMenu();
  }

  void _openShop() {
    _gameController.continueFromRoundCompletion();
    _refreshSavedGameData();
    setState(() {
      _screen = switch (_gameController.state.phase) {
        GamePhase.bossReward => AppScreen.bossReward,
        GamePhase.shop => AppScreen.shop,
        _ => AppScreen.game,
      };
      _activePerkText = null;
    });
  }

  void _startNextRoundFromShop() {
    _gameController.startNextRound();
    _refreshSavedGameData();
    setState(() {
      _screen = AppScreen.game;
    });
  }

  void _buyShopItem(String itemId) {
    _gameController.buyShopItem(itemId);
    _refreshSavedGameData();
  }

  void _sellOwnedPerk(String perkId) {
    _gameController.sellOwnedPerk(perkId);
    _refreshSavedGameData();
  }

  void _rerollShop() {
    _gameController.rerollShopInventory();
    _refreshSavedGameData();
  }

  void _selectBossReward(String operatorId) {
    _gameController.selectBossOperatorReward(operatorId);
    _refreshSavedGameData();
    setState(() {
      _screen = AppScreen.shop;
    });
  }

  void _selectPerk(String description) {
    setState(() {
      _activePerkText = description;
    });
  }

  void _clearPerkOverlay() {
    setState(() {
      _activePerkText = null;
    });
  }

  @override
  void dispose() {
    _gameController
      ..removeListener(_handleGameStateChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          switch (_screen) {
            AppScreen.menu => MenuScreen(
              showGamePopup: _showGamePopup,
              showSettingsPopup: _showSettingsPopup,
              showCollectionsPopup: _showCollectionsPopup,
              activeTab: _activeTab,
              collectionTab: _collectionTab,
              calculator: _displayedPopupCalculator,
              difficulty: _selectedDifficulty,
              savedGameData: _savedGameData,
              selectedCollectionPerk: _selectedCollectionPerk,
              selectedCollectionCalculator: _selectedCollectionCalculator,
              collectionPerks: collectionPerks,
              collectionCalculators: calculatorOptions,
              ownedCollectionPerkIds: _savedGameData?.ownedPerkIds ?? const [],
              onPlayTap: _openPopup,
              onSettingsTap: _openSettings,
              onCollectionTap: _openCollections,
              onSelectNewGame: () {
                setState(() {
                  _activeTab = MenuTab.newGame;
                });
              },
              onSelectSavedGame: () {
                _refreshSavedGameData();
                setState(() {
                  _activeTab = MenuTab.savedGame;
                });
              },
              onSelectCollectionPerksTab: () {
                setState(() {
                  _collectionTab = CollectionTab.perks;
                  _selectedCollectionCalculatorIndex = null;
                });
              },
              onSelectCollectionCalculatorsTab: () {
                setState(() {
                  _collectionTab = CollectionTab.calculators;
                  _selectedCollectionPerkIndex = null;
                });
              },
              onCollectionPerkTap: (perk) {
                setState(() {
                  _selectedCollectionPerkIndex = collectionPerks.indexOf(perk);
                  _selectedCollectionCalculatorIndex = null;
                });
              },
              onCollectionCalculatorTap: (calculator) {
                setState(() {
                  _selectedCollectionCalculatorIndex = calculatorOptions
                      .indexOf(calculator);
                  _selectedCollectionPerkIndex = null;
                });
              },
              onClearCollectionSelection: () {
                setState(() {
                  _selectedCollectionPerkIndex = null;
                  _selectedCollectionCalculatorIndex = null;
                });
              },
              onPreviousCalculator: () => _changeCalculator(-1),
              onNextCalculator: () => _changeCalculator(1),
              onPreviousDifficulty: () => _changeDifficulty(-1),
              onNextDifficulty: () => _changeDifficulty(1),
              onPopupBackTap: _closePopup,
              onPopupPlayTap: () {
                _startGame();
              },
              soundOn: _soundOn,
              animationOn: _animationOn,
              onSoundChanged: (value) {
                setState(() {
                  _soundOn = value;
                });
              },
              onAnimationChanged: (value) {
                setState(() {
                  _animationOn = value;
                });
              },
              onSettingsSaveTap: _closeSettings,
              onSettingsBackTap: _showCollectionsPopup
                  ? _closeCollections
                  : _closeSettings,
            ),
            AppScreen.game => GameScreen(
              calculator: _selectedCalculator,
              difficulty: _selectedDifficulty,
              gameState: _gameController.state,
              activePerkText: _activePerkText,
              onReturnToMenu: _openPauseMenu,
              onClearTap: _gameController.clearInput,
              onEraseTap: _gameController.backspace,
              onSubmitTap: _gameController.submitEquation,
              onRetryTap: _gameController.resetRound,
              onNextStageTap: _openShop,
              onNumberTap: _gameController.inputNumber,
              onOperatorTap: _gameController.inputOperator,
              onPerkTap: _selectPerk,
              onDismissPerkOverlay: _clearPerkOverlay,
            ),
            AppScreen.bossReward => BossRewardScreen(
              calculator: _selectedCalculator,
              difficulty: _selectedDifficulty,
              gameState: _gameController.state,
              onReturnToMenu: _openPauseMenu,
              onSelectRewardTap: _selectBossReward,
            ),
            AppScreen.shop => ShopScreen(
              calculator: _selectedCalculator,
              difficulty: _selectedDifficulty,
              gameState: _gameController.state,
              onReturnToMenu: _openPauseMenu,
              onBuyItemTap: _buyShopItem,
              onSellOwnedPerkTap: _sellOwnedPerk,
              onRerollTap: _rerollShop,
              onNextRoundTap: _startNextRoundFromShop,
            ),
          },
          if (_showPauseMenu)
            PauseMenuOverlay(
              onResumeTap: _resumeGame,
              onSaveAndQuitTap: () {
                _saveAndQuit();
              },
              onQuitWithoutSavingTap: () {
                _quitWithoutSaving();
              },
            ),
        ],
      ),
    );
  }
}
