/************************************************************
  I2C Scanner for ESP8266
  Scans I2C bus to find connected devices and their addresses
  Useful for finding LCD, MAX30102, and MPU6050 addresses
************************************************************/

#include <Wire.h>

// I2C pins for ESP8266
#define I2C_SDA D2
#define I2C_SCL D1

void setup() {
  Serial.begin(115200);
  delay(1000);
  
  Wire.begin(I2C_SDA, I2C_SCL);
  
  Serial.println("\n\nI2C Scanner for ESP8266");
  Serial.println("Scanning I2C bus...\n");
}

void loop() {
  byte error, address;
  int nDevices = 0;

  Serial.println("Scanning...");

  for (address = 1; address < 127; address++) {
    Wire.beginTransmission(address);
    error = Wire.endTransmission();

    if (error == 0) {
      Serial.print("I2C device found at address 0x");
      if (address < 16) {
        Serial.print("0");
      }
      Serial.print(address, HEX);
      Serial.print(" (");
      Serial.print(address);
      Serial.println(")");
      
      // Identify common devices
      if (address == 0x27 || address == 0x3F) {
        Serial.println("  -> Likely LCD (16x2 I2C)");
      } else if (address == 0x57) {
        Serial.println("  -> Likely MAX30102");
      } else if (address == 0x68) {
        Serial.println("  -> Likely MPU6050");
      }
      
      nDevices++;
    } else if (error == 4) {
      Serial.print("Unknown error at address 0x");
      if (address < 16) {
        Serial.print("0");
      }
      Serial.println(address, HEX);
    }
  }

  if (nDevices == 0) {
    Serial.println("No I2C devices found\n");
  } else {
    Serial.print("\nFound ");
    Serial.print(nDevices);
    Serial.println(" device(s)\n");
  }

  delay(5000); // Wait 5 seconds before next scan
}

