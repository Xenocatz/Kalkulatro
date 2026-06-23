class GameOperator {
  const GameOperator({
    required this.id,
    required this.symbol,
    required this.label,
    required this.description,
    required this.isDefault,
    required this.isUnlocked,
  });

  final String id;
  final String symbol;
  final String label;
  final String description;
  final bool isDefault;
  final bool isUnlocked;

  GameOperator copyWith({
    String? id,
    String? symbol,
    String? label,
    String? description,
    bool? isDefault,
    bool? isUnlocked,
  }) {
    return GameOperator(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      label: label ?? this.label,
      description: description ?? this.description,
      isDefault: isDefault ?? this.isDefault,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}
