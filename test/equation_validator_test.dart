import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulatro/core/math/equation_token.dart';
import 'package:kalkulatro/core/math/equation_validator.dart';

void main() {
  const validator = EquationValidator();

  test('equation validator rejects empty equation', () {
    final result = validator.validate(const []);

    expect(result.isValid, isFalse);
  });

  test('equation validator rejects consecutive operators', () {
    final result = validator.validate(const [
      EquationToken.number('2'),
      EquationToken.operator('+'),
      EquationToken.operator('*'),
      EquationToken.number('3'),
    ]);

    expect(result.isValid, isFalse);
  });

  test('equation validator rejects equation ending with operator', () {
    final result = validator.validate(const [
      EquationToken.number('2'),
      EquationToken.operator('+'),
    ]);

    expect(result.isValid, isFalse);
  });

  test('equation validator rejects multi-digit operand by default', () {
    final result = validator.validate(const [
      EquationToken.number('11'),
      EquationToken.operator('+'),
      EquationToken.number('2'),
    ]);

    expect(result.isValid, isFalse);
  });

  test('equation validator rejects modulo by zero', () {
    final result = validator.validate(const [
      EquationToken.number('9'),
      EquationToken.operator('%'),
      EquationToken.number('0'),
    ]);

    expect(result.isValid, isFalse);
  });
}
