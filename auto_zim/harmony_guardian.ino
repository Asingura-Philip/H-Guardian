/************************************************************
  ESP8266 — Autism Assistive Wearable (Harmony Guardian)
  
  Sensors:
    - MAX30102 (heart rate + SpO2 estimate)
    - GSR (analog on A0)
    - MPU6050 (accelerometer/gyro)
  
  Feedback:
    - RGB LED (visual)
    - Buzzer (audible)
    - Vibration motor
    - 16x2 I2C LCD (user display)
  
  Network:
    - Optional Wi-Fi notification (HTTP POST placeholder)
  
  Pin Configuration (ESP8266 NodeMCU):
    - I2C: SDA = D2, SCL = D1
    - GSR: A0 (analog)
    - BUZZER: D6
    - VIBRATION: D5
    - LED_R: D7
    - LED_G: D4
    - LED_B: D8
  
  Notes:
    - Calibrate thresholds before real-world use
    - Ensure proper power supply (5V, 1A+ recommended)
    - I2C address for LCD may need adjustment (scan with I2C scanner)
************************************************************/

// ============ LIBRARIES ============
#include <Wire.h>
#include <MAX30105.h>          // SparkFun MAX3010x library
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>
#include <LiquidCrystal_I2C.h>
#include <ESP8266WiFi.h>
#include <WiFiClient.h>
#include <ESP8266WebServer.h>
// Note: Using manual JSON construction instead of ArduinoJson library

// ============ OBJECTS ============
MAX30105 particleSensor;
Adafruit_MPU6050 mpu;
LiquidCrystal_I2C lcd(0x27, 16, 2);  // Change I2C address if needed (0x27 or 0x3F)

// ============ PIN DEFINITIONS (ESP8266 NodeMCU-style) ============
#define GSR_PIN A0         // Analog pin for GSR sensor
#define BUZZER  D6         // Digital pin for buzzer
#define VIBRATION D5       // Digital pin for vibration motor
#define LED_R   D7         // Red LED pin
#define LED_G   D4         // Green LED pin (changed from D6 to avoid conflict)
#define LED_B   D8         // Blue LED pin
#define SOS_BUTTON D0      // Momentary button for manual SOS trigger (ACTIVE LOW)
#define RESET_BUTTON D3    // Momentary button to clear alarms (ACTIVE LOW)

// ============ I2C PINS (explicit for ESP8266) ============
#define I2C_SDA D2
#define I2C_SCL D1

// ============ THRESHOLDS & SETTINGS ============
int HR_THRESHOLD = 110;           // BPM above which considered high (adjust per user)
int GSR_THRESHOLD = 550;          // ADC reading threshold (0-1023); calibrate for your sensor
float MOTION_THRESHOLD = 15.0;    // Acceleration magnitude change threshold (m/s^2)
int STIM_COUNT_WINDOW = 5;        // Number of consecutive high-motion samples to consider stimming
int HR_WARNING_THRESHOLD = 100;   // Warning band before emergency
int HR_EMERGENCY_THRESHOLD = 130; // Emergency trigger for heart rate
int SPO2_WARNING_THRESHOLD = 94;  // Warning band for SpO2
int SPO2_EMERGENCY_THRESHOLD = 90;// Emergency trigger for SpO2
const float FALL_IMPACT_THRESHOLD = 27.0;   // m/s^2 spike that indicates a fall
const float FALL_STILL_THRESHOLD = 4.0;     // m/s^2 level considered motionless
const unsigned long FALL_CONFIRM_WINDOW = 1000; // ms to confirm stillness after impact

// MAX30102 settings
uint8_t ledBrightness = 0x0A;     // Sensor LED brightness (0x00-0xFF)
uint8_t sampleAverage = 4;        // Sample averaging
uint8_t ledMode = 2;              // 2 = Red only, 3 = Red + IR
int sampleRate = 100;             // Sample rate in Hz
int pulseWidth = 411;             // Pulse width in microseconds
int adcRange = 4096;               // ADC range

// Heart rate detection variables
const byte RATE_SIZE = 4;         // Increase for more averaging
byte rates[RATE_SIZE];
byte rateSpot = 0;
long lastBeat = 0;
float beatsPerMinute;
int beatAvg;

// IR value tracking for better detection
long irValue = 0;
long redValue = 0;
long lastIRValue = 0;
unsigned long lastIRRead = 0;
bool sensorDetecting = false;

// Improved heart rate detection variables
long irBuffer[100];  // Buffer to store IR values
int bufferIndex = 0;
bool bufferFilled = false;
long peak = 0;
long valley = 0;
long threshold = 0;
int peakCount = 0;
unsigned long lastPeakTime = 0;
unsigned long firstPeakTime = 0;

// Wi-Fi — fill in your credentials
const char* WIFI_SSID = "YOUR_SSID";
const char* WIFI_PASS = "YOUR_PASSWORD";

// Web Server
ESP8266WebServer server(80);

enum SystemState {
  STATE_NORMAL = 0,
  STATE_WARNING,
  STATE_EMERGENCY
};

// Forward declarations to avoid implicit prototype issues on ESP8266 builds
void readHeartRate();
void readGSR();
void readMotion();
void readSpO2Estimate();
void displayToLCD(SystemState state);
void triggerAlert();
void clearAlertOutputs();
void setLEDCalm();
void setLEDAlert();
void runHardwareSelfTest();
void setLEDWarning();
void processSystemState();
void updateOutputsForState(SystemState state);
// Notification settings (optional)
const char* NOTIFY_HOST = "example.com";     // Placeholder host for HTTP POST
const int NOTIFY_PORT = 80;
const char* NOTIFY_PATH = "/notify";         // Placeholder path

// ============ GLOBALS ============
int heartRateBPM = 0;
int gsrValue = 0;
float accelMagnitude = 0.0;
int spo2Estimate = 0;            // Rough estimate placeholder
int stimmingCounter = 0;
unsigned long lastBeatMillis = 0;
unsigned long lastNotifyMillis = 0;
const unsigned long notifyIntervalMs = 30UL * 1000UL; // Don't spam notifications (30s)
unsigned long lastSensorRead = 0;
const unsigned long sensorReadInterval = 100; // Read sensors every 100ms

SystemState currentState = STATE_NORMAL;
String warningMessage = "";
String emergencyMessage = "";
bool emergencyLatched = false;
bool fallDetected = false;
bool sosTriggerLatched = false;
unsigned long lastSOSPressMillis = 0;
unsigned long lastResetPressMillis = 0;
const unsigned long buttonDebounceMs = 250;
unsigned long lastImpactCandidateMillis = 0;
bool lastSOSLevelLow = false;
bool lastResetLevelLow = false;
bool buzzerActive = false;

// ============ CUSTOM LCD ICONS ============
byte heartIcon[8] = {
  0b00000,
  0b01010,
  0b11111,
  0b11111,
  0b01110,
  0b00100,
  0b00000,
  0b00000
};

byte alertIcon[8] = {
  0b00100,
  0b00100,
  0b01110,
  0b01110,
  0b11111,
  0b11111,
  0b00100,
  0b00100
};

// ============ SETUP ============
void setup() {
  Serial.begin(115200);
  delay(100);
  Serial.println("\n\nHarmony Guardian - Starting...");

  // Initialize I2C explicitly (ESP8266 SDA, SCL)
  Wire.begin(I2C_SDA, I2C_SCL);
  delay(100);

  // LCD init + icons
  lcd.init();
  lcd.backlight();
  lcd.createChar(0, heartIcon);
  lcd.createChar(1, alertIcon);
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Harmony Guardian");
  lcd.setCursor(0, 1);
  lcd.print("Starting...");
  delay(1200);

  // Setup pins
  pinMode(BUZZER, OUTPUT);
  pinMode(VIBRATION, OUTPUT);
  pinMode(LED_R, OUTPUT);
  pinMode(LED_G, OUTPUT);
  pinMode(LED_B, OUTPUT);
  pinMode(SOS_BUTTON, INPUT_PULLUP);
  pinMode(RESET_BUTTON, INPUT_PULLUP);
  digitalWrite(BUZZER, LOW);
  digitalWrite(VIBRATION, LOW);
  setLEDCalm();
  runHardwareSelfTest();

  // Initialize MAX30102
  Serial.print("Initializing MAX30102... ");
  if (!particleSensor.begin(Wire, I2C_SPEED_FAST)) {
    Serial.println("FAILED!");
    lcd.clear();
    lcd.print("MAX30102 ERROR");
    delay(2000);
  } else {
    Serial.println("OK");
    // Setup with better parameters for heart rate detection
    particleSensor.setup(ledBrightness, sampleAverage, ledMode, sampleRate, pulseWidth, adcRange);
    particleSensor.setPulseAmplitudeRed(ledBrightness);
    particleSensor.setPulseAmplitudeGreen(0);
    
    // Clear the sensor buffer
    particleSensor.enableDIETEMPRDY();
    
    Serial.println("MAX30102 initialized. Place finger on sensor...");
    lcd.clear();
    lcd.print("Place finger on");
    lcd.setCursor(0, 1);
    lcd.print("MAX30102 sensor");
    delay(2000);
    lcd.clear();
  }

  // Initialize MPU6050
  Serial.print("Initializing MPU6050... ");
  if (!mpu.begin()) {
    Serial.println("FAILED!");
    lcd.clear();
    lcd.print("MPU6050 ERROR");
    delay(2000);
  } else {
    Serial.println("OK");
    mpu.setAccelerometerRange(MPU6050_RANGE_8_G);
    mpu.setGyroRange(MPU6050_RANGE_500_DEG);
    mpu.setFilterBandwidth(MPU6050_BAND_21_HZ);
    lcd.clear();
    lcd.print("MPU6050 OK");
    delay(500);
  }

  // Wi-Fi connect
  if (strlen(WIFI_SSID) > 1 && strcmp(WIFI_SSID, "YOUR_SSID") != 0) {
    lcd.clear();
    lcd.print("WiFi connecting...");
    Serial.print("Connecting to WiFi: ");
    Serial.println(WIFI_SSID);
    WiFi.mode(WIFI_STA);
    WiFi.begin(WIFI_SSID, WIFI_PASS);
    unsigned long start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < 10000) {
      delay(250);
      Serial.print(".");
    }
    if (WiFi.status() == WL_CONNECTED) {
      Serial.println();
      Serial.print("WiFi Connected! IP: ");
      Serial.println(WiFi.localIP());
      
      // Setup web server routes
      setupWebServer();
      
      lcd.clear();
      lcd.print("WiFi Connected");
      lcd.setCursor(0, 1);
      lcd.print(WiFi.localIP());
      delay(2000);
    } else {
      Serial.println();
      Serial.println("WiFi connection failed");
      lcd.clear();
      lcd.print("WiFi Failed");
      delay(800);
    }
  } else {
    Serial.println("WiFi credentials not configured");
  }

  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("System Ready");
  delay(1000);
  lcd.clear();
  
  Serial.println("Setup complete!");
  Serial.println("\n=== MAX30102 Diagnostic ===");
  Serial.println("Place finger on sensor and watch IR values:");
  Serial.println("IR > 5000: Sensor detecting");
  Serial.println("IR > 10000: Good contact");
  Serial.println("IR > 50000: Excellent contact");
  Serial.println("===========================\n");
}

// ============ MAIN LOOP ============
void loop() {
  unsigned long currentMillis = millis();

  // Read sensors at regular intervals
  if (currentMillis - lastSensorRead >= sensorReadInterval) {
    lastSensorRead = currentMillis;
    
    readHeartRate();     // Updates heartRateBPM
    readGSR();
    readMotion();
    readSpO2Estimate();  // Optional rough estimate
  }

  processSystemState();

  // Handle web server requests
  server.handleClient();

  delay(50); // Small loop delay for stability
}

// ============ SENSOR FUNCTIONS ============

// Forward declaration
void calculateHeartRate();
void runHardwareSelfTest();

// Read heart rate using MAX30102
void readHeartRate() {
  // Check if sensor is available
  if (!particleSensor.check()) {
    particleSensor.check(); // Clear the interrupt flag
  }
  
  // Read IR and Red values
  irValue = particleSensor.getIR();
  redValue = particleSensor.getRed();
  
  // Lower threshold - sensor should detect finger with IR > 5000
  if (irValue > 5000) {
    sensorDetecting = true;
    
    // Store IR value in buffer for analysis
    irBuffer[bufferIndex] = irValue;
    bufferIndex++;
    if (bufferIndex >= 100) {
      bufferIndex = 0;
      bufferFilled = true;
    }
    
    // Calculate heart rate using improved algorithm
    calculateHeartRate();
    
    // Debug output every second
    static unsigned long lastDebug = 0;
    if (millis() - lastDebug > 1000) {
      Serial.print("IR: ");
      Serial.print(irValue);
      Serial.print("  Red: ");
      Serial.print(redValue);
      Serial.print("  HR: ");
      Serial.print(heartRateBPM);
      Serial.print("  PeakCount: ");
      Serial.println(peakCount);
      lastDebug = millis();
    }
    
  } else {
    // Sensor not detecting finger
    sensorDetecting = false;
    heartRateBPM = 0;
    
    // Reset detection
    bufferIndex = 0;
    bufferFilled = false;
    peakCount = 0;
    lastBeat = 0;
    firstPeakTime = 0;
    for (byte x = 0; x < RATE_SIZE; x++) {
      rates[x] = 0;
    }
    rateSpot = 0;
  }
  
  particleSensor.nextSample(); // Prepare for next reading
}

// Improved heart rate calculation using signal analysis
void calculateHeartRate() {
  if (!bufferFilled && bufferIndex < 50) {
    return; // Need more samples
  }
  
  // Find min and max in buffer to determine threshold
  long minVal = 999999;
  long maxVal = 0;
  int samplesToCheck = bufferFilled ? 100 : bufferIndex;
  
  for (int i = 0; i < samplesToCheck; i++) {
    if (irBuffer[i] < minVal) minVal = irBuffer[i];
    if (irBuffer[i] > maxVal) maxVal = irBuffer[i];
  }
  
  // Calculate dynamic threshold (middle of range)
  threshold = (minVal + maxVal) / 2;
  long amplitude = maxVal - minVal;
  
  // Need sufficient signal variation
  if (amplitude < 1000) {
    return; // Signal too weak
  }
  
  // Detect peaks - look for values above threshold
  static int lastState = 0; // 0 = below threshold, 1 = above threshold
  static unsigned long lastPeakDetected = 0;
  
  int currentState = (irValue > threshold) ? 1 : 0;
  
  // Detect rising edge (transition from below to above threshold)
  if (currentState == 1 && lastState == 0) {
    unsigned long currentTime = millis();
    
    // Minimum time between peaks (max 200 BPM = 300ms)
    if (currentTime - lastPeakDetected > 300) {
      peakCount++;
      
      if (firstPeakTime == 0) {
        firstPeakTime = currentTime;
      }
      
      lastPeakDetected = currentTime;
      
      // Calculate BPM from time between peaks
      if (peakCount > 1) {
        unsigned long timeSpan = currentTime - firstPeakTime;
        if (timeSpan > 0) {
          // Calculate BPM: (peakCount - 1) peaks in timeSpan ms
          float bpm = ((peakCount - 1) * 60000.0) / timeSpan;
          
          // Also use recent peak interval for more responsive reading
          if (lastPeakDetected > lastBeat && lastBeat > 0) {
            float intervalBPM = 60000.0 / (lastPeakDetected - lastBeat);
            // Average both methods
            bpm = (bpm * 0.7) + (intervalBPM * 0.3);
          }
          
          // Clamp to reasonable range
          if (bpm >= 40 && bpm <= 200) {
            // Store in rate buffer
            rates[rateSpot++] = (byte)bpm;
            rateSpot %= RATE_SIZE;
            
            // Calculate average
            beatAvg = 0;
            int validRates = 0;
            for (byte x = 0; x < RATE_SIZE; x++) {
              if (rates[x] > 0) {
                beatAvg += rates[x];
                validRates++;
              }
            }
            if (validRates > 0) {
              beatAvg /= validRates;
              heartRateBPM = beatAvg;
            } else {
              heartRateBPM = (int)bpm; // Use direct calculation if no average yet
            }
          }
        }
      }
      
      lastBeat = currentTime;
    }
  }
  
  lastState = currentState;
  
  // Reset peak count if too much time has passed (user removed finger)
  if (millis() - lastPeakDetected > 3000) {
    peakCount = 0;
    firstPeakTime = 0;
  }
}

// Legacy beat detection function (kept for compatibility, but calculateHeartRate is now used)
bool checkForBeat(long irValue) {
  // This function is now replaced by calculateHeartRate()
  // but kept for any code that might call it
  return false;
}

// Read GSR analog value
void readGSR() {
  // Read multiple samples and average for stability
  int samples = 5;
  long sum = 0;
  for (int i = 0; i < samples; i++) {
    sum += analogRead(GSR_PIN);
    delay(2);
  }
  gsrValue = sum / samples;
  
  Serial.print("GSR: ");
  Serial.println(gsrValue);
}

// Read MPU6050 acceleration magnitude and detect stimming
void readMotion() {
  sensors_event_t a, g, temp;
  mpu.getEvent(&a, &g, &temp);

  // Compute magnitude of acceleration vector (m/s^2)
  accelMagnitude = sqrt(a.acceleration.x * a.acceleration.x +
                        a.acceleration.y * a.acceleration.y +
                        a.acceleration.z * a.acceleration.z);

  // Simple stimming detection: count consecutive high-motion samples
  if (accelMagnitude > MOTION_THRESHOLD) {
    stimmingCounter++;
    if (stimmingCounter > STIM_COUNT_WINDOW * 2) {
      stimmingCounter = STIM_COUNT_WINDOW * 2; // Cap at max
    }
  } else {
    if (stimmingCounter > 0) {
      stimmingCounter--;
    }
  }

  // Simple fall detection: look for a sharp spike followed by stillness
  if (accelMagnitude > FALL_IMPACT_THRESHOLD) {
    lastImpactCandidateMillis = millis();
  }

  if (lastImpactCandidateMillis > 0) {
    unsigned long sinceImpact = millis() - lastImpactCandidateMillis;
    if (sinceImpact > FALL_CONFIRM_WINDOW) {
      lastImpactCandidateMillis = 0;
    } else if (accelMagnitude < FALL_STILL_THRESHOLD) {
      fallDetected = true;
      lastImpactCandidateMillis = 0;
      if (emergencyMessage.length() == 0) {
        emergencyMessage = "Fall detected";
      }
    }
  }

  Serial.print("AccelMag: ");
  Serial.print(accelMagnitude);
  Serial.print(" m/s^2  StimCnt: ");
  Serial.println(stimmingCounter);
}

// Very rough SpO2 estimate placeholder
// NOTE: Accurate SpO2 requires proper signal processing of red/IR ratios
void readSpO2Estimate() {
  if (heartRateBPM > 0) {
    // Placeholder: generate stable value based on heart rate
    // Real implementation would use red/IR ratio from MAX30102
    spo2Estimate = 95 + (heartRateBPM % 4); // Naive variability 95-98
  } else {
    spo2Estimate = 0;
  }
}

void processSystemState() {
  unsigned long now = millis();

  bool sosLow = (digitalRead(SOS_BUTTON) == LOW);
  if (sosLow && !lastSOSLevelLow && (now - lastSOSPressMillis > buttonDebounceMs)) {
    lastSOSPressMillis = now;
    sosTriggerLatched = true;
    emergencyLatched = true;
    emergencyMessage = "SOS pressed";
  }
  lastSOSLevelLow = sosLow;

  bool resetLow = (digitalRead(RESET_BUTTON) == LOW);
  bool resetRequested = false;
  if (resetLow && !lastResetLevelLow && (now - lastResetPressMillis > buttonDebounceMs)) {
    lastResetPressMillis = now;
    resetRequested = true;
  }
  lastResetLevelLow = resetLow;

  bool hrEmergency = (heartRateBPM >= HR_EMERGENCY_THRESHOLD);
  bool hrWarning = (heartRateBPM >= HR_WARNING_THRESHOLD && heartRateBPM < HR_EMERGENCY_THRESHOLD);
  bool spoValid = spo2Estimate > 0;
  bool spoEmergency = spoValid && (spo2Estimate <= SPO2_EMERGENCY_THRESHOLD);
  bool spoWarning = spoValid && (spo2Estimate <= SPO2_WARNING_THRESHOLD) && !spoEmergency;
  bool motionWarning = (stimmingCounter >= STIM_COUNT_WINDOW);

  if (fallDetected && emergencyMessage.length() == 0) {
    emergencyMessage = "Fall detected";
  }

  if (!emergencyLatched) {
    if (fallDetected) {
      emergencyLatched = true;
      emergencyMessage = "Fall detected";
    } else if (hrEmergency) {
      emergencyLatched = true;
      emergencyMessage = "HR TOO HIGH";
    } else if (spoEmergency) {
      emergencyLatched = true;
      emergencyMessage = "SpO2 TOO LOW";
    } else if (sosTriggerLatched) {
      emergencyLatched = true;
      if (emergencyMessage.length() == 0) {
      emergencyMessage = "SOS PRESSED";
      }
    }
  }

  if (resetRequested && emergencyLatched) {
    emergencyLatched = false;
    fallDetected = false;
    sosTriggerLatched = false;
    emergencyMessage = "";
  }

  warningMessage = "";
  if (!emergencyLatched) {
    if (hrWarning) {
      warningMessage = "HR high";
    } else if (spoWarning) {
      warningMessage = "SpO2 low";
    } else if (motionWarning) {
      warningMessage = "Motion high";
    }
  }

  bool warningActive = warningMessage.length() > 0;
  SystemState desiredState = STATE_NORMAL;
  if (emergencyLatched) {
    desiredState = STATE_EMERGENCY;
  } else if (warningActive) {
    desiredState = STATE_WARNING;
  }

  currentState = desiredState;

  displayToLCD(currentState);
  updateOutputsForState(currentState);

  if (currentState == STATE_EMERGENCY) {
    bool stressDetected = hrEmergency || spoEmergency || hrWarning || spoWarning;
    bool stimmingDetected = motionWarning || fallDetected || sosTriggerLatched;
    if (now - lastNotifyMillis > notifyIntervalMs) {
      sendNotification(stressDetected, stimmingDetected);
      lastNotifyMillis = now;
    }
  }
}

// ============ DISPLAY & UI ============

void displayToLCD(SystemState state) {
  static unsigned long lastDisplayUpdate = 0;
  const unsigned long displayUpdateInterval = 500; // Update display every 500ms
  
  if (millis() - lastDisplayUpdate < displayUpdateInterval) {
    return; // Don't update too frequently to avoid flickering
  }
  lastDisplayUpdate = millis();
  
  lcd.clear();
  
  if (state == STATE_EMERGENCY) {
    lcd.setCursor(0, 0);
    lcd.write(byte(1));
    lcd.print(" EMERGENCY!");
    lcd.setCursor(0, 1);
    if (emergencyMessage.length() > 0) {
      lcd.print(emergencyMessage.substring(0, 16));
    } else if (heartRateBPM >= HR_EMERGENCY_THRESHOLD) {
      lcd.print("HR HIGH ");
      lcd.print(heartRateBPM);
    } else if (spo2Estimate > 0 && spo2Estimate <= SPO2_EMERGENCY_THRESHOLD) {
      lcd.print("SpO2 LOW ");
      lcd.print(spo2Estimate);
    } else if (fallDetected) {
      lcd.print("Fall detected");
    } else if (sosTriggerLatched) {
      lcd.print("SOS pressed");
    } else {
      lcd.print("Check wearer");
    }
    return;
  }

  if (state == STATE_WARNING) {
    lcd.setCursor(0, 0);
    lcd.print("Warning:");
    if (warningMessage.length() > 0) {
      lcd.print(" ");
      lcd.print(warningMessage);
    }
    lcd.setCursor(0, 1);
    lcd.print("HR:");
    lcd.print(heartRateBPM > 0 ? heartRateBPM : 0);
    lcd.print(" SpO2:");
    if (spo2Estimate > 0) {
      lcd.print(spo2Estimate);
      lcd.print("%");
    } else {
      lcd.print("--");
    }
    return;
  }

  // Normal screen: Focus on MAX30102 heart rate readings
  lcd.setCursor(0, 0);
  lcd.write(byte(0)); // Heart icon
  lcd.print(" Heart Rate:");
  
  if (heartRateBPM > 0) {
    // Show actual heart rate - larger display
    lcd.setCursor(0, 1);
    lcd.print("   ");
    lcd.print(heartRateBPM);
    lcd.print(" BPM");
    
    // Show SpO2 on first line if available
    if (spo2Estimate > 0) {
      lcd.setCursor(12, 0);
      lcd.print("SpO2:");
      lcd.print(spo2Estimate);
      lcd.print("%");
    } else {
      // Show signal strength on first line
      if (irValue > 0) {
        lcd.setCursor(12, 0);
        lcd.print("Sig:");
        int signalPercent = map(constrain(irValue, 5000, 50000), 5000, 50000, 0, 100);
        lcd.print(signalPercent);
        lcd.print("%");
      }
    }
    
    // Show motion on second line (right side)
    lcd.setCursor(11, 1);
    lcd.print("M:");
    lcd.print(accelMagnitude, 1);
    
  } else if (sensorDetecting) {
    // Sensor is detecting - show progress and info
    static int dotCount = 0;
    static unsigned long lastDotUpdate = 0;
    
    if (millis() - lastDotUpdate > 500) {
      dotCount = (dotCount + 1) % 4;
      lastDotUpdate = millis();
    }
    
    lcd.setCursor(0, 1);
    lcd.print("Detecting");
    for (int i = 0; i < dotCount; i++) {
      lcd.print(".");
    }
    // Clear remaining dots
    for (int i = dotCount; i < 3; i++) {
      lcd.print(" ");
    }
    
    // Show peak count and signal strength
    lcd.setCursor(12, 1);
    lcd.print("P:");
    lcd.print(peakCount);
    
    // Show signal strength on first line
    if (irValue > 0) {
      lcd.setCursor(12, 0);
      lcd.print("IR:");
      // Show IR in thousands for readability
      lcd.print(irValue / 1000);
      lcd.print("k");
    }
    
  } else {
    // No sensor detection
    lcd.setCursor(0, 1);
    lcd.print("Place finger on");
    lcd.setCursor(0, 0);
    lcd.print("MAX30102 sensor");
  }
}

// ============ ALERT BEHAVIORS ============

void triggerAlert() {
  setLEDAlert();
  if (!buzzerActive) {
    tone(BUZZER, 1600);
    buzzerActive = true;
  }
  digitalWrite(VIBRATION, HIGH);
}

// Calm LED (green/blue)
void setLEDCalm() {
  digitalWrite(LED_R, LOW);
  digitalWrite(LED_G, HIGH);
  digitalWrite(LED_B, LOW);
}

// Alert LED (red)
void setLEDAlert() {
  digitalWrite(LED_R, HIGH);
  digitalWrite(LED_G, LOW);
  digitalWrite(LED_B, LOW);
}

void setLEDWarning() {
  digitalWrite(LED_R, HIGH);
  digitalWrite(LED_G, HIGH);
  digitalWrite(LED_B, LOW);
}

void clearAlertOutputs() {
  // Reset outputs to calm state
  digitalWrite(VIBRATION, LOW);
  noTone(BUZZER);
  buzzerActive = false;
  setLEDCalm();
}

void updateOutputsForState(SystemState state) {
  switch (state) {
    case STATE_NORMAL:
      clearAlertOutputs();
      break;
    case STATE_WARNING:
      setLEDWarning();
      if (buzzerActive) {
        noTone(BUZZER);
        buzzerActive = false;
      }
      digitalWrite(VIBRATION, LOW);
      break;
    case STATE_EMERGENCY:
      triggerAlert();
      break;
  }
}

// Quick hardware verification so LEDs / buzzer / vibration are known-good
void runHardwareSelfTest() {
  Serial.println("Running output self-test...");
  // Blink LEDs sequentially
  digitalWrite(LED_R, HIGH);
  delay(200);
  digitalWrite(LED_R, LOW);
  digitalWrite(LED_G, HIGH);
  delay(200);
  digitalWrite(LED_G, LOW);
  digitalWrite(LED_B, HIGH);
  delay(200);
  digitalWrite(LED_B, LOW);

  // Test buzzer
  tone(BUZZER, 1200, 150);
  delay(200);
  noTone(BUZZER);

  // Test vibration motor briefly
  digitalWrite(VIBRATION, HIGH);
  delay(250);
  digitalWrite(VIBRATION, LOW);
  Serial.println("Output self-test complete.");
}

// ============ WEB SERVER SETUP ============

void setupWebServer() {
  // API endpoint: Get current sensor data (JSON)
  server.on("/api/data", HTTP_GET, []() {
    String response = "{";
    response += "\"heartRate\":" + String(heartRateBPM) + ",";
    response += "\"spo2\":" + String(spo2Estimate) + ",";
    response += "\"gsr\":" + String(gsrValue) + ",";
    response += "\"motion\":" + String(accelMagnitude, 2) + ",";
    response += "\"irValue\":" + String(irValue) + ",";
    response += "\"redValue\":" + String(redValue) + ",";
    response += "\"sensorDetecting\":";
    response += (sensorDetecting ? "true" : "false");
    response += ",";
    response += "\"peakCount\":" + String(peakCount) + ",";
    response += "\"stimmingDetected\":";
    response += ((stimmingCounter >= STIM_COUNT_WINDOW) ? "true" : "false");
    response += ",";
    String stateLabel = (currentState == STATE_NORMAL) ? "normal" :
                        (currentState == STATE_WARNING) ? "warning" : "emergency";
    response += "\"state\":\"" + stateLabel + "\",";
    response += "\"stressDetected\":";
    response += ((currentState != STATE_NORMAL) ? "true" : "false");
    response += ",";
    response += "\"alertActive\":";
    response += ((currentState == STATE_EMERGENCY) ? "true" : "false");
    response += ",";
    response += "\"timestamp\":" + String(millis());
    response += "}";
    
    server.send(200, "application/json", response);
  });
  
  // API endpoint: Get device status
  server.on("/api/status", HTTP_GET, []() {
    String response = "{";
    response += "\"wifiConnected\":";
    response += ((WiFi.status() == WL_CONNECTED) ? "true" : "false");
    response += ",";
    response += "\"ipAddress\":\"" + WiFi.localIP().toString() + "\",";
    response += "\"rssi\":" + String(WiFi.RSSI()) + ",";
    response += "\"uptime\":" + String(millis() / 1000) + ",";
    response += "\"hrThreshold\":" + String(HR_THRESHOLD) + ",";
    response += "\"gsrThreshold\":" + String(GSR_THRESHOLD) + ",";
    response += "\"motionThreshold\":" + String(MOTION_THRESHOLD, 1);
    response += "}";
    
    server.send(200, "application/json", response);
  });
  
  // API endpoint: Update thresholds (POST)
  server.on("/api/thresholds", HTTP_POST, []() {
    if (server.hasArg("plain")) {
      String body = server.arg("plain");
      
      // Simple JSON parsing (manual)
      int hrIndex = body.indexOf("\"hrThreshold\":");
      int gsrIndex = body.indexOf("\"gsrThreshold\":");
      int motionIndex = body.indexOf("\"motionThreshold\":");
      
      if (hrIndex >= 0) {
        int start = hrIndex + 15;
        int end = body.indexOf(",", start);
        if (end < 0) end = body.indexOf("}", start);
        if (end > start) {
          HR_THRESHOLD = body.substring(start, end).toInt();
        }
      }
      
      if (gsrIndex >= 0) {
        int start = gsrIndex + 16;
        int end = body.indexOf(",", start);
        if (end < 0) end = body.indexOf("}", start);
        if (end > start) {
          GSR_THRESHOLD = body.substring(start, end).toInt();
        }
      }
      
      if (motionIndex >= 0) {
        int start = motionIndex + 19;
        int end = body.indexOf(",", start);
        if (end < 0) end = body.indexOf("}", start);
        if (end > start) {
          MOTION_THRESHOLD = body.substring(start, end).toFloat();
        }
      }
      
      server.send(200, "application/json", "{\"status\":\"ok\"}");
    } else {
      server.send(400, "application/json", "{\"error\":\"Invalid request\"}");
    }
  });
  
  // Serve dashboard HTML
  server.on("/", HTTP_GET, []() {
    server.send(200, "text/html", getDashboardHTML());
  });
  
  // Start server
  server.begin();
  Serial.println("Web server started!");
  Serial.print("Open browser to: http://");
  Serial.println(WiFi.localIP());
}

// ============ NETWORK NOTIFICATION (HTTP placeholder) ============

void sendNotification(bool stress, bool stimming) {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi not connected — skipping notification");
    return;
  }

  Serial.println("Sending notification...");
  
  WiFiClient client;
  if (!client.connect(NOTIFY_HOST, NOTIFY_PORT)) {
    Serial.println("Notification connection failed");
    return;
  }

  // Construct HTTP GET request with query parameters
  String url = String(NOTIFY_PATH) + "?hr=" + String(heartRateBPM) +
               "&gsr=" + String(gsrValue) +
               "&accel=" + String(accelMagnitude, 2) +
               "&stimming=" + String(stimming ? 1 : 0) +
               "&stress=" + String(stress ? 1 : 0) +
               "&spo2=" + String(spo2Estimate);

  client.print(String("GET ") + url + " HTTP/1.1\r\n" +
               "Host: " + NOTIFY_HOST + "\r\n" +
               "Connection: close\r\n\r\n");

  // Read response (with timeout)
  unsigned long start = millis();
  while (client.connected() && millis() - start < 2000) {
    if (client.available()) {
      String line = client.readStringUntil('\n');
      Serial.println(line);
    }
  }
  client.stop();
  Serial.println("Notification sent.");
}

// ============ DASHBOARD HTML ============

String getDashboardHTML() {
  // Return the full dashboard HTML
  // Note: This is a large string, so we build it in parts
  String html = "<!DOCTYPE html><html lang='en'><head>";
  html += "<meta charset='UTF-8'><meta name='viewport' content='width=device-width, initial-scale=1.0'>";
  html += "<title>Harmony Guardian - Dashboard</title>";
  html += "<script src='https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js'></script>";
  html += "<style>*{margin:0;padding:0;box-sizing:border-box}";
  html += "body{font-family:'Segoe UI',Tahoma,Geneva,Verdana,sans-serif;background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);color:#333;min-height:100vh;padding:20px}";
  html += ".container{max-width:1400px;margin:0 auto}";
  html += ".header{background:rgba(255,255,255,0.95);padding:20px 30px;border-radius:15px;margin-bottom:20px;box-shadow:0 8px 32px rgba(0,0,0,0.1);display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap}";
  html += ".header h1{color:#667eea;font-size:2em;display:flex;align-items:center;gap:10px}";
  html += ".status-indicator{display:flex;align-items:center;gap:10px;padding:10px 20px;background:#f0f0f0;border-radius:25px}";
  html += ".status-dot{width:12px;height:12px;border-radius:50%;background:#4caf50;animation:pulse 2s infinite}";
  html += ".status-dot.disconnected{background:#f44336}";
  html += "@keyframes pulse{0%,100%{opacity:1}50%{opacity:0.5}}";
  html += ".grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:20px;margin-bottom:20px}";
  html += ".card{background:rgba(255,255,255,0.95);border-radius:15px;padding:25px;box-shadow:0 8px 32px rgba(0,0,0,0.1);transition:transform 0.3s ease}";
  html += ".card:hover{transform:translateY(-5px)}";
  html += ".card-header{display:flex;justify-content:space-between;align-items:center;margin-bottom:15px;padding-bottom:15px;border-bottom:2px solid #f0f0f0}";
  html += ".card-title{font-size:1.2em;font-weight:600;color:#667eea}";
  html += ".card-value{font-size:2.5em;font-weight:bold;color:#333;margin:15px 0}";
  html += ".card-unit{font-size:0.5em;color:#666;font-weight:normal}";
  html += ".alert-badge{display:inline-block;padding:5px 15px;border-radius:20px;font-size:0.85em;font-weight:600;background:#ffebee;color:#c62828}";
  html += ".alert-badge.active{background:#c62828;color:white;animation:blink 1s infinite}";
  html += "@keyframes blink{0%,100%{opacity:1}50%{opacity:0.7}}";
  html += ".chart-container{background:rgba(255,255,255,0.95);border-radius:15px;padding:25px;box-shadow:0 8px 32px rgba(0,0,0,0.1);margin-bottom:20px}";
  html += ".chart-title{font-size:1.3em;font-weight:600;color:#667eea;margin-bottom:20px}";
  html += ".controls{background:rgba(255,255,255,0.95);border-radius:15px;padding:25px;box-shadow:0 8px 32px rgba(0,0,0,0.1)}";
  html += ".control-group{margin-bottom:20px}";
  html += ".control-group label{display:block;margin-bottom:8px;font-weight:600;color:#667eea}";
  html += ".control-group input{width:100%;padding:10px;border:2px solid #e0e0e0;border-radius:8px;font-size:1em}";
  html += ".btn{background:#667eea;color:white;border:none;padding:12px 30px;border-radius:8px;font-size:1em;font-weight:600;cursor:pointer}";
  html += ".btn:hover{background:#5568d3}";
  html += "</style></head><body>";
  html += "<div class='container'><div class='header'><h1>❤️ Harmony Guardian Dashboard</h1>";
  html += "<div class='status-indicator'><div class='status-dot' id='statusDot'></div><span id='statusText'>Connecting...</span><span id='ipAddress' style='margin-left:15px;color:#666;'></span></div></div>";
  html += "<div class='grid'><div class='card' style='background:linear-gradient(135deg,#ff6b6b 0%,#ee5a6f 100%);color:white;'>";
  html += "<div class='card-header'><div class='card-title' style='color:white;'>❤️ Heart Rate</div><div id='hrAlert' class='alert-badge' style='display:none;'>ALERT</div></div>";
  html += "<div class='card-value' style='color:white;'><span id='heartRate'>--</span><span class='card-unit'>BPM</span></div>";
  html += "<div style='margin-top:15px;color:white;'><div>IR Signal: <span id='irValue'>--</span></div><div>Peak Count: <span id='peakCount'>0</span></div></div></div>";
  html += "<div class='card' style='background:linear-gradient(135deg,#4ecdc4 0%,#44a08d 100%);color:white;'>";
  html += "<div class='card-header'><div class='card-title' style='color:white;'>🩺 SpO2</div></div>";
  html += "<div class='card-value' style='color:white;'><span id='spo2'>--</span><span class='card-unit'>%</span></div></div>";
  html += "<div class='card'><div class='card-header'><div class='card-title'>📊 Motion</div><div id='motionAlert' class='alert-badge' style='display:none;'>STIMMING</div></div>";
  html += "<div class='card-value'><span id='motion'>--</span><span class='card-unit'>m/s²</span></div></div></div>";
  html += "<div class='chart-container'><div class='chart-title'>📈 Real-Time Heart Rate Monitor</div><canvas id='heartRateChart'></canvas></div>";
  html += "<div class='chart-container'><div class='chart-title'>📊 Motion Activity</div><canvas id='motionChart'></canvas></div>";
  html += "<div class='controls'><h2 style='color:#667eea;margin-bottom:20px;'>⚙️ Settings</h2>";
  html += "<div class='control-group'><label for='hrThreshold'>Heart Rate Threshold (BPM)</label><input type='number' id='hrThreshold' value='110' min='60' max='200'></div>";
  html += "<div class='control-group'><label for='motionThreshold'>Motion Threshold (m/s²)</label><input type='number' id='motionThreshold' value='15.0' min='5' max='50' step='0.1'></div>";
  html += "<button class='btn' onclick='updateThresholds()'>💾 Save Thresholds</button></div></div>";
  html += "<script>const ESP_IP=window.location.hostname||'192.168.1.100';const API_URL=`http://${ESP_IP}/api/data`;const STATUS_URL=`http://${ESP_IP}/api/status`;";
  html += "const hrCtx=document.getElementById('heartRateChart').getContext('2d');const motionCtx=document.getElementById('motionChart').getContext('2d');";
  html += "const heartRateChart=new Chart(hrCtx,{type:'line',data:{labels:[],datasets:[{label:'Heart Rate (BPM)',data:[],borderColor:'rgb(255,99,132)',backgroundColor:'rgba(255,99,132,0.1)',tension:0.4,fill:true}]},options:{responsive:true,scales:{y:{beginAtZero:false,min:40,max:200}},animation:{duration:0}}});";
  html += "const motionChart=new Chart(motionCtx,{type:'line',data:{labels:[],datasets:[{label:'Motion (m/s²)',data:[],borderColor:'rgb(54,162,235)',backgroundColor:'rgba(54,162,235,0.1)',tension:0.4,fill:true}]},options:{responsive:true,scales:{y:{beginAtZero:true}},animation:{duration:0}}});";
  html += "let maxDataPoints=50;async function fetchSensorData(){try{const response=await fetch(API_URL);if(!response.ok)throw new Error('Network error');const data=await response.json();updateDashboard(data);updateCharts(data);document.getElementById('statusDot').classList.remove('disconnected');document.getElementById('statusText').textContent='Connected';}catch(error){console.error('Error:',error);document.getElementById('statusDot').classList.add('disconnected');document.getElementById('statusText').textContent='Disconnected';}}";
  html += "function updateDashboard(data){document.getElementById('heartRate').textContent=data.heartRate||'--';document.getElementById('irValue').textContent=data.irValue?(data.irValue/1000).toFixed(1)+'k':'--';document.getElementById('peakCount').textContent=data.peakCount||0;document.getElementById('spo2').textContent=data.spo2||'--';document.getElementById('motion').textContent=data.motion?data.motion.toFixed(1):'--';";
  html += "const hrAlert=document.getElementById('hrAlert');const motionAlert=document.getElementById('motionAlert');if(data.stressDetected||data.heartRate>110){hrAlert.style.display='inline-block';hrAlert.classList.add('active');}else{hrAlert.style.display='none';hrAlert.classList.remove('active');}";
  html += "if(data.stimmingDetected){motionAlert.style.display='inline-block';motionAlert.classList.add('active');}else{motionAlert.style.display='none';motionAlert.classList.remove('active');}}";
  html += "function updateCharts(data){const now=new Date().toLocaleTimeString();if(data.heartRate&&data.heartRate>0){heartRateChart.data.labels.push(now);heartRateChart.data.datasets[0].data.push(data.heartRate);if(heartRateChart.data.labels.length>maxDataPoints){heartRateChart.data.labels.shift();heartRateChart.data.datasets[0].data.shift();}heartRateChart.update('none');}";
  html += "if(data.motion!==undefined){motionChart.data.labels.push(now);motionChart.data.datasets[0].data.push(data.motion);if(motionChart.data.labels.length>maxDataPoints){motionChart.data.labels.shift();motionChart.data.datasets[0].data.shift();}motionChart.update('none');}}";
  html += "async function updateThresholds(){const hrThreshold=document.getElementById('hrThreshold').value;const motionThreshold=document.getElementById('motionThreshold').value;try{const response=await fetch(`http://${ESP_IP}/api/thresholds`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({hrThreshold:parseInt(hrThreshold),motionThreshold:parseFloat(motionThreshold)})});if(response.ok)alert('Thresholds updated!');else alert('Error updating thresholds');}catch(error){console.error('Error:',error);alert('Error updating thresholds');}}";
  html += "async function fetchStatus(){try{const response=await fetch(STATUS_URL);const data=await response.json();document.getElementById('ipAddress').textContent=`IP: ${data.ipAddress}`;document.getElementById('hrThreshold').value=data.hrThreshold;document.getElementById('motionThreshold').value=data.motionThreshold;}catch(error){console.error('Error:',error);}}";
  html += "fetchStatus();setInterval(fetchSensorData,1000);fetchSensorData();</script></body></html>";
  return html;
}

