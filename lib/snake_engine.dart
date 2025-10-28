import 'dart:ffi';
import 'dart:io';
import 'snake_ffi.dart';
import 'game_state.dart';

enum Direction {up, down, left, right}

class SnakeEngine {
  final SnakeFFI _ffi = SnakeFFI();
  late final Pointer<GameState> _gameState;
  Direction currentDirection = Direction.right;

  SnakeEngine() {
    _gameState = _ffi.getGameState();
  }

  void initialize() {
    _ffi.initGame();
  }

  void update(int direction) {
    _ffi.updateGame(direction);
  }

  GameState get gameState => _gameState.ref;

  int get score => _ffi.getScore();

  int directionToInt(Direction dir) {
    switch (dir) {
      case Direction.up:
        return 0;
      case Direction.down:
        return 1;
      case Direction.left:
        return 2;
      case Direction.right:
        return 3;
    }
  }
  bool get isAlive => gameState.is_alive != 0;
}