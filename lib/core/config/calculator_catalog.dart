import '../game/calculator_profile.dart';

const Map<CalculatorType, CalculatorProfile> calculatorCatalog = {
  CalculatorType.basic: CalculatorProfile(
    type: CalculatorType.basic,
    name: 'Basic Calc',
    description: 'Nothing special',
    effects: [],
  ),
  CalculatorType.sea: CalculatorProfile(
    type: CalculatorType.sea,
    name: 'Sea Calc',
    description: 'Add 30s time for each round,\n20s for boss round',
    effects: ['Add 30s time on normal rounds', 'Add 20s time on boss rounds'],
  ),
  CalculatorType.golden: CalculatorProfile(
    type: CalculatorType.golden,
    name: 'Golden Calc',
    description: 'Start with \$10',
    effects: ['Start each run with \$10'],
  ),
  CalculatorType.lucky: CalculatorProfile(
    type: CalculatorType.lucky,
    name: 'Lucky Calc',
    description: '33% chance to get \$7\nafter each round',
    effects: ['33% chance to gain \$7 after clearing a round'],
  ),
  CalculatorType.nebula: CalculatorProfile(
    type: CalculatorType.nebula,
    name: 'Nebula Calc',
    description: 'Free first shop reroll and +\$1 for perfect objective clears',
    effects: [
      'First shop reroll each shop is free',
      'Gain +\$1 if all 3 bonus objectives are completed',
    ],
  ),
  CalculatorType.rose: CalculatorProfile(
    type: CalculatorType.rose,
    name: 'Rose Calc',
    description: 'Add 2 additional hearts\nBoss gave double damage',
    effects: ['Start each run with 2 extra hearts', 'Boss damage is doubled'],
  ),
};
