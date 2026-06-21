import '../math/equation_token.dart';

class GeneratedTarget {
  const GeneratedTarget({
    required this.target,
    required this.solutionTokens,
    required this.numbersUsed,
    required this.operatorsUsed,
  });

  final int target;
  final List<EquationToken> solutionTokens;
  final List<int> numbersUsed;
  final List<String> operatorsUsed;

  String get debugSolution => solutionTokens.map((token) => token.value).join();
}
