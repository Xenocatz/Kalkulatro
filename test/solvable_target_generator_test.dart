import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulatro/core/game/solvable_target_generator.dart';
import 'package:kalkulatro/core/math/equation_evaluator.dart';
import 'package:kalkulatro/core/math/equation_token.dart';
import 'package:kalkulatro/core/math/equation_validator.dart';

void main() {
  final generator = SolvableTargetGenerator(random: Random(7));
  const validator = EquationValidator();
  const evaluator = EquationEvaluator();

  List<EquationToken> parseTokens(String expression) {
    return expression.split('').map((char) {
      if (RegExp(r'\d').hasMatch(char)) {
        return EquationToken.number(char);
      }
      return EquationToken.operator(char);
    }).toList();
  }

  test('target generator always produces target above 100', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    expect(generated.target, greaterThan(100));
  });

  test('target generator never exceeds maxTarget', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    expect(generated.target, lessThanOrEqualTo(generator.maxTarget));
  });

  test('target generator produces debug solution', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    expect(generated.debugSolution, isNotEmpty);
  });

  test('debug solution evaluates to the target', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    final result = evaluator.evaluate(generated.solutionTokens);

    expect(result, generated.target.toDouble());
  });

  test('debug solution passes equation validator', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    final validation = validator.validate(generated.solutionTokens);

    expect(validation.isValid, isTrue);
  });

  test('target generator does not produce NaN', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    final result = evaluator.evaluate(generated.solutionTokens);

    expect(result.isNaN, isFalse);
  });

  test('target generator does not produce infinite results', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    final result = evaluator.evaluate(generated.solutionTokens);

    expect(result.isFinite, isTrue);
  });

  test('generator works with default operators', () {
    final generated = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    expect(generated.operatorsUsed, isNotEmpty);
    expect(
      generated.operatorsUsed.every(
        (operator) => const ['+', '-', '*', '/', '^'].contains(operator),
      ),
      isTrue,
    );
  });

  test('fallback deterministic remains solvable', () {
    final fallbackGenerator = SolvableTargetGenerator(
      random: Random(1),
      maxAttempts: 0,
    );
    final generated = fallbackGenerator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    final validation = validator.validate(generated.solutionTokens);
    final result = evaluator.evaluate(generated.solutionTokens);

    expect(validation.isValid, isTrue);
    expect(result, generated.target.toDouble());
    expect(generated.target, greaterThan(100));
  });

  test('fallback debug solution can be parsed and evaluated', () {
    final fallbackGenerator = SolvableTargetGenerator(
      random: Random(1),
      maxAttempts: 0,
    );
    final generated = fallbackGenerator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );

    final reparsedTokens = parseTokens(generated.debugSolution);
    final result = evaluator.evaluate(reparsedTokens);

    expect(result, generated.target.toDouble());
  });

  test('target generator only uses modulo when it is available', () {
    final withoutModulo = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^'],
      minTarget: 101,
    );
    final withModulo = generator.generate(
      availableNumbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
      availableOperators: const ['+', '-', '*', '/', '^', '%'],
      minTarget: 101,
    );

    expect(withoutModulo.operatorsUsed.contains('%'), isFalse);
    expect(
      withModulo.operatorsUsed.every(
        (operator) => const ['+', '-', '*', '/', '^', '%'].contains(operator),
      ),
      isTrue,
    );
  });
}
