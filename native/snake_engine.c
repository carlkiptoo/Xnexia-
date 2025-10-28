#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <termios.h>
#include <fcntl.h>
#include <ctype.h>

struct termios original_tio;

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
    int score;
} GameState;

static GameState global_game;

//Initializing a new game
void init_game(GameState* game) {
    game->snake_length = 3;
    game->direction = RIGHT;
    game->is_alive = 1;
    game->score = 0;

    int start_x = BOARD_WIDTH / 2;
    int start_y = BOARD_HEIGHT / 2;

    for (int i = 0; i < game->snake_length; i++) {
        game->snake_x[i] = start_x - i;
        game->snake_y[i] = start_y;
    }

    game->food_x = rand() % BOARD_WIDTH;
    game->food_y = rand() % BOARD_HEIGHT;
}

void generate_food(GameState* game) {
    int valid = 0;
    while (!valid) {
        valid = 1;
        game->food_x = rand() % BOARD_WIDTH;
        game->food_y = rand() % BOARD_HEIGHT;

        for (int i = 0; i < game->snake_length; i++) {
            if (game->snake_x[i] == game->food_x && game->snake_y[i] == game->food_y) {
                valid = 0;
                break;
            }
        }
    }
}

//int check_collision(GameState* game, int new_x, int new_y) {
//    if (new_x < 0 || new_x >= BOARD_WIDTH || new_y < 0 || new_y >= BOARD_HEIGHT) {
//        return 1;
//    }
//
//    for (int i = 0; i < game->snake_length; i++) {
//        if (game->snake_x[i] == new_x && game->snake_y[i] == new_y) {
//            return 1;
//        }
//    }
//    return 0;
//}

void move_snake(GameState* game) {
    if (!game->is_alive) return;

    int new_x = game->snake_x[0];
    int new_y = game->snake_y[0];

    switch (game->direction) {
        case UP: new_y--;
            break;
        case DOWN: new_y++;
            break;
        case LEFT: new_x--;
            break;
        case RIGHT: new_x++;
            break;
    }

    if (new_x < 0) new_x = BOARD_WIDTH - 1;
    else if (new_x >= BOARD_WIDTH) new_x = 0;
    if (new_y < 0) new_y = BOARD_HEIGHT - 1;
    else if (new_y >= BOARD_HEIGHT) new_y = 0;

    for (int i = 0; i < game->snake_length; i++) {
        if (game->snake_x[i] == new_x && game->snake_y[i] == new_y) {
            game->is_alive = 0;
            return;
        }
    }
    for (int i = game->snake_length - 1; i > 0; i--) {
        game->snake_x[i] = game->snake_x[i - 1];
        game->snake_y[i] = game->snake_y[i - 1];
    }

    game->snake_x[0] = new_x;
    game->snake_y[0] = new_y;

    if (new_x == game->food_x && new_y == game->food_y) {
        if (game->snake_length < MAX_SNAKE_LENGTH) {
            game->snake_length++;
        }
        game->score += 10;
        generate_food(game);
    }
}

void change_direction(GameState* game, Direction new_direction) {
    if ((game->direction == UP && new_direction == DOWN) ||
            (game->direction == DOWN && new_direction == UP) ||
            (game->direction == LEFT && new_direction == RIGHT) ||
            (game->direction == RIGHT && new_direction == LEFT)) {
        return;
    }

    game->direction = new_direction;
}

int get_score(GameState* game) {
    return game->score;
}

#ifdef _WIN32
#define EXPORT __declspec(dllexport)
#else
#define EXPORT __attribute__((visibility("default")))
#endif

EXPORT void ffi_init_game() {
    init_game(&global_game);
}

EXPORT void ffi_update_game(int direction) {
    if (!global_game.is_alive) return;

    change_direction(&global_game, (Direction)direction);
    move_snake(&global_game);
}

EXPORT GameState* ffi_get_game_state() {
    return &global_game;
}

EXPORT int ffi_get_score() {
    return global_game.score;
}

void render_game(const GameState* game) {
    printf("\033[H\033[J");

    for (int y = 0; y < BOARD_HEIGHT; y++) {
        for (int x = 0; x < BOARD_WIDTH; x++) {
            int is_snake = 0;

            for (int i = 0; i < game->snake_length; i++) {
                if (game->snake_x[i] == x && game->snake_y[i] == y) {
                    is_snake = 1;
                    break;
                }
            }
            if (is_snake)
                printf("0");
            else if (x == game->food_x && y == game->food_y)
                printf("*");
            else
                printf(".");

        }
        printf("\n");
    }
    printf("\nLength: %d\n", game->snake_length);

    if (!game->is_alive) {
        printf("Game Over \n");
    }
}

void setup_terminal() {
    struct termios new_tio;

    tcgetattr(STDIN_FILENO, &original_tio);
    new_tio = original_tio;

    new_tio.c_lflag &= ~(ICANON | ECHO);
    tcsetattr(STDIN_FILENO, TCSANOW, &new_tio);

    fcntl(STDIN_FILENO, F_SETFL, O_NONBLOCK);
}

void reset_terminal() {
    tcsetattr(STDIN_FILENO, TCSANOW, &original_tio);
}

int read_input() {
    int ch = getchar();
    if (ch != EOF) return tolower(ch);
    return 0;
}

void handle_input(GameState* game, int key) {
    switch (key) {
        case 'w':
            if (game->direction != DOWN) game->direction = UP;
            break;
        case 's':
            if (game->direction != UP) game->direction = DOWN;
            break;
        case 'a':
            if (game->direction != RIGHT) game->direction = LEFT;
            break;
        case 'd':
            if (game->direction != LEFT) game->direction = RIGHT;
            break;
        case 'q':
            game->is_alive = 0;
            break;
    }
}

//Testing purposes

void print_game_state(GameState* game) {
    printf("Snake length: %d\n", game->snake_length);
    printf("Direction %d\n", game->direction);
//    printf("Food: %d\n", game->food_x, game->food_y);

    for (int i = 0; i < game->snake_length; i++) {
        printf("Segment %d -> (%d, %d)\n", i, game->snake_x[i], game->snake_y[i]);
    }
}

//int main() {
//    GameState game;
//    init_game(&game);
//    setup_terminal();
//
//    while (game.is_alive) {
//        int key = read_input();
//        handle_input(&game, key);
//        render_game(&game);
//        move_snake(&game);
//        usleep(200000); // 200ms per tick
//    }
//
//    reset_terminal();
//    render_game(&game);
//    printf("Game Over!\n");
//    return 0;
//}


