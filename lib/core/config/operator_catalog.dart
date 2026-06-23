import '../game/game_operator.dart';

const List<GameOperator> operatorCatalog = [
  GameOperator(
    id: 'add',
    symbol: '+',
    label: 'Add',
    description: 'Basic addition operator.',
    isDefault: true,
    isUnlocked: true,
  ),
  GameOperator(
    id: 'subtract',
    symbol: '-',
    label: 'Subtract',
    description: 'Basic subtraction operator.',
    isDefault: true,
    isUnlocked: true,
  ),
  GameOperator(
    id: 'multiply',
    symbol: '*',
    label: 'Multiply',
    description: 'Basic multiplication operator.',
    isDefault: true,
    isUnlocked: true,
  ),
  GameOperator(
    id: 'divide',
    symbol: '/',
    label: 'Divide',
    description: 'Basic division operator.',
    isDefault: true,
    isUnlocked: true,
  ),
  GameOperator(
    id: 'power',
    symbol: '^',
    label: 'Power',
    description: 'Raise the left operand to the right operand.',
    isDefault: true,
    isUnlocked: true,
  ),
  GameOperator(
    id: 'modulo',
    symbol: '%',
    label: 'Modulo',
    description: 'Returns the remainder of a division.',
    isDefault: false,
    isUnlocked: false,
  ),
  GameOperator(
    id: 'square_root',
    symbol: '√',
    label: 'Square Root',
    description: 'Future unlock: root operator.',
    isDefault: false,
    isUnlocked: false,
  ),
  GameOperator(
    id: 'factorial',
    symbol: '!',
    label: 'Factorial',
    description: 'Future unlock: factorial operator.',
    isDefault: false,
    isUnlocked: false,
  ),
];

List<GameOperator> buildDefaultOperators() {
  return operatorCatalog
      .where((operator) => operator.isDefault)
      .map((operator) => operator.copyWith(isUnlocked: true))
      .toList(growable: false);
}

List<GameOperator> buildUnlockedExtraOperators(Iterable<String> unlockedIds) {
  final unlockedSet = unlockedIds.toSet();
  return operatorCatalog
      .where(
        (operator) => !operator.isDefault && unlockedSet.contains(operator.id),
      )
      .map((operator) => operator.copyWith(isUnlocked: true))
      .toList(growable: false);
}

List<GameOperator> buildAvailableOperators({
  required List<GameOperator> defaultOperators,
  required List<GameOperator> unlockedExtraOperators,
}) {
  return List<GameOperator>.unmodifiable([
    ...defaultOperators.map((operator) => operator.copyWith(isUnlocked: true)),
    ...unlockedExtraOperators.map(
      (operator) => operator.copyWith(isUnlocked: true),
    ),
  ]);
}

List<GameOperator> buildBossRewardCandidates(Iterable<String> unlockedIds) {
  final unlockedSet = unlockedIds.toSet();
  return operatorCatalog
      .where(
        (operator) =>
            !operator.isDefault &&
            operator.id == 'modulo' &&
            !unlockedSet.contains(operator.id),
      )
      .map((operator) => operator.copyWith(isUnlocked: false))
      .toList(growable: false);
}

GameOperator? findOperatorById(String id) {
  for (final operator in operatorCatalog) {
    if (operator.id == id) {
      return operator;
    }
  }
  return null;
}

GameOperator? findOperatorBySymbol(String symbol) {
  for (final operator in operatorCatalog) {
    if (operator.symbol == symbol) {
      return operator;
    }
  }
  return null;
}
