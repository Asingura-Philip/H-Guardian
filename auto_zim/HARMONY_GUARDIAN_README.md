# Harmony Guardian - Autism Assistive Wearable Device

## Overview
Harmony Guardian is an ESP8266-based wearable device designed to detect early physiological and behavioral signs of stress or emotional dysregulation in individuals with autism. The system continuously monitors heart rate, skin conductance, and body motion to provide timely alerts and feedback.

## Features
- **Heart Rate Monitoring**: MAX30102 sensor for continuous heart rate and SpO2 estimation
- **Stress Detection**: GSR (Galvanic Skin Response) sensor for skin conductance measurement
- **Motion Analysis**: MPU6050 accelerometer/gyroscope for detecting stimming behavior
- **Multi-Modal Feedback**:
  - RGB LED (visual alerts)
  - Buzzer (audible alerts)
  - Vibration motor (haptic feedback)
  - 16x2 I2C LCD (real-time data display)
- **Wi-Fi Connectivity**: Optional notifications to caregiver's device

## Hardware Requirements

### Components
- **ESP8266 NodeMCU** (or compatible ESP8266 board)
- **MAX30102** Heart Rate & SpO2 Sensor
- **GSR Sensor** (Galvanic Skin Response)
- **MPU6050** Accelerometer/Gyroscope
- **16x2 I2C LCD Display** (address 0x27 or 0x3F)
- **RGB LED** (common cathode or individual LEDs)
- **Active Buzzer** (5V)
- **Vibration Motor** (small DC motor with driver if needed)
- **Resistors**: 220Ω for LEDs, pull-up resistors for I2C
- **Breadboard & Jumper Wires**
- **Power Supply**: 5V, 1A+ recommended (USB or external)

### Pin Connections (ESP8266 NodeMCU)

| Component | Pin | Notes |
|-----------|-----|-------|
| I2C SDA | D2 | Shared for MAX30102, MPU6050, LCD |
| I2C SCL | D1 | Shared for MAX30102, MPU6050, LCD |
| GSR Sensor | A0 | Analog input |
| Buzzer | D6 | Digital output |
| Vibration Motor | D5 | Digital output (may need transistor driver) |
| LED Red | D7 | Digital output |
| LED Green | D4 | Digital output |
| LED Blue | D8 | Digital output |

### I2C Addresses
- **MAX30102**: 0x57 (default)
- **MPU6050**: 0x68 (default)
- **LCD**: 0x27 or 0x3F (use I2C scanner to find)

## Software Setup

### Required Arduino Libraries
Install these libraries via Arduino IDE Library Manager (Sketch → Include Library → Manage Libraries):

1. **SparkFun MAX3010x Pulse and Proximity Sensor Library**
   - Search for "SparkFun MAX3010x"
   - Author: SparkFun Electronics

2. **Adafruit MPU6050**
   - Search for "Adafruit MPU6050"
   - Author: Adafruit

3. **Adafruit Unified Sensor**
   - Search for "Adafruit Unified Sensor"
   - Author: Adafruit

4. **LiquidCrystal_I2C**
   - Search for "LiquidCrystal_I2C"
   - Author: Frank de Brabander

5. **ESP8266WiFi** (included with ESP8266 board support)

### Arduino IDE Configuration
1. Install ESP8266 Board Support:
   - File → Preferences → Additional Board Manager URLs
   - Add: `http://arduino.esp8266.com/stable/package_esp8266com_index.json`
   - Tools → Board → Boards Manager → Search "ESP8266" → Install

2. Select Board:
   - Tools → Board → NodeMCU 1.0 (ESP-12E Module)
   - Set CPU Frequency: 80 MHz
   - Flash Size: 4MB (FS:1MB OTA:~1019KB)
   - Upload Speed: 115200

### Code Configuration

1. **Wi-Fi Settings** (Optional):
   ```cpp
   const char* WIFI_SSID = "YOUR_SSID";
   const char* WIFI_PASS = "YOUR_PASSWORD";
   ```

2. **Threshold Calibration**:
   Adjust these values based on user baseline:
   ```cpp
   int HR_THRESHOLD = 110;        // Heart rate threshold (BPM)
   int GSR_THRESHOLD = 550;        // GSR threshold (0-1023)
   float MOTION_THRESHOLD = 15.0;  // Motion threshold (m/s²)
   int STIM_COUNT_WINDOW = 5;      // Stimming detection window
   ```

3. **LCD I2C Address**:
   If your LCD uses a different address, change:
   ```cpp
   LiquidCrystal_I2C lcd(0x27, 16, 2);  // Change 0x27 to 0x3F if needed
   ```

## Calibration Procedure

### 1. Heart Rate Calibration
- Place MAX30102 sensor firmly on finger (index or middle finger)
- Wait 10-15 seconds for stable readings
- Note baseline heart rate during calm state
- Set `HR_THRESHOLD` to 20-30 BPM above baseline

### 2. GSR Calibration
- Attach GSR electrodes to fingers (index and middle)
- Record readings during calm state (5 minutes)
- Calculate average and standard deviation
- Set `GSR_THRESHOLD` to average + 2× standard deviation

### 3. Motion Calibration
- Have user perform normal activities for 5 minutes
- Record maximum acceleration magnitude
- Set `MOTION_THRESHOLD` to 1.5× normal maximum
- Adjust `STIM_COUNT_WINDOW` based on stimming pattern duration

## Usage

1. **Upload Code**: Connect ESP8266 via USB and upload `harmony_guardian.ino`

2. **Power On**: Device will initialize sensors and display status on LCD

3. **Monitor**: Watch LCD for real-time readings:
   - Heart rate (BPM)
   - GSR value
   - Motion magnitude
   - SpO2 estimate

4. **Alerts**: When stress or stimming is detected:
   - Red LED blinks
   - Buzzer beeps
   - Vibration motor activates
   - LCD shows "STRESS ALERT!"

5. **Wi-Fi Notifications**: If configured, alerts are sent to server endpoint

## Troubleshooting

### MAX30102 Not Detected
- Check I2C connections (SDA/SCL)
- Verify sensor is powered (3.3V or 5V)
- Ensure finger is placed firmly on sensor
- Try I2C scanner to verify address (0x57)

### MPU6050 Not Detected
- Check I2C connections
- Verify power supply (3.3V)
- Use I2C scanner to find address (0x68)

### LCD Not Displaying
- Check I2C address (use scanner)
- Verify contrast potentiometer adjustment
- Check power supply (5V for LCD, 3.3V for ESP8266 logic)

### Unstable Readings
- Add decoupling capacitors (10µF) near sensors
- Use shorter jumper wires
- Ensure stable power supply (avoid USB power issues)
- Check for loose connections

### Wi-Fi Connection Issues
- Verify SSID and password
- Check signal strength
- Ensure 2.4GHz network (ESP8266 doesn't support 5GHz)
- Increase connection timeout if needed

## Safety Considerations

⚠️ **Important**:
- This device is for **assistive monitoring only**, not medical diagnosis
- Calibrate thresholds individually for each user
- Do not rely solely on automated alerts for critical situations
- Regular sensor maintenance and calibration required
- Ensure proper electrode hygiene for GSR sensor
- Consult healthcare professionals for medical interpretation

## Future Enhancements

- Bluetooth Low Energy (BLE) for direct phone connection
- Machine learning for personalized stress detection
- Data logging to SD card or cloud storage
- Multiple user profiles
- Adjustable alert sensitivity levels
- Mobile app integration

## License
This project is provided as-is for educational and assistive technology purposes.

## Support
For issues or questions, please refer to:
- Arduino ESP8266 documentation
- Sensor datasheets (MAX30102, MPU6050)
- I2C communication troubleshooting guides

---

**Version**: 1.0  
**Last Updated**: 2025  
**Author**: Harmony Guardian Development Team

