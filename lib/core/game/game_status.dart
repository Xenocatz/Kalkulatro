enum GameStatus {
  initial,
  playing,
  roundSuccess,
  roundFailed,
  timeout,
  gameOver,
}

enum SubmitResult { idle, success, failed, invalid }

enum GamePhase { initial, playing, roundCompletion, shop, gameOver }
