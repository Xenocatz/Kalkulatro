import 'package:flutter/material.dart';

import '../core/game/calculator_profile.dart';

enum MenuTab { newGame, savedGame }

enum AppScreen { menu, game, bossReward, shop }

enum CollectionTab { perks, calculators }

class CalculatorOption {
  const CalculatorOption({
    required this.type,
    required this.name,
    required this.assetPath,
    required this.description,
    required this.savedRound,
    required this.savedMoney,
    required this.savedHearts,
    required this.numberKeyColor,
    required this.operationKeyColor,
    required this.utilityKeyColor,
    required this.slotKeyColor,
    required this.perks,
  });

  final CalculatorType type;
  final String name;
  final String assetPath;
  final String description;
  final int savedRound;
  final int savedMoney;
  final int savedHearts;
  final Color numberKeyColor;
  final Color operationKeyColor;
  final Color utilityKeyColor;
  final Color slotKeyColor;
  final List<PerkOption> perks;
}

class DifficultyOption {
  const DifficultyOption({
    required this.name,
    required this.description,
    required this.topColor,
    required this.bottomColor,
    this.bottomAccentColor,
  });

  final String name;
  final String description;
  final Color topColor;
  final Color bottomColor;
  final Color? bottomAccentColor;
}

class PerkOption {
  const PerkOption({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    this.svgAssetPath,
  });

  final String id;
  final String name;
  final IconData icon;
  final String description;
  final String? svgAssetPath;
}
