
# Working Principle

## 1. Environmental Data Collection

The system collects environmental measurements using multiple sensors.

- BMP280: Temperature and atmospheric pressure.
- DHT11: Relative humidity.
- Rain Sensor: Water detection and analog sensor response.
- MQ-135: Gas-sensitive analog response.

## 2. Data Processing Using STM32

The STM32 Blue Pill reads the sensor values and performs the required processing.

It calculates project-level indicators, determines the current environmental condition, and updates the OLED display.

## 3. Local Monitoring and Alerts

The SSD1306 OLED displays environmental readings across three pages.

The buzzer provides two alert mechanisms:

- Rain detected: Two short beeps when a new rain event begins.
- Air-quality warning: Continuous sound while the configured danger condition persists.

## 4. IoT Communication

The STM32 sends formatted sensor data to the ESP8266 through UART communication.

The ESP8266 connects to Wi-Fi and uploads the sensor readings to ThingSpeak using HTTP requests.

## 5. Cloud Data Storage

ThingSpeak stores the environmental readings in eight channel fields.

1. Temperature
2. Humidity
3. Atmospheric Pressure
4. Altitude
5. Rain Level
6. Air-Quality Indicator
7. Current Weather
8. Predicted Weather

## 6. MATLAB-Based Weather Estimation

MATLAB retrieves historical sensor readings from ThingSpeak.

The algorithm analyses approximately one hour of data and calculates changes in atmospheric pressure and humidity.

It applies predefined rules to estimate:

- STABLE
- CLOUDY
- POSSIBLE RAIN
- RAIN LIKELY

## 7. Prediction Visualization

MATLAB writes the predicted weather code to ThingSpeak Field 8.

The dashboards display environmental measurements, historical trends, and predicted weather conditions.

## Overall Data Flow

Sensors
   |
   v
STM32 Blue Pill
   |
   +---- OLED Display
   |
   +---- Buzzer
   |
   v
ESP8266 Wi-Fi
   |
   v
ThingSpeak Cloud
   |
   v
MATLAB Analysis
   |
   v
Weather Prediction
   |
   v
ThingSpeak Dashboard
