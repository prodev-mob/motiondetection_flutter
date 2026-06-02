import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class TiltRacingGameScreen extends StatefulWidget {
  const TiltRacingGameScreen({super.key});

  @override
  State<TiltRacingGameScreen> createState() => _TiltRacingGameScreenState();
}

class _TiltRacingGameScreenState extends State<TiltRacingGameScreen> {
  StreamSubscription<AccelerometerEvent>? accelerometerSubscription;

  Timer? gameTimer;

  final Random random = Random();

  double playerX = 0;

  List<Map<String, double>> enemies = [];

  double roadLineOffset = 0;

  int score = 0;

  bool isGameOver = false;

  static const double playerWidth = 70;
  static const double playerHeight = 120;

  static const double enemyWidth = 70;
  static const double enemyHeight = 120;

  static const double playerYPosition = 280;

  double enemySpeed = 7;

  @override
  void initState() {
    super.initState();

    _startSensors();
    _startGameLoop();
    _createEnemies();
  }

  void _createEnemies() {
    final lanes = [-120.0, 0.0, 120.0];

    enemies = List.generate(3, (index) {
      return {'x': lanes[random.nextInt(lanes.length)], 'y': -400.0 * (index + 1)};
    });
  }

  void _startSensors() {
    accelerometerSubscription = accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen((event) {
      if (!mounted || isGameOver) return;

      setState(() {
        playerX -= event.x * 4;
      });
    });
  }

  void _startGameLoop() {
    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted || isGameOver) return;

      setState(() {
        for (var enemy in enemies) {
          enemy['y'] = enemy['y']! + enemySpeed;

          if (enemy['y']! > MediaQuery.of(context).size.height + 200) {
            enemy['y'] = -300;

            final lanes = [-120.0, 0.0, 120.0];

            enemy['x'] = lanes[random.nextInt(lanes.length)];
          }
        }

        roadLineOffset += enemySpeed;

        if (roadLineOffset > 80) {
          roadLineOffset = 0;
        }

        score++;

        if (score % 500 == 0) {
          enemySpeed += 0.5;
        }
      });

      _checkCollision();
    });
  }

  void _checkCollision() {
    final playerRect = Rect.fromCenter(
      center: Offset(playerX, playerYPosition),
      width: playerWidth,
      height: playerHeight,
    );

    for (var enemy in enemies) {
      final enemyRect = Rect.fromCenter(
        center: Offset(enemy['x']!, enemy['y']!),
        width: enemyWidth,
        height: enemyHeight,
      );

      if (playerRect.overlaps(enemyRect)) {
        setState(() {
          isGameOver = true;
        });

        break;
      }
    }
  }

  Widget _buildEnemyCars() {
    return Stack(
      children: enemies.map((enemy) {
        return Center(
          child: Transform.translate(
            offset: Offset(enemy['x']!, enemy['y']!),
            child: Container(
              width: enemyWidth,
              height: enemyHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(colors: [Colors.purple, Colors.pink]),
                boxShadow: [BoxShadow(color: Colors.pink.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2)],
              ),
              child: const Icon(Icons.local_fire_department, color: Colors.white, size: 42),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _restartGame() {
    setState(() {
      playerX = 0;

      score = 0;

      enemySpeed = 7;

      isGameOver = false;

      _createEnemies();
    });
  }

  @override
  void dispose() {
    accelerometerSubscription?.cancel();
    gameTimer?.cancel();
    super.dispose();
  }

  Widget _buildRoadLines() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: List.generate(20, (index) {
            return Positioned(
              top: (index * 100) + roadLineOffset - 100,
              left: constraints.maxWidth / 2 - 5,
              child: Container(width: 10, height: 60, color: Colors.white54),
            );
          }),
        );
      },
    );
  }

  Widget _buildPlayerCar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Transform.translate(
        offset: Offset(playerX, -40),
        child: Container(
          width: playerWidth,
          height: playerHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(colors: [Colors.orange, Colors.deepOrange]),
            boxShadow: [BoxShadow(color: Colors.orange.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2)],
          ),
          child: const Icon(Icons.directions_car, color: Colors.white, size: 42),
        ),
      ),
    );
  }


  Widget _buildScoreBoard() {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              'Score : $score',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOver() {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1D1028),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_rounded, color: Colors.red, size: 80),
              const SizedBox(height: 16),
              const Text(
                'Game Over',
                style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text('Final Score : $score', style: const TextStyle(color: Colors.white70, fontSize: 18)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _restartGame,
                icon: const Icon(Icons.refresh),
                label: const Text('Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final maxMovement = (screenWidth / 2) - (playerWidth / 2) - 20;

    playerX = playerX.clamp(-maxMovement, maxMovement);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0314),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1A0A24),
                  Color(0xFF0E0314),
                ],
              ),
            ),
          ),

          _buildRoadLines(),

          Positioned(
            left: 20,
            top: 0,
            bottom: 0,
            child: Container(
              width: 6,
              color: Colors.white24,
            ),
          ),

          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Container(
              width: 6,
              color: Colors.white24,
            ),
          ),

          _buildEnemyCars(),

          _buildPlayerCar(),

          _buildScoreBoard(),

          Positioned(
            top: 55,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: const Text(
                'Tilt Phone',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          if (isGameOver) _buildGameOver(),
        ],
      ),
    );
  }
}
