class BonusObjective {
  const BonusObjective({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardMoney,
    required this.type,
    this.completed = false,
  });

  final String id;
  final String title;
  final String description;
  final int rewardMoney;
  final BonusObjectiveType type;
  final bool completed;

  BonusObjective copyWith({bool? completed}) {
    return BonusObjective(
      id: id,
      title: title,
      description: description,
      rewardMoney: rewardMoney,
      type: type,
      completed: completed ?? this.completed,
    );
  }
}

enum BonusObjectiveType {
  finishWithTimeRemaining,
  useExactOperatorCount,
  noMistake,
  shortFormula,
  riskySolve,
  powerUser,
  noDivision,
}
