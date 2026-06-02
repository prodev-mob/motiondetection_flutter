# Motion Detection Flutter

This README provides a step-by-step guide on using motion detection and accelerometer-based interactions in Flutter using the `sensors_plus` package.

## Getting Started

## 1. Dependencies

Add the following dependencies in your `pubspec.yaml` file:

```yaml
sensors_plus: ^7.0.0
flame: ^1.35.1
audioplayers: ^6.7.0
vibration: ^3.1.8
```

Install dependencies:

```bash
flutter pub get
```

---

## 2. Features Included

### Sensor Ball Demo

A simple accelerometer-based game where a ball moves according to the device's tilt.

#### Features

* Real-time accelerometer tracking
* Device tilt detection
* Goal-based gameplay
* Reset functionality

---

### Tilt Racing Game

A racing game controlled entirely by tilting the device.

#### Features

* Tilt-based car movement
* Collision detection
* Dynamic obstacle generation
* Score tracking
* Game restart functionality

---

### Anti-Theft Alarm

A motion detection demo that triggers an alarm when movement is detected.

#### Features

* Motion detection using accelerometer data
* Adjustable sensitivity control
* Alarm sound playback
* Device vibration feedback
* Start/Stop alarm controls

---

## 3. Project Structure

```text
lib/
├── main.dart
├── home_screen.dart
├── sensor_ball_demo_screen.dart
├── tilt_racing_game_screen.dart
└── anti_theft_alarm_screen.dart

assets/
└── sounds/
    └── alarm.mp3
```

---

## 4. How Motion Detection Works

The application listens to accelerometer sensor events using:

```dart
accelerometerEventStream()
```

Example:

```dart
accelerometerEventStream().listen((event) {
  print('X: ${event.x}');
  print('Y: ${event.y}');
  print('Z: ${event.z}');
});
```

The sensor continuously provides:

* X-axis movement
* Y-axis movement
* Z-axis movement

These values are used to:

* Detect device movement
* Detect device tilt
* Control game objects
* Trigger anti-theft alarms

---

## 5. Sensor Stream Management

Always cancel sensor subscriptions when the screen is disposed to prevent memory leaks.

```dart
StreamSubscription<AccelerometerEvent>? accelerometerSubscription;

@override
void dispose() {
  accelerometerSubscription?.cancel();
  super.dispose();
}
```

---

## 6. Motion Detection Example

Detect movement using accelerometer data:

```dart
final movement = sqrt(
  event.x * event.x +
  event.y * event.y +
  event.z * event.z,
);

final movementChange = (movement - 9.8).abs();

if (movementChange > sensitivity) {
  // Motion detected
}
```

---

## 7. Additional Packages Usage

### Audio Playback

Used for triggering alarm sounds.

```dart
final player = AudioPlayer();

await player.play(
  AssetSource('sounds/alarm.mp3'),
);
```

### Device Vibration

Used to provide haptic feedback when motion is detected.

```dart
if (await Vibration.hasVibrator()) {
  Vibration.vibrate();
}
```