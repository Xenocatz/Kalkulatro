class RoundReward {
  const RoundReward({
    required this.baseReward,
    required this.timeBonus,
    required this.stageBonus,
    required this.bonusObjectiveReward,
    this.calculatorBonusReward = 0,
    this.multiplier = 1,
  }) : totalReward =
           (baseReward +
               timeBonus +
               stageBonus +
               bonusObjectiveReward +
               calculatorBonusReward) *
           multiplier;

  final int baseReward;
  final int timeBonus;
  final int stageBonus;
  final int bonusObjectiveReward;
  final int calculatorBonusReward;
  final int multiplier;
  final int totalReward;
}
