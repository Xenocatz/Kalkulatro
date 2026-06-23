import 'equation_token.dart';

class EquationValidationResult {
  const EquationValidationResult.valid() : errorMessage = null;

  const EquationValidationResult.invalid(this.errorMessage);

  final String? errorMessage;

  bool get isValid => errorMessage == null;
}

class EquationValidator {
  const EquationValidator();

  static const Set<String> _supportedOperators = {'+', '-', '*', '/', '^', '%'};

  EquationValidationResult validate(
    List<EquationToken> tokens, {
    int maxOperandDigits = 1,
  }) {
    if (tokens.isEmpty) {
      return const EquationValidationResult.invalid(
        'Equation cannot be empty.',
      );
    }

    if (tokens.first.isOperator || tokens.first.isRightParenthesis) {
      return const EquationValidationResult.invalid(
        'Equation cannot start with an operator.',
      );
    }

    if (tokens.last.isOperator || tokens.last.isLeftParenthesis) {
      return const EquationValidationResult.invalid(
        'Equation cannot end with an operator.',
      );
    }

    var openParentheses = 0;

    for (var index = 0; index < tokens.length; index++) {
      final current = tokens[index];
      final previous = index == 0 ? null : tokens[index - 1];
      final next = index == tokens.length - 1 ? null : tokens[index + 1];

      if (current.isNumber && current.value.length > maxOperandDigits) {
        return EquationValidationResult.invalid(
          maxOperandDigits <= 1
              ? 'Only single-digit operands are allowed.'
              : 'Operand exceeds the allowed digit limit.',
        );
      }

      if (current.isOperator && !_supportedOperators.contains(current.value)) {
        return EquationValidationResult.invalid(
          'Unsupported operator: ${current.value}',
        );
      }

      if (current.isLeftParenthesis) {
        openParentheses++;
        if (previous?.isNumber == true ||
            previous?.isRightParenthesis == true) {
          return const EquationValidationResult.invalid(
            'Missing operator before parenthesis.',
          );
        }
        if (next == null || next.isOperator || next.isRightParenthesis) {
          return const EquationValidationResult.invalid(
            'Parenthesis must contain a valid operand.',
          );
        }
      }

      if (current.isRightParenthesis) {
        openParentheses--;
        if (openParentheses < 0) {
          return const EquationValidationResult.invalid(
            'Parentheses are not balanced.',
          );
        }
        if (previous == null ||
            previous.isOperator ||
            previous.isLeftParenthesis) {
          return const EquationValidationResult.invalid(
            'Parenthesis must follow a valid operand.',
          );
        }
      }

      if (current.isOperator) {
        if (previous == null ||
            previous.isOperator ||
            previous.isLeftParenthesis) {
          return const EquationValidationResult.invalid(
            'Two operators cannot appear in sequence.',
          );
        }
        if (next == null || next.isOperator || next.isRightParenthesis) {
          return const EquationValidationResult.invalid(
            'Equation cannot end with an operator.',
          );
        }
      }

      if ((current.value == '/' || current.value == '%') &&
          next?.isNumber == true &&
          next?.value == '0') {
        return EquationValidationResult.invalid(
          current.value == '/'
              ? 'Division by zero is not allowed.'
              : 'Modulo by zero is not allowed.',
        );
      }

      if (current.value == '^' && next?.isNumber == true) {
        final exponent = int.tryParse(next!.value);
        if (exponent != null && exponent > 6) {
          return const EquationValidationResult.invalid(
            'Exponent is too large for this stage.',
          );
        }
      }
    }

    if (openParentheses != 0) {
      return const EquationValidationResult.invalid(
        'Parentheses are not balanced.',
      );
    }

    return const EquationValidationResult.valid();
  }
}
