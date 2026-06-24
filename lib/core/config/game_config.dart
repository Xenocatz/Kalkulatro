import '../../models/game_models.dart';

class GameConfig {
  const GameConfig({
    required this.defaultTimeLimitSeconds,
    required this.defaultMaxLives,
    required this.targetMin,
    required this.targetMax,
    required this.availableNumbers,
    required this.defaultOperators,
    this.timerEnabled = true,
  });

  factory GameConfig.forDifficulty(DifficultyOption difficulty) {
    switch (difficulty.name) {
      case 'Pacifist':
        return const GameConfig(
          defaultTimeLimitSeconds: 0,
          defaultMaxLives: 999,
          targetMin: 101,
          targetMax: 999,
          availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
          defaultOperators: ['+', '-', '*', '/', '^'],
          timerEnabled: false,
        );
      case 'Novice':
        return const GameConfig(
          defaultTimeLimitSeconds: 45,
          defaultMaxLives: 3,
          targetMin: 101,
          targetMax: 999,
          availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
          defaultOperators: ['+', '-', '*', '/', '^'],
        );
      case 'Pro':
        return const GameConfig(
          defaultTimeLimitSeconds: 45,
          defaultMaxLives: 3,
          targetMin: 101,
          targetMax: 999,
          availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
          defaultOperators: ['+', '-', '*', '/', '^'],
        );
      case 'Expert':
        return const GameConfig(
          defaultTimeLimitSeconds: 45,
          defaultMaxLives: 1,
          targetMin: 101,
          targetMax: 999,
          availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
          defaultOperators: ['+', '-', '*', '/', '^'],
        );
      default:
        return const GameConfig(
          defaultTimeLimitSeconds: 60,
          defaultMaxLives: 3,
          targetMin: 101,
          targetMax: 999,
          availableNumbers: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0],
          defaultOperators: ['+', '-', '*', '/', '^'],
        );
    }
  }

  final int defaultTimeLimitSeconds;
  final int defaultMaxLives;
  final int targetMin;
  final int targetMax;
  final List<int> availableNumbers;
  final List<String> defaultOperators;
  final bool timerEnabled;
}
