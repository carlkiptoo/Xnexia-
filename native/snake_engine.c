#include <stdio.h>
#include <stdlib.h>

#define BOARD_WIDTH 20
#define BOARD_HEIGHT 20
#define MAX_SNAKE_LENGTH 100

typedef enum {
    UP,
    DOWN,
    LEFT,
    RIGHT
} Direction;

typedef struct {
    int snake_x[MAX_SNAKE_LENGTH];
    int snake_y[MAX_SNAKE_LENGTH];
    int snake_length;
    Direction direction;
    int food_x;
    int food_y;
    int is_alive;
} GameState;

//Initializing a new game
void init_game(GameState* game) {
    game->snake_length = 3;
    game->direction = RIGHT;
    game->is_alive = 1;

    int start_x = BOARD_WIDTH / 2;
    int start_y = BOARD_HEIGHT / 2;

    for (int i = 0; i < game->snake_length; i++) {
        game->snake_x[i] = start_x - i;
        game->snake_y[i] = start_y;
    }

    game->food_x = rand() % BOARD_WIDTH;
    game->food_y = rand() % BOARD_HEIGHT;
}

//Testing purposes

void print_game_state(GameState* game) {
    printf("Snake length: %d\n", game->snake_length);
    printf("Direction %d\n", game->direction);
    printf("Food: %d\n", game->food_x, game->food_y);

    for (int i = 0; i < game->snake_length; i++) {
        printf("Segment %d -> (%d, %d)\n", i, game->snake_x[i], game->snake_y[i]);
    }
}

//int main() {
//    GameState game;
//    init_game(&game);
//    print_game_state(&game);
//    return 0;
//}

