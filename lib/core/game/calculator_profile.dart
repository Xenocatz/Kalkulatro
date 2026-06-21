enum CalculatorType { basic, sea, golden, lucky, nebula, rose }

class CalculatorProfile {
  const CalculatorProfile({
    required this.type,
    required this.name,
    required this.description,
    required this.effects,
  });

  final CalculatorType type;
  final String name;
  final String description;
  final List<String> effects;
}
