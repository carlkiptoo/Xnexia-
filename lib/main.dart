import 'dart:async';
import 'package:flutter/material.dart';
import 'snake_engine.dart';
import 'dart:ffi' as ffi;
import 'game_state.dart';

const int GRID_SIZE = 20;
void main() {
  runApp(const SnakeApp());
}

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XNexia',
      theme: ThemeData.light(),
      home: const SnakeGameScreen(),
    );
  }
}

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  late SnakeEngine engine;
  Timer? gameTimer;
  final int tickMills = 200;

  @override
  void initState() {
    super.initState();
    engine = SnakeEngine();
    engine.initialize();

    gameTimer = Timer.periodic(Duration(milliseconds: tickMills), (_) {
      setState(() {
        engine.update(engine.directionToInt(engine.currentDirection));
      });
    });
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void _onSwipe(Direction dir) {
    setState(() {
      engine.currentDirection = dir;
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = engine.gameState;

    return Scaffold(
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.delta.dy < 0) _onSwipe(Direction.up);
          if (details.delta.dy > 0) _onSwipe(Direction.down);
        },
        onHorizontalDragUpdate: (details) {
          if (details.delta.dx < 0) _onSwipe(Direction.left);
          if (details.delta.dx > 0) _onSwipe(Direction.right);
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🎮 The game board
            Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: CustomPaint(
                  painter: SnakePainter(gameState),
                ),
              ),
            ),

            // 🧮 The score overlay
            Positioned(
              top: 60,
              child: Text(
                'Score: ${engine.score}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            // 💀 Optional: Game over overlay
            if (!engine.isAlive)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.6),
                  child: const Center(
                    child: Text(
                      'GAME OVER',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

}

class SnakePainter extends CustomPainter {
  final GameState gameState;

  SnakePainter(this.gameState);

  @override
  void paint(Canvas canvas, Size size) {
    final paintSnake = Paint()..color = Colors.green;
    final paintFood = Paint()..color = Colors.red;
    final paintGrid = Paint()
      ..color = Colors.grey.shade800
      ..style = PaintingStyle.stroke;

    final cellWidth = size.width / GRID_SIZE;
    final cellHeight = size.height / GRID_SIZE;

    final snakeXPtr = gameState.snake_x;
    final snakeYPtr = gameState.snake_y;

    for (int i = 0; i < gameState.snake_length; i++) {
      final x = (snakeXPtr[i] % GRID_SIZE).toDouble() * cellWidth;
      final y = (snakeYPtr[i] % GRID_SIZE).toDouble() * cellHeight;
      canvas.drawRect(Rect.fromLTWH(x, y, cellWidth, cellHeight), paintSnake);
    }



    final fx = (gameState.food_x % GRID_SIZE) * cellWidth;
    final fy = (gameState.food_y % GRID_SIZE) * cellHeight;
    canvas.drawRect(Rect.fromLTWH(fx, fy, cellWidth, cellHeight), paintFood);

    for (int i = 0; i <= GRID_SIZE; i++) {
      canvas.drawLine(Offset(i * cellWidth, 0), Offset(i * cellWidth, size.height), paintGrid);
      canvas.drawLine(Offset(0, i * cellHeight), Offset(size.width, i * cellHeight), paintGrid);
    }
  }

  @override
  bool shouldRepaint(covariant SnakePainter oldDelegate) => true;
}





















