# Setup Notes untuk Sensor App

## Struktur File
```
sensor_app/
├── lib/
│   ├── main.dart                          # Entry point & Navigation
│   ├── screens/
│   │   ├── accelerometer_screen.dart      # Tab 1: Accelerometer
│   │   ├── gyroscope_screen.dart          # Tab 2: Gyroscope
│   │   └── magnetometer_screen.dart       # Tab 3: Magnetometer
│   └── widgets/
│       └── sensor_widgets.dart            # Reusable widgets
└── pubspec.yaml
```

## Cara Setup

### 1. Buat Project Flutter Baru
```bash
flutter create sensor_app
cd sensor_app
```

### 2. Copy semua file ke project
Salin file-file dari zip ini ke project Flutter kamu.

### 3. Install dependencies
```bash
flutter pub get
```

### 4. (Android) Pastikan minSdkVersion
Di `android/app/build.gradle`:
```gradle
defaultConfig {
    minSdkVersion 21  # Minimal 21 untuk sensors_plus
}
```

### 5. Run
```bash
flutter run
```

## Dependencies yang Digunakan
- `sensors_plus: ^4.0.2` — Akses sensor accelerometer, gyroscope, magnetometer
- `fl_chart: ^0.68.0` — Real-time line chart

## Fitur per Screen

### Tab 1 - Accelerometer (m/s²)
- Real-time X, Y, Z values dengan progress bar
- Magnitude calculator (|a| = √(x²+y²+z²))
- Status: Still / Moving / Shaking
- Real-time line chart

### Tab 2 - Gyroscope (rad/s)
- Real-time X (Roll), Y (Pitch), Z (Yaw)
- Animated rotation wheel visual
- Status: Stationary / Slow / Rotating / Fast Spin
- Real-time line chart

### Tab 3 - Magnetometer (µT)
- Real-time X, Y, Z magnetic field
- Compass needle dengan arah kardinal (N, NE, E, dst)
- Field strength indicator
- Real-time line chart

## Catatan
- Sensor fisik hanya berfungsi di device nyata (bukan emulator)
- Di emulator, nilai sensor akan 0 atau tidak berubah
- Pastikan device support semua 3 sensor (kebanyakan HP modern support)
