
/*
 * PROJECT:
 * IoT-Based Environmental Monitoring and
 * Short-Term Weather Prediction System
 *
 * MICROCONTROLLER:
 * STM32 Blue Pill (STM32F103C8T6)
 *
 * SENSORS:
 * BMP280, DHT11, Rain Sensor, MQ-135
 *
 * OUTPUTS:
 * SSD1306 OLED, Active Buzzer
 *
 * COMMUNICATION:
 * UART to ESP8266 NodeMCU
 *
 * AUTHOR:
 * Project Team
 */

#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <Adafruit_BMP280.h>
#include <DHT.h>

// =====================================================
// OLED CONFIGURATION
// =====================================================

#define SCREEN_WIDTH 128
#define SCREEN_HEIGHT 64
#define OLED_ADDR 0x3C

Adafruit_SSD1306 display(
  SCREEN_WIDTH,
  SCREEN_HEIGHT,
  &Wire,
  -1
);

// =====================================================
// BMP280 CONFIGURATION
// =====================================================

Adafruit_BMP280 bmp;
bool bmpOK = false;

// =====================================================
// DHT11 CONFIGURATION
// =====================================================

#define DHTPIN PA1
#define DHTTYPE DHT11

DHT dht(DHTPIN, DHTTYPE);

// =====================================================
// RAIN SENSOR CONFIGURATION
// =====================================================

#define RAIN_AO PB0
#define RAIN_DO PB1

// =====================================================
// MQ-135 CONFIGURATION
// =====================================================

#define MQ135_AO PA0

// =====================================================
// BUZZER CONFIGURATION
// =====================================================

#define BUZZER_PIN PB10

// Project-level air-quality thresholds.
// These are not calibrated pollution limits.

const int AIR_DANGER_ON = 25;
const int AIR_DANGER_OFF = 30;

bool airDanger = false;

// Rain alarm state variables

bool previousRainDetected = false;

int rainBeepStage = 0;

unsigned long rainBeepTimer = 0;

// =====================================================
// BUZZER CONTROL FUNCTION
// =====================================================

void updateBuzzer(bool raining, bool dangerousAir) {

  unsigned long now = millis();

  // Detect the beginning of a new rain event.

  bool newRainEvent =
    raining && !previousRainDetected;

  previousRainDetected = raining;

  // Air-quality alarm has priority.

  if (dangerousAir) {

    rainBeepStage = 0;

    digitalWrite(BUZZER_PIN, HIGH);

    return;
  }

  // Start two short beeps when rain begins.

  if (newRainEvent) {

    rainBeepStage = 1;

    rainBeepTimer = now;

    digitalWrite(BUZZER_PIN, HIGH);

    return;
  }

  // Non-blocking rain alarm sequence.

  switch (rainBeepStage) {

    case 0:

      digitalWrite(BUZZER_PIN, LOW);

      break;

    case 1:

      // First beep: 200 ms

      if (now - rainBeepTimer >= 200) {

        digitalWrite(BUZZER_PIN, LOW);

        rainBeepStage = 2;

        rainBeepTimer = now;
      }

      break;

    case 2:

      // Silent gap: 250 ms

      if (now - rainBeepTimer >= 250) {

        digitalWrite(BUZZER_PIN, HIGH);

        rainBeepStage = 3;

        rainBeepTimer = now;
      }

      break;

    case 3:

      // Second beep: 200 ms

      if (now - rainBeepTimer >= 200) {

        digitalWrite(BUZZER_PIN, LOW);

        rainBeepStage = 0;
      }

      break;
  }
}

// =====================================================
// AIR-QUALITY ALARM WITH HYSTERESIS
// =====================================================

bool updateAirDanger(int airQuality) {

  // Activate alarm below 25.

  if (!airDanger &&
      airQuality < AIR_DANGER_ON) {

    airDanger = true;
  }

  // Deactivate alarm at 30 or higher.

  else if (airDanger &&
           airQuality >= AIR_DANGER_OFF) {

    airDanger = false;
  }

  return airDanger;
}

// =====================================================
// NON-BLOCKING BUZZER SERVICE DURING OLED WAIT
// =====================================================

void waitWithBuzzer(
  unsigned long duration,
  bool raining,
  bool dangerousAir
) {

  unsigned long startTime = millis();

  while (millis() - startTime < duration) {

    updateBuzzer(raining, dangerousAir);

    delay(5);
  }
}

// =====================================================
// SETUP
// =====================================================

void setup() {

  // I2C CONFIGURATION

  Wire.setSDA(PB7);
  Wire.setSCL(PB6);

  Wire.begin();

  // BUZZER

  pinMode(BUZZER_PIN, OUTPUT);

  digitalWrite(BUZZER_PIN, LOW);

  // OLED INITIALIZATION

  if (!display.begin(
        SSD1306_SWITCHCAPVCC,
        OLED_ADDR
      )) {

    while (1);
  }

  display.clearDisplay();

  display.setTextColor(SSD1306_WHITE);

  display.setTextSize(1);

  display.setCursor(20, 20);

  display.println("ENVIRONMENT");

  display.setCursor(25, 35);

  display.println("MONITORING");

  display.display();

  delay(2000);

  // BMP280 INITIALIZATION

  if (bmp.begin(0x76)) {

    bmpOK = true;
  }

  else if (bmp.begin(0x77)) {

    bmpOK = true;
  }

  // DHT11 INITIALIZATION

  dht.begin();

  // RAIN SENSOR

  pinMode(RAIN_DO, INPUT);

  // Record initial rain state.

  previousRainDetected =
    (digitalRead(RAIN_DO) == LOW);

  // ESP8266 UART INITIALIZATION
  // PA9  = USART1 TX
  // PA10 = USART1 RX

  Serial1.begin(115200);

  delay(2000);
}

// =====================================================
// MAIN LOOP
// =====================================================

void loop() {

  // ===================================================
  // SENSOR VARIABLES
  // ===================================================

  float temperature = 0;

  float pressure = 0;

  float altitude = 0;

  float humidity = 0;

  // ===================================================
  // READ BMP280
  // ===================================================

  if (bmpOK) {

    temperature = bmp.readTemperature();

    pressure =
      bmp.readPressure() / 100.0;

    altitude =
      bmp.readAltitude(1013.25);
  }

  // ===================================================
  // READ DHT11
  // ===================================================

  humidity = dht.readHumidity();

  if (isnan(humidity)) {

    humidity = 0;
  }

  // ===================================================
  // READ RAIN SENSOR
  // ===================================================

  int rainAnalog = analogRead(RAIN_AO);

  int rainDigital = digitalRead(RAIN_DO);

  // Assumes LOW means rain detected.
  // Verify the polarity of your actual module.

  bool raining = (rainDigital == LOW);

  // Convert analog reading to project-level percentage.

  int rainPercent =
    map(rainAnalog, 4095, 0, 0, 100);

  rainPercent =
    constrain(rainPercent, 0, 100);

  // ===================================================
  // READ MQ-135
  // ===================================================

  int mqRaw = analogRead(MQ135_AO);

  // Project-level normalized indicator.
  // Higher raw ADC reading produces lower indicator.

  int airQuality =
    map(mqRaw, 0, 4095, 100, 0);

  airQuality =
    constrain(airQuality, 0, 100);

  // AIR-QUALITY STATUS

  String airStatus;

  if (airQuality >= 75) {

    airStatus = "GOOD";
  }

  else if (airQuality >= 50) {

    airStatus = "MODERATE";
  }

  else if (airQuality >= 25) {

    airStatus = "POOR";
  }

  else {

    airStatus = "DANGER";
  }

  // ===================================================
  // UPDATE AIR-QUALITY ALARM
  // ===================================================

  bool dangerousAir =
    updateAirDanger(airQuality);

  // UPDATE BUZZER

  updateBuzzer(raining, dangerousAir);

  // ===================================================
  // DETERMINE CURRENT WEATHER
  // ===================================================

  String currentWeather;

  if (raining) {

    currentWeather = "RAIN DETECTED";
  }

  else if (humidity >= 65) {

    currentWeather = "CLOUDY";
  }

  else {

    currentWeather = "STABLE";
  }

  // ===================================================
  // CURRENT WEATHER NUMERIC CODE
  // ===================================================

  int weatherCode = 0;

  if (currentWeather == "CLOUDY") {

    weatherCode = 1;
  }

  else if (currentWeather == "RAIN DETECTED") {

    weatherCode = 3;
  }

  // ===================================================
  // OLED PAGE 1
  // TEMPERATURE / HUMIDITY / PRESSURE / ALTITUDE
  // ===================================================

  display.clearDisplay();

  display.setTextSize(1);

  display.setCursor(0, 0);

  display.println("ENVIRONMENT MONITOR");

  display.setCursor(0, 14);

  display.print("Temp: ");

  display.print(temperature, 1);

  display.println(" C");

  display.setCursor(0, 26);

  display.print("Hum : ");

  display.print(humidity, 1);

  display.println(" %");

  display.setCursor(0, 38);

  display.print("Press: ");

  display.print(pressure, 0);

  display.println(" hPa");

  display.setCursor(0, 50);

  display.print("Alt: ");

  display.print(altitude, 0);

  display.println(" m");

  display.display();

  waitWithBuzzer(
    3000,
    raining,
    dangerousAir
  );

  // ===================================================
  // OLED PAGE 2
  // RAIN / AIR QUALITY
  // ===================================================

  display.clearDisplay();

  display.setCursor(0, 0);

  display.println("ENVIRONMENT STATUS");

  display.setCursor(0, 14);

  display.print("Rain: ");

  if (raining) {

    display.println("YES");
  }

  else {

    display.println("NO");
  }

  display.setCursor(0, 26);

  display.print("Rain Level: ");

  display.print(rainPercent);

  display.println("%");

  display.setCursor(0, 38);

  display.print("Air: ");

  display.println(airStatus);

  display.setCursor(0, 50);

  display.print("Current: ");

  display.println(currentWeather);

  display.display();

  waitWithBuzzer(
    3000,
    raining,
    dangerousAir
  );

  // ===================================================
  // OLED PAGE 3
  // CURRENT CONDITION
  // ===================================================

  display.clearDisplay();

  display.setCursor(0, 0);

  display.println("CURRENT CONDITION");

  display.setCursor(0, 18);

  display.println(currentWeather);

  display.setCursor(0, 36);

  display.print("Pressure: ");

  display.print(pressure, 0);

  display.println(" hPa");

  display.setCursor(0, 50);

  display.print("Humidity: ");

  display.print(humidity, 0);

  display.println("%");

  display.display();

  waitWithBuzzer(
    3000,
    raining,
    dangerousAir
  );

  // ===================================================
  // SEND SENSOR DATA TO ESP8266
  // KEEP THIS FORMAT UNCHANGED
  // ===================================================

  Serial1.print("TEMP=");

  Serial1.print(temperature, 1);

  Serial1.print(",HUM=");

  Serial1.print(humidity, 1);

  Serial1.print(",PRESS=");

  Serial1.print(pressure, 1);

  Serial1.print(",ALT=");

  Serial1.print(altitude, 1);

  Serial1.print(",RAIN=");

  Serial1.print(rainPercent);

  Serial1.print(",AIR=");

  Serial1.print(airQuality);

  Serial1.print(",WEATHER=");

  Serial1.println(weatherCode);
}
