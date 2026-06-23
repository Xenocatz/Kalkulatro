import 'dart:math';

import '../math/equation_evaluator.dart';
import '../math/equation_token.dart';
import '../math/equation_validator.dart';
import 'generated_target.dart';

class SolvableTargetGenerator {
  SolvableTargetGenerator({
    EquationValidator? validator,
    EquationEvaluator? evaluator,
    Random? random,
    this.maxAttempts = 1200,
    this.maxTarget = 9999,
  }) : _validator = validator ?? const EquationValidator(),
       _evaluator = evaluator ?? const EquationEvaluator(),
       _random = random ?? Random();

  final EquationValidator _validator;
  final EquationEvaluator _evaluator;
  final Random _random;
  final int maxAttempts;
  final int maxTarget;

  GeneratedTarget generate({
    required List<int> availableNumbers,
    required List<String> availableOperators,
    required int minTarget,
    int? maxTarget,
  }) {
    final effectiveMaxTarget = maxTarget ?? this.maxTarget;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final candidate = _buildRandomCandidate(
        availableNumbers: availableNumbers,
        availableOperators: availableOperators,
      );
      if (candidate == null) {
        continue;
      }

      final generated = _tryCreateGeneratedTarget(
        candidate,
        minTarget: minTarget,
        maxTarget: effectiveMaxTarget,
      );
      if (generated != null) {
        return generated;
      }
    }

    return _buildFallbackTarget(
      availableNumbers: availableNumbers,
      availableOperators: availableOperators,
      minTarget: minTarget,
      maxTarget: effectiveMaxTarget,
    );
  }

  List<EquationToken>? _buildRandomCandidate({
    required List<int> availableNumbers,
    required List<String> availableOperators,
  }) {
    if (availableNumbers.isEmpty || availableOperators.isEmpty) {
      return null;
    }

    final usableOperators = availableOperators
        .where((operator) => operator != '()')
        .toList();
    if (usableOperators.isEmpty) {
      return null;
    }

    final operandCount = 3 + _random.nextInt(3);
    final tokens = <EquationToken>[];

    for (var index = 0; index < operandCount; index++) {
      final number = availableNumbers[_random.nextInt(availableNumbers.length)];
      tokens.add(EquationToken.number('$number'));

      if (index == operandCount - 1) {
        continue;
      }

      final operator = usableOperators[_random.nextInt(usableOperators.length)];
      tokens.add(EquationToken.operator(operator));
    }

    if (!_isSafeCandidate(tokens)) {
      return null;
    }

    return tokens;
  }

  bool _isSafeCandidate(List<EquationToken> tokens) {
    for (var index = 0; index < tokens.length; index++) {
      final token = tokens[index];
      if (!token.isOperator) {
        continue;
      }

      final right = index + 1 < tokens.length ? tokens[index + 1] : null;
      final left = index > 0 ? tokens[index - 1] : null;

      if ((token.value == '/' || token.value == '%') && right?.value == '0') {
        return false;
      }

      if (token.value == '^') {
        final exponent = int.tryParse(right?.value ?? '');
        final base = int.tryParse(left?.value ?? '');
        if (exponent == null || base == null) {
          return false;
        }
        if (exponent > 3 || base > 9) {
          return false;
        }
      }
    }

    return true;
  }

  GeneratedTarget? _tryCreateGeneratedTarget(
    List<EquationToken> tokens, {
    required int minTarget,
    required int maxTarget,
  }) {
    final validation = _validator.validate(tokens);
    if (!validation.isValid) {
      return null;
    }

    try {
      final result = _evaluator.evaluate(tokens);
      if (!result.isFinite || result.isNaN) {
        return null;
      }
      if (result <= minTarget || result > maxTarget) {
        return null;
      }

      final rounded = result.round();
      if ((result - rounded).abs() > 0.000001) {
        return null;
      }

      return GeneratedTarget(
        target: rounded,
        solutionTokens: List<EquationToken>.unmodifiable(tokens),
        numbersUsed: tokens
            .where((token) => token.isNumber)
            .map((token) => int.parse(token.value))
            .toList(growable: false),
        operatorsUsed: tokens
            .where((token) => token.isOperator)
            .map((token) => token.value)
            .toList(growable: false),
      );
    } on EquationEvaluationException {
      return null;
    }
  }

  GeneratedTarget _buildFallbackTarget({
    required List<int> availableNumbers,
    required List<String> availableOperators,
    required int minTarget,
    required int maxTarget,
  }) {
    final fallbackCandidates = <List<EquationToken>>[];

    if (availableOperators.contains('^')) {
      for (final base in [9, 8, 7, 6]) {
        if (!availableNumbers.contains(base) || !availableNumbers.contains(3)) {
          continue;
        }
        fallbackCandidates.add([
          EquationToken.number('$base'),
          const EquationToken.operator('^'),
          const EquationToken.number('3'),
        ]);
      }
    }

    if (availableOperators.contains('*') && availableOperators.contains('+')) {
      for (final a in [9, 8, 7, 6]) {
        for (final b in [9, 8, 7, 6]) {
          if (!availableNumbers.contains(a) || !availableNumbers.contains(b)) {
            continue;
          }
          fallbackCandidates.add([
            EquationToken.number('$a'),
            const EquationToken.operator('*'),
            EquationToken.number('$b'),
            const EquationToken.operator('+'),
            EquationToken.number('$a'),
            const EquationToken.operator('*'),
            EquationToken.number('$b'),
          ]);
        }
      }
    }

    for (final candidate in fallbackCandidates) {
      final generated = _tryCreateGeneratedTarget(
        candidate,
        minTarget: minTarget,
        maxTarget: maxTarget,
      );
      if (generated != null) {
        return generated;
      }
    }

    throw StateError(
      'Unable to create a solvable target with the current numbers and operators.',
    );
  }
}
