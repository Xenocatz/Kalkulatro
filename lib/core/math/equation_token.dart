enum EquationTokenType { number, operator, leftParenthesis, rightParenthesis }

class EquationToken {
  const EquationToken.number(this.value) : type = EquationTokenType.number;

  const EquationToken.operator(this.value) : type = EquationTokenType.operator;

  const EquationToken.leftParenthesis()
    : type = EquationTokenType.leftParenthesis,
      value = '(';

  const EquationToken.rightParenthesis()
    : type = EquationTokenType.rightParenthesis,
      value = ')';

  final EquationTokenType type;
  final String value;

  bool get isNumber => type == EquationTokenType.number;
  bool get isOperator => type == EquationTokenType.operator;
  bool get isLeftParenthesis => type == EquationTokenType.leftParenthesis;
  bool get isRightParenthesis => type == EquationTokenType.rightParenthesis;

  @override
  String toString() => value;
}
