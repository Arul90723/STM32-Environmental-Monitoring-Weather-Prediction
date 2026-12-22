
# System Architecture

## Architecture Overview

The system consists of five main layers.

### 1. Sensing Layer
- BMP280
- DHT11
- Rain Sensor
- MQ-135

### 2. Embedded Processing Layer
- STM32 Blue Pill
- Sensor data acquisition
- Current-condition processing
- Buzzer control
- OLED display control

### 3. Communication Layer
- UART communication
- ESP8266 Wi-Fi module
- HTTP requests

### 4. Cloud Layer
- ThingSpeak channel
- Sensor data storage
- Historical data access

### 5. Analysis and Visualization Layer
- MATLAB
- Pressure and humidity trend analysis
- Rule-based weather estimation
- Environmental monitoring dashboard

## Data Flow

1. Sensors collect environmental information.
2. STM32 processes the sensor readings.
3. OLED displays current readings.
4. Buzzer provides local alerts.
5. ESP8266 uploads data to ThingSpeak.
6. MATLAB retrieves historical data.
7. MATLAB applies prediction rules.
8. Prediction results are stored in Field 8.
9. Dashboards display the results.

## Prediction Categories

| Code | Prediction |
|---|---|
| 0 | STABLE |
| 1 | CLOUDY |
| 2 | POSSIBLE RAIN |
| 3 | RAIN LIKELY |

The current prediction implementation uses predefined rules, not a trained machine-learning model.
