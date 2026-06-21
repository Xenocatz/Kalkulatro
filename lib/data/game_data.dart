import 'package:flutter/material.dart';

import '../core/config/perk_catalog.dart';
import '../core/game/calculator_profile.dart';
import '../models/game_models.dart';

const List<PerkOption> defaultPerks = [
  PerkOption(
    id: 'rule_breaker',
    name: 'Rule Breaker',
    icon: Icons.gavel_rounded,
    description: 'Disable random Boss\'s requirement',
    svgAssetPath: 'assets/SVG/Rule Breaker.svg',
  ),
  PerkOption(
    id: 'double_jeopardy',
    name: 'Double Jeopardy',
    icon: Icons.theater_comedy_rounded,
    description: 'takes double damage for double \$ each round',
    svgAssetPath: 'assets/SVG/Double Joepardy.svg',
  ),
  PerkOption(
    id: 'enlightened_sight',
    name: 'Enlightened Sight',
    icon: Icons.visibility_rounded,
    description: 'Get output hint for your formula',
    svgAssetPath: 'assets/SVG/Enlightened Sight.svg',
  ),
];

final List<PerkOption> collectionPerks = perkCatalog
    .map(
      (perk) => PerkOption(
        id: perk.id,
        name: perk.name,
        icon: perk.icon,
        description: perk.description,
        svgAssetPath: perk.svgAssetPath,
      ),
    )
    .toList(growable: false);

const List<CalculatorOption> calculatorOptions = [
  CalculatorOption(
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
  CalculatorOption(
    type: CalculatorType.sea,
    name: 'Sea Calc',
    assetPath: 'assets/Calculators/Group 10.png',
    description: 'Add 30s time for each round,\n20s for boss round',
    savedRound: 6,
    savedMoney: 18,
    savedHearts: 3,
    numberKeyColor: Color(0xFFD1F0F5),
    operationKeyColor: Color(0xFF0C7C91),
    utilityKeyColor: Color(0xFFEEFDFE),
    slotKeyColor: Color(0xFF0B6B7E),
    perks: defaultPerks,
  ),
  CalculatorOption(
    type: CalculatorType.golden,
    name: 'Golden Calc',
    assetPath: 'assets/Calculators/Group 7.png',
    description: 'Start with \$10',
    savedRound: 5,
    savedMoney: 22,
    savedHearts: 4,
    numberKeyColor: Color(0xFFFFF4BF),
    operationKeyColor: Color(0xFFB98E09),
    utilityKeyColor: Color(0xFFFFFBE1),
    slotKeyColor: Color(0xFFA88607),
    perks: defaultPerks,
  ),
  CalculatorOption(
    type: CalculatorType.lucky,
    name: 'Lucky Calc',
    assetPath: 'assets/Calculators/Group 11.png',
    description: '33% chance to get \$7\nafter each round',
    savedRound: 9,
    savedMoney: 27,
    savedHearts: 2,
    numberKeyColor: Color(0xFFD9F8E0),
    operationKeyColor: Color(0xFF059245),
    utilityKeyColor: Color(0xFFF2FFF5),
    slotKeyColor: Color(0xFF038240),
    perks: defaultPerks,
  ),
  CalculatorOption(
    type: CalculatorType.nebula,
    name: 'Nebula Calc',
    assetPath: 'assets/Calculators/Group 8.png',
    description: 'First shop reroll is free\n+\$1 if all objectives clear',
    savedRound: 4,
    savedMoney: 12,
    savedHearts: 4,
    numberKeyColor: Color(0xFFE9D5F6),
    operationKeyColor: Color(0xFF832EC0),
    utilityKeyColor: Color(0xFFF8EEFC),
    slotKeyColor: Color(0xFF7725B2),
    perks: defaultPerks,
  ),
  CalculatorOption(
    type: CalculatorType.rose,
    name: 'Rose Calc',
    assetPath: 'assets/Calculators/Group 9.png',
    description: 'Add 2 additional hearts\nBoss gave double damage',
    savedRound: 7,
    savedMoney: 16,
    savedHearts: 5,
    numberKeyColor: Color(0xFFFFD9D9),
    operationKeyColor: Color(0xFFFF4B4B),
    utilityKeyColor: Color(0xFFFFF1F1),
    slotKeyColor: Color(0xFFFE4646),
    perks: defaultPerks,
  ),
];

const List<DifficultyOption> difficultyOptions = [
  DifficultyOption(
    name: 'Pacifist',
    description: 'Cant die, no time countdown and no\nrewards',
    topColor: Color(0xFFD9E8F3),
    bottomColor: Color(0xFF52A4E0),
  ),
  DifficultyOption(
    name: 'Rookie',
    description: 'Base Level Difficulty',
    topColor: Color(0xFFD0E7DE),
    bottomColor: Color(0xFF73C6A5),
  ),
  DifficultyOption(
    name: 'Novice',
    description: '-15s of time each round',
    topColor: Color(0xFFF0EFCB),
    bottomColor: Color(0xFFF0DE52),
    bottomAccentColor: Color(0xFF121212),
  ),
  DifficultyOption(
    name: 'Pro',
    description: 'Gain \$2 less each round\n(applies all debuff before)',
    topColor: Color(0xFFF4D7DB),
    bottomColor: Color(0xFFE65353),
  ),
  DifficultyOption(
    name: 'Expert',
    description:
        'Only have 1 heart from the start\n(applies all debuff before)',
    topColor: Color(0xFFDCC8EB),
    bottomColor: Color(0xFF8231BE),
  ),
];
