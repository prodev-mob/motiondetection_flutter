import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

class AntiTheftAlarmScreen extends StatefulWidget {
  const AntiTheftAlarmScreen({super.key});

  @override
  State<AntiTheftAlarmScreen> createState() => _AntiTheftAlarmScreenState();
}

class _AntiTheftAlarmScreenState extends State<AntiTheftAlarmScreen> {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;

  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isAlarmActive = false;
  bool _isAlarmRinging = false;

  double _lastMovement = 0;
  double _sensitivity = 2.5;



  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _activateAlarm() {
    setState(() {
      _isAlarmActive = true;
      _isAlarmRinging = false;
      _lastMovement = 0;
    });

    _accelerometerSubscription?.cancel();

    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      final movement = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      final movementChange = (movement - 9.8).abs();

      setState(() {
        _lastMovement = movementChange;
      });

      if (_isAlarmActive &&
          !_isAlarmRinging &&
          movementChange > _sensitivity) {
        _startAlarm();
      }
    });
  }

  Future<void> _startAlarm() async {
    setState(() {
      _isAlarmRinging = true;
    });

    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(
        pattern: [0, 500, 300, 500, 300, 700],
        repeat: 1,
      );
    }

    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    try {
      await _audioPlayer.play(
        AssetSource('sounds/alarm.mp3'),
      );

      debugPrint("Alarm started");
    } catch (e) {
      debugPrint("Audio Error: $e");
    }
  }

  Future<void> _stopAlarm() async {
    await _audioPlayer.stop();
    await Vibration.cancel();

    await _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;

    setState(() {
      _isAlarmActive = false;
      _isAlarmRinging = false;
      _lastMovement = 0;
    });
  }

  Color get _backgroundColor {
    if (_isAlarmRinging) return Colors.red.shade700;
    if (_isAlarmActive) return Colors.green.shade700;
    return Colors.blueGrey.shade900;
  }

  String get _statusText {
    if (_isAlarmRinging) return 'Movement Detected!';
    if (_isAlarmActive) return 'Alarm Activated';
    return 'Alarm Disabled';
  }

  IconData get _statusIcon {
    if (_isAlarmRinging) return Icons.warning_rounded;
    if (_isAlarmActive) return Icons.security_rounded;
    return Icons.lock_open_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Anti-Theft Alarm',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [

              Icon(
                _statusIcon,
                size: 110,
                color: Colors.white,
              ),

              const SizedBox(height: 24),

              Text(
                _statusText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Movement: ${_lastMovement.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 40),

              Text(
                'Sensitivity: ${_sensitivity.toStringAsFixed(1)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),

              Slider(
                value: _sensitivity,
                min: 1.0,
                max: 8.0,
                divisions: 14,
                label: _sensitivity.toStringAsFixed(1),
                onChanged: _isAlarmActive
                    ? null
                    : (value) {
                  setState(() {
                    _sensitivity = value;
                  });
                },
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isAlarmRinging || _isAlarmActive
                      ? _stopAlarm
                      : _activateAlarm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _isAlarmRinging
                        ? Colors.red
                        : Colors.black,
                  ),
                  child: Text(
                    _isAlarmRinging || _isAlarmActive
                        ? 'Stop Alarm'
                        : 'Activate Alarm',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}