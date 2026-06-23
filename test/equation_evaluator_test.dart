import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulatro/core/math/equation_evaluator.dart';
import 'package:kalkulatro/core/math/equation_token.dart';

void main() {
  const evaluator = EquationEvaluator();

  test('evaluator respects operator precedence', () {
    final result = evaluator.evaluate(const [
      EquationToken.number('2'),
      EquationToken.operator('+'),
      EquationToken.number('3'),
      EquationToken.operator('*'),
      EquationToken.number('4'),
    ]);

    expect(result, 14);
  });

  test('evaluator supports exponent operator', () {
    final result = evaluator.evaluate(const [
      EquationToken.number('2'),
      EquationToken.operator('^'),
      EquationToken.number('3'),
    ]);

    expect(result, 8);
  });

  test('evaluator rejects division by zero', () {
    expect(
      () => evaluator.evaluate(const [
        EquationToken.number('8'),
        EquationToken.operator('/'),
        EquationToken.number('0'),
      ]),
      throwsA(isA<EquationEvaluationException>()),
    );
  });

  test('evaluator supports modulo operator', () {
    final result = evaluator.evaluate(const [
      EquationToken.number('10'),
      EquationToken.operator('%'),
      EquationToken.number('3'),
    ]);

    expect(result, 1);
  });
}
