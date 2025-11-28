# Harmony Guardian Mobile App

A Flutter mobile application for monitoring the Harmony Guardian wearable device.

## Features

- 📊 **Real-time Monitoring**: Live sensor data from ESP8266 device
- 📈 **Interactive Charts**: Heart rate and motion activity visualization
- ⚙️ **Settings Management**: Configure device IP and alert thresholds
- 🔔 **Alert Notifications**: Visual alerts for stress and stimming detection
- 📱 **Cross-platform**: Works on iOS and Android

## Setup

### Prerequisites

1. **Flutter SDK**: Install Flutter from [flutter.dev](https://flutter.dev)
2. **Dart SDK**: Included with Flutter
3. **IDE**: Android Studio, VS Code, or any Flutter-compatible IDE

### Installation

1. **Navigate to the app directory**:
   ```bash
   cd harmony_guardian_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## Configuration

### Device IP Address

1. Open the app
2. Go to Settings (gear icon)
3. Enter your ESP8266 IP address (e.g., `192.168.1.100`)
4. Tap "Save IP Address"

### Alert Thresholds

1. Go to Settings
2. Adjust Heart Rate Threshold (default: 110 BPM)
3. Adjust Motion Threshold (default: 15.0 m/s²)
4. Tap "Save Thresholds" to send to device

## Project Structure

```
harmony_guardian_app/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/
│   │   └── device_data.dart     # Data models
│   ├── screens/
│   │   ├── home_screen.dart      # Main dashboard
│   │   └── settings_screen.dart  # Settings page
│   ├── services/
│   │   └── api_service.dart      # API communication
│   ├── providers/
│   │   ├── device_provider.dart   # Device state management
│   │   └── settings_provider.dart # Settings state management
│   └── widgets/
│       ├── sensor_card.dart       # Sensor display card
│       ├── status_indicator.dart  # Connection status
│       ├── heart_rate_chart.dart  # Heart rate chart
│       └── motion_chart.dart      # Motion chart
├── assets/
│   └── images/                   # App images
└── pubspec.yaml                  # Dependencies
```

## API Integration

The app communicates with the ESP8266 device via REST API:

- `GET /api/data` - Fetch current sensor readings
- `GET /api/status` - Get device status
- `POST /api/thresholds` - Update alert thresholds

## Building for Production

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release
```

## Troubleshooting

### Can't Connect to Device

1. Ensure ESP8266 is powered and connected to WiFi
2. Verify IP address in Settings matches device IP
3. Check that phone and ESP8266 are on same WiFi network
4. Check Serial Monitor on ESP8266 for IP address

### No Data Showing

1. Place finger on MAX30102 sensor
2. Wait 10-15 seconds for heart rate detection
3. Pull down to refresh on home screen
4. Check device connection status indicator

## Dependencies

- `provider` - State management
- `http` - HTTP client for API calls
- `fl_chart` - Beautiful charts
- `shared_preferences` - Local storage
- `google_fonts` - Typography

## License

This project is part of the Harmony Guardian system.

