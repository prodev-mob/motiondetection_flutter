import 'package:flutter/material.dart';
import 'anti_theft_alarm_screen.dart';
import 'sensor_ball_demo_screen.dart';
import 'tilt_racing_game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Demos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildButton(
              context,
              title: 'Sensor Ball Demo',
              screen: const SensorBallDemoScreen(),
            ),
            const SizedBox(height: 16),
            _buildButton(
              context,
              title: 'Tilt Racing Game',
              screen: const TiltRacingGameScreen(),
            ),
            const SizedBox(height: 16),
            _buildButton(
              context,
              title: 'Anti-Theft Alarm',
              screen: const AntiTheftAlarmScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(
      BuildContext context, {
        required String title,
        required Widget screen,
      }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => screen,
            ),
          );
        },
        child: Text(title),
      ),
    );
  }
}