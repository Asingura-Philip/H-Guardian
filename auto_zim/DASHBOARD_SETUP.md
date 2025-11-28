# Harmony Guardian Dashboard Setup Guide

## ✅ Fixed: ArduinoJson Library Error

The code has been updated to **remove the ArduinoJson dependency**. All JSON is now constructed manually using String concatenation, so you don't need to install any additional libraries!

## 📋 Required Libraries (Already Included)

The following libraries are already included with ESP8266 board support:
- ✅ `ESP8266WiFi.h` - WiFi connectivity
- ✅ `ESP8266WebServer.h` - Web server functionality
- ✅ `WiFiClient.h` - HTTP client

**No additional libraries needed!**

## 🚀 Quick Start

### 1. Upload the Code

1. Open `harmony_guardian.ino` in Arduino IDE
2. Update your WiFi credentials (lines 100-101):
   ```cpp
   const char* WIFI_SSID = "YOUR_WIFI_NAME";
   const char* WIFI_PASS = "YOUR_WIFI_PASSWORD";
   ```
3. Upload to your ESP8266

### 2. Find Your Device IP

After uploading, open **Serial Monitor** (115200 baud). You'll see:
```
WiFi Connected! IP: 192.168.1.XXX
Web server started!
Open browser to: http://192.168.1.XXX
```

### 3. Access the Dashboard

1. Open a web browser on any device connected to the same WiFi network
2. Navigate to: `http://[YOUR_ESP8266_IP]`
   - Example: `http://192.168.1.100`
3. The dashboard will automatically load!

## 📊 Dashboard Features

### Real-Time Monitoring
- **Heart Rate**: Live BPM readings with IR signal strength
- **SpO2**: Oxygen saturation percentage
- **Motion**: Acceleration magnitude for stimming detection
- **GSR**: Skin conductance (when connected)

### Visualizations
- **Heart Rate Chart**: Real-time line graph showing heart rate over time
- **Motion Chart**: Real-time acceleration data
- **Alert Badges**: Visual indicators for stress/stimming detection

### Settings
- **Heart Rate Threshold**: Adjust when alerts trigger (default: 110 BPM)
- **Motion Threshold**: Adjust stimming detection sensitivity (default: 15.0 m/s²)
- **Save Thresholds**: Updates device settings in real-time

## 🔌 API Endpoints

The ESP8266 exposes RESTful API endpoints:

### GET `/api/data`
Returns current sensor readings:
```json
{
  "heartRate": 72,
  "spo2": 95,
  "gsr": 450,
  "motion": 9.8,
  "irValue": 25000,
  "sensorDetecting": true,
  "peakCount": 5,
  "stimmingDetected": false,
  "stressDetected": false,
  "alertActive": false,
  "timestamp": 123456
}
```

### GET `/api/status`
Returns device status:
```json
{
  "wifiConnected": true,
  "ipAddress": "192.168.1.100",
  "rssi": -45,
  "uptime": 3600,
  "hrThreshold": 110,
  "gsrThreshold": 550,
  "motionThreshold": 15.0
}
```

### POST `/api/thresholds`
Update device thresholds:
```json
{
  "hrThreshold": 120,
  "motionThreshold": 18.0
}
```

## 🌐 Network Requirements

- **Same WiFi Network**: Your computer/phone must be on the same WiFi network as the ESP8266
- **No Internet Required**: The dashboard works entirely on your local network
- **Mobile Friendly**: The dashboard is responsive and works on phones/tablets

## 🐛 Troubleshooting

### Can't Connect to Dashboard
1. **Check IP Address**: Verify the IP shown in Serial Monitor
2. **Check WiFi**: Ensure your device is on the same network
3. **Firewall**: Temporarily disable firewall to test
4. **Try Different Browser**: Chrome, Firefox, Edge all work

### Dashboard Shows "Disconnected"
1. **Check ESP8266**: Ensure it's powered and connected to WiFi
2. **Check Serial Monitor**: Look for error messages
3. **Refresh Browser**: Press F5 to reload
4. **Check IP**: The IP might have changed (check Serial Monitor again)

### No Data Showing
1. **Place Finger**: Ensure finger is on MAX30102 sensor
2. **Wait 10-15 seconds**: Heart rate detection takes time
3. **Check Serial Monitor**: Verify sensors are working
4. **Check API**: Try accessing `http://[IP]/api/data` directly in browser

## 📱 Mobile App (Future)

The dashboard is designed to be mobile-responsive. For a native mobile app:
- Use the same API endpoints (`/api/data`, `/api/status`, `/api/thresholds`)
- Build with React Native, Flutter, or native iOS/Android
- The API is RESTful and JSON-based, making integration easy

## 🔒 Security Notes

⚠️ **Important**: This is a development/prototype setup. For production:
- Add authentication/authorization
- Use HTTPS (requires SSL certificate)
- Implement rate limiting
- Add input validation
- Consider using MQTT for IoT communication

## 📝 Next Steps

1. ✅ Upload code to ESP8266
2. ✅ Connect to WiFi
3. ✅ Access dashboard in browser
4. 🔄 Calibrate thresholds for your user
5. 🔄 Monitor real-time data
6. 🔄 Build mobile app (optional)

---

**Need Help?** Check the Serial Monitor for detailed debug information!

