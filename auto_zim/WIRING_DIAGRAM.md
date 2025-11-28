# Harmony Guardian - Wiring Diagram

## Component Connections

### Power Distribution
```
5V Power Supply (USB or External)
├── ESP8266 VIN (5V input)
├── MAX30102 VIN (3.3V via regulator or direct if 3.3V supply)
├── MPU6050 VCC (3.3V)
├── LCD VCC (5V)
├── Buzzer + (5V)
└── Vibration Motor + (5V, may need transistor driver)

GND (Common Ground)
├── ESP8266 GND
├── MAX30102 GND
├── MPU6050 GND
├── LCD GND
├── GSR Sensor GND
├── Buzzer -
├── Vibration Motor -
└── All LED cathodes (if common cathode) or individual GND
```

### I2C Bus (Shared Connection)
```
ESP8266 D2 (SDA) ──┬── MAX30102 SDA
                   ├── MPU6050 SDA
                   └── LCD SDA

ESP8266 D1 (SCL) ──┬── MAX30102 SCL
                   ├── MPU6050 SCL
                   └── LCD SCL

I2C Pull-up Resistors (4.7kΩ):
SDA ──[4.7kΩ]── 3.3V
SCL ──[4.7kΩ]── 3.3V
```

### Individual Component Connections

#### MAX30102 Heart Rate Sensor
```
MAX30102    →  ESP8266
─────────────────────────
VIN         →  3.3V (or 5V with onboard regulator)
GND         →  GND
SDA         →  D2 (I2C SDA)
SCL         →  D1 (I2C SCL)
INT         →  (Not used, can leave unconnected)
```

#### MPU6050 Accelerometer/Gyroscope
```
MPU6050     →  ESP8266
─────────────────────────
VCC         →  3.3V
GND         →  GND
SDA         →  D2 (I2C SDA)
SCL         →  D1 (I2C SCL)
AD0         →  GND (sets address to 0x68)
INT         →  (Not used, can leave unconnected)
```

#### 16x2 I2C LCD Display
```
LCD Module   →  ESP8266
─────────────────────────
VCC          →  5V
GND          →  GND
SDA          →  D2 (I2C SDA)
SCL          →  D1 (I2C SCL)
```

**Note**: LCD I2C address is typically 0x27 or 0x3F. Use `i2c_scanner.ino` to find the correct address.

#### GSR (Galvanic Skin Response) Sensor
```
GSR Sensor  →  ESP8266
─────────────────────────
Signal      →  A0 (Analog input)
VCC         →  3.3V (or 5V depending on sensor)
GND         →  GND
```

**Note**: GSR sensors vary. Some have 3 pins (VCC, GND, Signal), others have 4 pins. Check your sensor datasheet.

#### RGB LED
```
RGB LED (Individual LEDs or Common Cathode)
─────────────────────────────────────────────
Red LED Anode   →  D7 (via 220Ω resistor)
Green LED Anode →  D4 (via 220Ω resistor)
Blue LED Anode  →  D8 (via 220Ω resistor)
All Cathodes    →  GND
```

**Alternative (Common Anode RGB LED)**:
```
Red LED Cathode   →  D7 (via 220Ω resistor)
Green LED Cathode →  D4 (via 220Ω resistor)
Blue LED Cathode  →  D8 (via 220Ω resistor)
All Anodes        →  3.3V or 5V
```

**Note**: If using common anode, you'll need to invert the logic in code (LOW = ON, HIGH = OFF).

#### Buzzer
```
Active Buzzer  →  ESP8266
───────────────────────────
+ (Positive)   →  D6
- (Negative)   →  GND
```

**Note**: Active buzzers have built-in oscillator. For passive buzzers, use PWM pin and `tone()` function.

#### Vibration Motor
```
Vibration Motor  →  ESP8266
─────────────────────────────
+ (Positive)     →  D5
- (Negative)    →  GND
```

**Note**: Small vibration motors may work directly. Larger motors may need a transistor driver (NPN like 2N2222 or MOSFET).

### Transistor Driver for Vibration Motor (If Needed)
```
Vibration Motor Circuit:
─────────────────────────
ESP8266 D5 ──[1kΩ resistor]── Base of NPN Transistor (2N2222)
Transistor Emitter ── GND
Transistor Collector ── Vibration Motor +
Vibration Motor - ── GND
Motor Power (5V) ── Collector (via motor)
```

## Complete Pin Summary

| ESP8266 Pin | Function | Component |
|-------------|----------|-----------|
| D1 | I2C SCL | MAX30102, MPU6050, LCD |
| D2 | I2C SDA | MAX30102, MPU6050, LCD |
| D4 | Digital Out | Green LED |
| D5 | Digital Out | Vibration Motor |
| D6 | Digital Out | Buzzer |
| D7 | Digital Out | Red LED |
| D8 | Digital Out | Blue LED |
| A0 | Analog In | GSR Sensor |

## Power Considerations

### Current Requirements (Approximate)
- ESP8266: ~80-170mA (active)
- MAX30102: ~1-6mA
- MPU6050: ~3.5mA
- LCD: ~20-40mA
- LEDs: ~20mA each (with 220Ω resistors)
- Buzzer: ~30mA
- Vibration Motor: ~50-100mA

**Total**: ~300-500mA typical, up to 700mA peak

### Power Supply Options
1. **USB Power**: 5V via USB cable (500mA typical, may need powered USB hub)
2. **External 5V Supply**: 1A+ recommended for stability
3. **Battery**: 3.7V LiPo with 5V boost converter, or 5V power bank

## Safety Notes

⚠️ **Important**:
- Always use current-limiting resistors for LEDs (220Ω recommended)
- Check voltage requirements for each component (3.3V vs 5V)
- Use level shifters if mixing 3.3V and 5V I2C devices
- Ensure common ground connection for all components
- Add decoupling capacitors (10µF) near power pins of sensors
- Test each component individually before full assembly

## Breadboard Layout Suggestion

```
Left Side (Power Rails):
  - Top rail: 5V (red)
  - Bottom rail: GND (blue)

Right Side (Component Area):
  - ESP8266 in center
  - I2C devices (MAX30102, MPU6050, LCD) on right
  - LEDs, buzzer, motor on left
  - GSR sensor connected to A0
```

## Testing Checklist

- [ ] Power LED on ESP8266 lights up
- [ ] I2C scanner detects all devices
- [ ] LCD displays text
- [ ] MAX30102 detects finger (heart rate reading)
- [ ] MPU6050 responds to movement
- [ ] GSR sensor gives analog readings
- [ ] LEDs light up individually
- [ ] Buzzer makes sound
- [ ] Vibration motor activates

## Troubleshooting Connections

1. **No I2C devices found**: Check SDA/SCL connections, verify pull-up resistors
2. **LCD not working**: Verify I2C address, check power (5V), adjust contrast
3. **Sensors not responding**: Check power supply (3.3V), verify I2C address
4. **LEDs not lighting**: Check resistor values, verify pin connections, test with multimeter
5. **Buzzer silent**: Verify it's an active buzzer, check polarity
6. **Motor not vibrating**: May need transistor driver, check current requirements

