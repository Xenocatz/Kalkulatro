import '../game/bonus_objective.dart';

const List<BonusObjective> bonusObjectiveCatalog = [
  BonusObjective(
    id: 'fast_solve',
    title: 'Fast Solve',
    description: 'Finish with at least 20 seconds remaining',
    rewardMoney: 2,
    type: BonusObjectiveType.finishWithTimeRemaining,
  ),
  BonusObjective(
    id: 'clean_formula',
    title: 'Clean Formula',
    description: 'Use exactly 3 operators',
    rewardMoney: 2,
    type: BonusObjectiveType.useExactOperatorCount,
  ),
  BonusObjective(
    id: 'perfect_attempt',
    title: 'Perfect Attempt',
    description: 'Clear the round without mistakes',
    rewardMoney: 3,
    type: BonusObjectiveType.noMistake,
  ),
  BonusObjective(
    id: 'short_formula',
    title: 'Short Formula',
    description: 'Use 4 or fewer operands',
    rewardMoney: 2,
    type: BonusObjectiveType.shortFormula,
  ),
  BonusObjective(
    id: 'risky_solve',
    title: 'Risky Solve',
    description: 'Clear with only 1 life lost or less this round',
    rewardMoney: 2,
    type: BonusObjectiveType.riskySolve,
  ),
  BonusObjective(
    id: 'power_user',
    title: 'Power User',
    description: 'Use exponent operator at least once',
    rewardMoney: 3,
    type: BonusObjectiveType.powerUser,
  ),
  BonusObjective(
    id: 'no_division',
    title: 'No Division',
    description: 'Clear without using division',
    rewardMoney: 2,
    type: BonusObjectiveType.noDivision,
  ),
];
