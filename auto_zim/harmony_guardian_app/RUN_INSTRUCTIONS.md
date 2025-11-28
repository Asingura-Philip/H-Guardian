# How to Run Harmony Guardian Mobile App

## Quick Start

### Option 1: Run on Web (Easiest)
```bash
cd harmony_guardian_app
flutter run -d chrome
```
This will open the app in your Chrome browser.

### Option 2: Run on Android Emulator
1. Open Android Studio
2. Start an Android emulator
3. Run:
```bash
cd harmony_guardian_app
flutter run
```

### Option 3: Run on Physical Device
1. Connect your Android phone via USB (enable USB debugging)
2. Or connect your iPhone (requires Mac and Xcode)
3. Run:
```bash
cd harmony_guardian_app
flutter run
```

## First Time Setup

### 1. Install Flutter (if not already installed)
- Download from: https://flutter.dev/docs/get-started/install
- Add Flutter to your PATH

### 2. Verify Installation
```bash
flutter doctor
```
This will check if everything is set up correctly.

### 3. Install Dependencies
```bash
cd harmony_guardian_app
flutter pub get
```

## Configuration

### Before Running:
1. **Update Device IP**: 
   - Open `lib/services/api_service.dart`
   - Change `defaultIp` to your ESP8266 IP address
   - Or configure it in the app Settings after launching

2. **Ensure ESP8266 is Running**:
   - Upload `harmony_guardian.ino` to your ESP8266
   - Connect to WiFi
   - Note the IP address from Serial Monitor

## Troubleshooting

### "No devices found"
- For Android: Start an emulator or connect a physical device
- For iOS: Requires Mac with Xcode
- For Web: Use `flutter run -d chrome`

### "Connection refused" or "Can't connect to device"
- Check ESP8266 IP address in Settings
- Ensure phone and ESP8266 are on same WiFi network
- Verify ESP8266 web server is running (check Serial Monitor)

### Build Errors
```bash
flutter clean
flutter pub get
flutter run
```

## Development Tips

### Hot Reload
- Press `r` in terminal to hot reload
- Press `R` to hot restart
- Press `q` to quit

### Debug Mode
- Use `flutter run --debug` for debugging
- Check console for API errors

## Next Steps

1. ✅ Run the app
2. ✅ Go to Settings
3. ✅ Enter ESP8266 IP address
4. ✅ View real-time sensor data
5. ✅ Adjust thresholds as needed

---

**Need Help?** Check the main README.md for more details!

