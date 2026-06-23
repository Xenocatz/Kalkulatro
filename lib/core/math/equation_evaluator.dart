import 'dart:math' as math;

import 'equation_token.dart';

class EquationEvaluationException implements Exception {
  const EquationEvaluationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class EquationEvaluator {
  const EquationEvaluator();

  static const Map<String, int> _precedence = {
    '+': 1,
    '-': 1,
    '*': 2,
    '/': 2,
    '%': 2,
    '^': 3,
  };

  double evaluate(List<EquationToken> tokens) {
    final output = <EquationToken>[];
    final operators = <EquationToken>[];

    for (final token in tokens) {
      if (token.isNumber) {
        output.add(token);
        continue;
      }

      if (token.isOperator) {
        while (operators.isNotEmpty &&
            operators.last.isOperator &&
            (_precedence[operators.last.value]! > _precedence[token.value]! ||
                (_precedence[operators.last.value]! ==
                        _precedence[token.value]! &&
                    token.value != '^'))) {
          output.add(operators.removeLast());
        }
        operators.add(token);
        continue;
      }

      if (token.isLeftParenthesis) {
        operators.add(token);
        continue;
      }

      if (token.isRightParenthesis) {
        while (operators.isNotEmpty && !operators.last.isLeftParenthesis) {
          output.add(operators.removeLast());
        }
        if (operators.isEmpty || !operators.last.isLeftParenthesis) {
          throw const EquationEvaluationException(
            'Parentheses are not balanced.',
          );
        }
        operators.removeLast();
      }
    }

    while (operators.isNotEmpty) {
      final operator = operators.removeLast();
      if (operator.isLeftParenthesis || operator.isRightParenthesis) {
        throw const EquationEvaluationException(
          'Parentheses are not balanced.',
        );
      }
      output.add(operator);
    }

    final stack = <double>[];

    for (final token in output) {
      if (token.isNumber) {
        stack.add(double.parse(token.value));
        continue;
      }

      if (stack.length < 2) {
        throw const EquationEvaluationException('Equation is incomplete.');
      }

      final right = stack.removeLast();
      final left = stack.removeLast();

      switch (token.value) {
        case '+':
          stack.add(left + right);
        case '-':
          stack.add(left - right);
        case '*':
          stack.add(left * right);
        case '/':
          if (right == 0) {
            throw const EquationEvaluationException(
              'Division by zero is not allowed.',
            );
          }
          stack.add(left / right);
        case '%':
          if (right == 0) {
            throw const EquationEvaluationException(
              'Modulo by zero is not allowed.',
            );
          }
          final result = left % right;
          if (!result.isFinite || result.isNaN) {
            throw const EquationEvaluationException(
              'Equation result is invalid.',
            );
          }
          stack.add(result);
        case '^':
          final result = math.pow(left, right).toDouble();
          if (!result.isFinite) {
            throw const EquationEvaluationException(
              'Equation result is invalid.',
            );
          }
          stack.add(result);
        default:
          throw EquationEvaluationException(
            'Unsupported operator: ${token.value}',
          );
      }
    }

    if (stack.length != 1) {
      throw const EquationEvaluationException(
        'Equation could not be evaluated.',
      );
    }

    final result = stack.single;
    if (!result.isFinite || result.isNaN) {
      throw const EquationEvaluationException('Equation result is invalid.');
    }

    return result;
  }
}
