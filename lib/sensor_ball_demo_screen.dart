import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorBallDemoScreen extends StatefulWidget {
  const SensorBallDemoScreen({super.key});

  @override
  State<SensorBallDemoScreen> createState() => _SensorBallDemoScreenState();
}

class _SensorBallDemoScreenState extends State<SensorBallDemoScreen> {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;

  double x = 0;
  double y = 0;

  double sensorX = 0;
  double sensorY = 0;
  double sensorZ = 0;

  bool isWin = false;

  static const double ballSize = 60;
  static const double holeSize = 90;
  static const double speed = 4;

  @override
  void initState() {
    super.initState();

    _accelerometerSubscription = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
          (event) {
        if (!mounted || isWin) return;

        setState(() {
          sensorX = event.x;
          sensorY = event.y;
          sensorZ = event.z;

          x -= event.x * speed;
          y += event.y * speed;
        });
      },
      onError: (_) {
        debugPrint('Accelerometer not available');
      },
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      x = 0;
      y = 0;
      isWin = false;
    });
  }

  bool _checkWin({
    required double ballX,
    required double ballY,
    required double holeX,
    required double holeY,
  }) {
    return (ballX - holeX).abs() < 35 && (ballY - holeY).abs() < 35;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12051A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12051A),
        foregroundColor: Colors.white,
        title: const Text('Sensors Plus Game'),
        actions: [
          IconButton(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxX = (constraints.maxWidth - ballSize) / 2;
          final maxY = (constraints.maxHeight - ballSize) / 2;

          final safeX = x.clamp(-maxX, maxX).toDouble();
          final safeY = y.clamp(-maxY, maxY).toDouble();

          final holeX = maxX - 70;
          final holeY = -maxY + 120;

          final hasWon = _checkWin(
            ballX: safeX,
            ballY: safeY,
            holeX: holeX,
            holeY: holeY,
          );

          if (hasWon && !isWin) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              setState(() {
                isWin = true;
              });
            });
          }

          return Stack(
            children: [
              Positioned(
                top: 20,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tilt your phone and move the ball into the hole',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // const SizedBox(height: 8),
                      // Text(
                      //   'X: ${sensorX.toStringAsFixed(2)}   '
                      //       'Y: ${sensorY.toStringAsFixed(2)}   '
                      //       'Z: ${sensorZ.toStringAsFixed(2)}',
                      //   style: const TextStyle(
                      //     color: Colors.white70,
                      //     fontSize: 13,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),

              Center(
                child: Transform.translate(
                  offset: Offset(holeX, holeY),
                  child: Container(
                    width: holeSize,
                    height: holeSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black,
                      border: Border.all(color: Colors.white30, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purpleAccent.withValues(alpha: 0.35),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'GOAL',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 60),
                  curve: Curves.linear,
                  transform: Matrix4.translationValues(safeX, safeY, 0),
                  width: ballSize,
                  height: ballSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.pink],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.sports_baseball,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),

              if (isWin)
                Container(
                  color: Colors.black.withValues(alpha: 0.55),
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF21102D),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events,
                            size: 70,
                            color: Colors.amber,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'You Win!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'You moved the ball into the goal using phone tilt.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _resetGame,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Play Again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}