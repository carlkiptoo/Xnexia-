import 'dart:ffi';

const int MAX_SNAKE_LENGTH = 100;

final class GameState extends Struct {
  @Array(MAX_SNAKE_LENGTH)
  external Array<Int32> snake_x;

  @Array(MAX_SNAKE_LENGTH)
  external Array<Int32> snake_y;

  @Int32()
  external int snake_length;

  @Int32()
  external int direction;

  @Int32()
  external int food_x;

  @Int32()
  external int food_y;

  @Int32()
  external int is_alive;

  @Int32()
  external int score;
}
